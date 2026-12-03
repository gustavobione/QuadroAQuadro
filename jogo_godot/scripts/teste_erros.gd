extends RefCounted
## Teste de erros e de liberdade do jogador (só roda com: Godot --path jogo_godot -- --teste-erros [--capturas=PASTA]).
##
## Para cada uma das 9 tarefas e cada nível (fácil, normal, difícil):
##   1. ERRAR de propósito (e clicar antes da hora: Testar/Confirmar/APROVAR cedo, linha cheia, etc.)
##      e conferir o retorno: fala do Quadrinho, veredito, casas vermelhas, Concluir aparece, nada quebra;
##   2. ACERTAR (reaproveita o _fazer_cartao do teste principal);
##   3. IR E VOLTAR no meio da tarefa: Manual e volta, Área de trabalho e volta, salvar e carregar;
##   4. CLIQUES ALEATÓRIOS (macaco): 50 cliques em qualquer botão ligado, conferindo que nunca trava
##      e que a resposta registrada não muda depois de registrada.
## Mais: janela "Primeira vez" (Anterior/Próximo/Esc), troca de tarefa pelo quadro kanban.
## Imprime uma linha FEEDBACK por erro (o que o jogo disse) e termina com OK ou FALHAS.

const Dados = preload("res://scripts/dados.gd")
const TIPOS := ["montar_sm", "revisar_sm", "ajustar_fps", "revisar_fps", "orcamento", "celuloide", "keyframe", "pedidos_tecnicas", "pedidos_computador"]
const NIVEIS := ["facil", "medio", "dificil"]
const TELA_DO_TIPO := {"montar_sm": "montar", "revisar_sm": "revisar_sm", "ajustar_fps": "ajustar", "revisar_fps": "revisar_fps",
	"orcamento": "orcamento", "celuloide": "celuloide", "keyframe": "keyframe", "pedidos_tecnicas": "pedidos", "pedidos_computador": "pedidos"}

var m   # o nó principal (main.gd)
var falhas: Array = []
var feedback: Array = []
var rng := RandomNumberGenerator.new()
var cenarios := 0
var atual := ""   # nome do cenário em andamento (vai nas mensagens de falha)


func _init(principal) -> void:
	m = principal


# ---------------------------------------------------------------- utilidades

func conferir(ok: bool, msg: String) -> void:
	if not ok:
		falhas.append(atual + ": " + msg)
		push_warning("FALHA: " + atual + ": " + msg)


func esperar(s: float) -> void:
	await m._esperar(s)


func fala() -> String:
	var l = m.tela.find_child("TextoQuadrinho", true, false)
	return str(l.text) if l != null else ""


## Texto do último veredito na tela ("✓ Você acertou!" / "✗ Você errou." + certa + por quê).
func veredito() -> String:
	var achados: Array = m.tela.find_children("Veredito", "", true, false).filter(func(x): return not x.is_queued_for_deletion())
	if achados.is_empty():
		return ""
	var partes: Array = []
	for l in achados[-1].find_children("*", "Label", true, false):
		partes.append(str(l.text))
	return " | ".join(partes)


func botoes_tela() -> Array:
	return m.tela.find_children("*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion())


## Botão por texto, mesmo desligado (o _achar_botao do jogo ignora os desligados).
func botao_qualquer(texto: String) -> Button:
	for b in botoes_tela():
		if (b as Button).text.begins_with(texto) and b.is_visible_in_tree():
			return b
	return null


func botao_meta(chave: String, valor: Variant) -> Button:
	for b in botoes_tela():
		if b.has_meta(chave) and b.get_meta(chave) == valor:
			return b
	return null


func clicar(texto: String, espera: float = 0.1) -> void:
	var b: Button = m._achar_botao(texto)
	if b == null:
		conferir(false, "botão não encontrado: " + texto + " (tela " + m.tela_atual + ")")
		return
	b.pressed.emit()
	await esperar(espera)


func clicar_meta(chave: String, valor: Variant, espera: float = 0.04) -> void:
	var b := botao_meta(chave, valor)
	if b == null:
		conferir(false, "botão %s=%s não encontrado" % [chave, str(valor)])
		return
	b.pressed.emit()
	await esperar(espera)


func ligado(texto: String) -> bool:
	var b := botao_qualquer(texto)
	return b != null and not b.disabled


func registrar_feedback(caso: String) -> void:
	var v := veredito()
	var linha := "FEEDBACK %s %s → Quadrinho: \"%s\"" % [atual, caso, fala()]
	if v != "":
		linha += "  ·  Veredito: \"%s\"" % v
	feedback.append(linha)
	print(linha)


func captura(nome: String) -> void:
	await m._captura("erro_" + nome)


func apertar_tecla(tecla: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = tecla
	ev.pressed = true
	Input.parse_input_event(ev)
	await esperar(0.2)


func copia(v: Variant) -> String:
	return var_to_str(v)


## Começa um cenário: um cartão novo já "em andamento", aberto no computador.
func preparar(tipo: String, nivel: String, caso: String, com_tutorial: bool = false) -> Dictionary:
	cenarios += 1
	atual = "%s/%s/%s" % [tipo, nivel, caso]
	m._fechar_menu()
	for x in m.camada_dialogo.get_children():
		x.queue_free()
	m.camada_dialogo.visible = false
	m.iniciado = true
	m.pc_visto = true
	m.manual_visto = true
	m.intro_vista = {"sm": true, "fps": true}
	m.tutorial_visto = {}
	for t in TIPOS:
		if not (com_tutorial and t == tipo):
			m.tutorial_visto[t] = true
	m.dia = 1
	var c: Dictionary = m._criar_cartao(tipo, nivel)
	c["status"] = "fazendo"
	m.cartoes = [c]
	m._abrir_tarefa(c)
	await esperar(0.25)
	conferir(m.tela_atual == TELA_DO_TIPO[tipo], "a tarefa não abriu (tela %s)" % m.tela_atual)
	return c


## Depois de responder: Concluir tem de existir e levar ao escritório.
func concluir(c: Dictionary) -> void:
	conferir(c["status"] == "feito", "a resposta não foi registrada")
	var b: Button = m._achar_botao("Concluir tarefa")
	conferir(b != null, "depois de responder não apareceu Concluir tarefa")
	if b == null:
		return
	b.pressed.emit()
	await esperar(0.3)
	await m._continuar_dialogos()
	await esperar(0.6)
	conferir(m.tela_atual == "escritorio", "Concluir não voltou ao escritório (tela %s)" % m.tela_atual)


# ---------------------------------------------------------------- 1. errar (e clicar antes da hora)

func errar(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	var nivel: String = c["nivel"]
	match c["tipo"]:
		"montar_sm":
			var ordem: Array = p["indices"].duplicate()
			var n := ordem.size()
			var st: Dictionary = c["progresso"]
			# Antes da hora: confirmar e testar com a linha vazia; desfazer sem nada.
			await clicar("Confirmar resposta")
			conferir(c["status"] != "feito" and fala().contains("Complete a linha"), "confirmar com a linha vazia devia só avisar")
			await clicar("Testar animação")
			conferir(fala().contains("Ainda faltam"), "testar com a linha vazia devia avisar que faltam quadros")
			await clicar("Desfazer", 0.05)
			# Erro A: dois quadros trocados.
			var trocada := ordem.duplicate()
			var tmp = trocada[0]
			trocada[0] = trocada[1]
			trocada[1] = tmp
			for idx in trocada:
				await clicar_meta("quadro_idx", idx, 0.01)
			var estragadas: Array = st["mistura"].filter(func(v): return int(v) >= 100)
			conferir(not estragadas.is_empty(), "a pilha devia ter foto estragada")
			if not estragadas.is_empty():
				await clicar_meta("quadro_idx", estragadas[0])
				conferir(fala().contains("linha está cheia"), "clicar na pilha com a linha cheia devia avisar")
			# Clicar numa casa cheia tira a foto; clicar de novo na foto da pilha devolve.
			await clicar_meta("linha_idx", n - 1)
			conferir(int(st["seq"][n - 1]) < 0, "clicar numa foto da linha devia tirá-la")
			await clicar_meta("quadro_idx", trocada[n - 1])
			conferir(int(st["seq"][n - 1]) == int(trocada[n - 1]), "a foto não voltou para a casa vazia")
			await clicar("Confirmar resposta", 0.3)
			conferir(c["acertou"] == false, "ordem trocada devia contar como erro")
			conferir(fala().contains("fora de ordem") and fala().contains("posição 1"), "a fala do erro devia apontar a posição 1 fora de ordem")
			conferir(ligado("Confirmar de novo") and ligado("Concluir tarefa"), "depois do erro deviam aparecer Confirmar de novo e Concluir")
			registrar_feedback("ordem trocada")
			await captura("montar_%s_ordem" % nivel)
			# Erro B: foto estragada no lugar da boa.
			if not estragadas.is_empty():
				var ruim: int = estragadas[0]
				await clicar("Limpar", 0.05)
				for idx in ordem:
					await clicar_meta("quadro_idx", ruim if int(idx) == ruim % 100 else idx, 0.01)
				await clicar("Confirmar de novo", 0.3)
				conferir(fala().contains("A foto da posição"), "a fala devia dizer qual foto está estragada")
				conferir(c["acertou"] == false, "a primeira resposta (erro) não pode mudar")
				registrar_feedback("foto estragada")
				await captura("montar_%s_estragada" % nivel)
			# Arrastar (sem mouse): soltar uma foto da linha em outra casa e de volta na pilha.
			var casa0 := botao_meta("linha_idx", 0)
			if casa0 != null and casa0.has_meta("teste_soltar"):
				casa0.get_meta("teste_soltar").call(Vector2.ZERO, {"de": "linha", "k": n - 1})
				await esperar(0.05)
				conferir(st["seq"].size() == n, "arrastar dentro da linha mudou o tamanho da linha")
				var foto := botao_meta("quadro_idx", int(ordem[0]))
				if foto != null and foto.has_meta("teste_soltar"):
					foto.get_meta("teste_soltar").call(Vector2.ZERO, {"de": "linha", "k": 0})
					await esperar(0.05)
					conferir(int(st["seq"][0]) < 0, "soltar a foto na pilha devia tirá-la da linha")
			# Corrigir: agora sim, mas o erro continua registrado.
			await clicar("Limpar", 0.05)
			for idx in ordem:
				await clicar_meta("quadro_idx", idx, 0.01)
			await clicar("Confirmar de novo", 0.3)
			conferir(fala().contains("Agora sim") and c["acertou"] == false, "corrigir depois do erro devia dizer Agora sim e manter o erro")
			conferir(m.tela.find_child("Selo", true, false) != null, "corrigido devia mostrar o selo CORRIGIDO!")
			registrar_feedback("corrigido depois")
		"revisar_sm":
			await clicar("◀ Mover", 0.05)
			conferir(fala().contains("Selecione um quadro"), "Mover sem selecionar devia avisar")
			await clicar("Excluir quadro", 0.05)
			conferir(fala().contains("Selecione o quadro"), "Excluir sem selecionar devia avisar")
			var ult: int = c["progresso"]["seq"].size() - 1
			await clicar_meta("slot_idx", ult)
			await clicar("Mover ▶", 0.05)
			conferir(fala().contains("Não dá para mover"), "Mover para fora da linha devia avisar")
			for k in range(c["progresso"]["seq"].size()):
				var s := botao_meta("slot_idx", k)
				if s != null:
					s.mouse_entered.emit()
					s.mouse_exited.emit()
			if p["certa"] == "aprovado":
				await clicar_meta("slot_idx", 3)
				await clicar("Excluir quadro", 0.05)
			await clicar("APROVAR", 0.3)
			conferir(c["acertou"] == false, "aprovar errado devia contar como erro")
			conferir(fala().contains("aprovada com erro"), "a fala devia dizer que a entrega foi aprovada com erro")
			conferir(not ligado("Excluir quadro") and not ligado("◀ Mover"), "depois de aprovar as ferramentas deviam travar")
			registrar_feedback("aprovou com erro (%s)" % p.get("erro", "entrega certa alterada"))
			await captura("revisar_sm_%s" % nivel)
		"revisar_fps":
			var regra: int = p["regra"]
			var fps: int
			var reexportar := true
			if nivel == "facil" and int(p["fps"]) != regra:
				fps = int(p["fps"])   # aprova a entrega errada sem reexportar
				reexportar = false
			elif nivel == "medio" and regra != 12:
				fps = 12
			else:
				fps = 6 if regra != 6 else 24
			if reexportar:
				await clicar("Reexportar em %d fps" % fps, 0.1)
			await clicar("APROVAR", 0.3)
			conferir(c["acertou"] == false, "taxa errada devia contar como erro")
			conferir(fala().contains("regra pede %d fps" % regra), "a fala devia dizer a taxa que a regra pede")
			conferir(not ligado("Reexportar em 6 fps") and not ligado("APROVAR"), "depois de aprovar os botões deviam travar")
			registrar_feedback("aprovou em %d fps (regra %d)" % [fps, regra])
			await captura("revisar_fps_%s" % nivel)
		"ajustar_fps":
			conferir(not ligado("Confirmar resposta"), "Confirmar devia começar desligado (nada escolhido)")
			var ped: int = p["pedido"]
			var errada: int = [6, 12, 24].filter(func(f): return f != ped)[0 if nivel != "dificil" else 1]
			await clicar("%d fps" % ped, 0.05)
			await clicar("%d fps" % errada, 0.05)
			await clicar("Confirmar resposta", 0.3)
			conferir(c["acertou"] == false, "taxa errada devia contar como erro")
			conferir(fala().contains("o pedido era %d fps" % ped), "a fala devia dizer qual era o pedido")
			conferir(not ligado("6 fps") and not ligado("Confirmar resposta"), "depois de confirmar os botões deviam travar")
			registrar_feedback("escolheu %d fps (pedido %d)" % [errada, ped])
			await captura("ajustar_fps_%s" % nivel)
		"orcamento":
			var itens: Array = p["itens"]
			var st: Dictionary = c["progresso"]
			for k in range(itens.size()):
				var it: Dictionary = itens[k]
				var acertar := k % 2 == 1   # erra o 1º, 3º, 5º...
				var v: String = it["certa"] if acertar else it["opcoes"].filter(func(o): return o != it["certa"])[0]
				await clicar_meta("opcao", v)
				await clicar("Confirmar resposta", 0.1)
				# Confirmar de novo não conta duas vezes.
				var b2 := botao_qualquer("Confirmar resposta")
				if b2 != null:
					b2.pressed.emit()
					await esperar(0.05)
				conferir(st["res"].size() == k + 1, "confirmar duas vezes registrou duas respostas")
				if not acertar:
					conferir(fala().begins_with("Não era " + v), "a fala devia dizer o valor errado")
					conferir(veredito().contains("Você errou") and veredito().contains(str(it["certa"])), "o veredito devia mostrar a certa")
					if k == 0:
						registrar_feedback("pedido 1 errado")
						await captura("orcamento_%s" % nivel)
						# Sair no meio do lote e voltar: a resposta e o veredito continuam.
						await clicar("◀ Área de trabalho", 0.2)
						await clicar("▶ ", 0.3)
						conferir(m.tela_atual == "orcamento" and veredito().contains("Você errou") and not ligado("Confirmar resposta"), "ao voltar, o pedido respondido devia mostrar o veredito, sem Confirmar")
				if k + 1 < itens.size():
					await clicar("Próximo pedido >", 0.1)
			var pct: int = m._pct(st["res"])
			conferir(c["acertou"] == (pct >= 70), "resultado do lote não bate com a meta de 70%% (%d%%)" % pct)
			conferir(m.tela.find_child("MetaQualidade", true, false) != null, "fim do lote sem a barra de meta")
			registrar_feedback("fim do lote (%d%%)" % pct)
		"celuloide":
			var certas: Array = m._camadas_certas()
			var st: Dictionary = c["progresso"]
			await clicar("Testar", 0.05)
			await clicar("Parar", 0.05)
			await clicar("Parar", 0.05)
			for r in range(5):
				for campo in ["c", "p"]:
					var quer: bool = certas[r][campo]
					if r == 1 and campo == "c":
						quer = not quer   # um erro só: cenário redesenhado na folha 1
					if st["camadas"][r][campo] != quer:
						await clicar_meta("cel", "%d:%s" % [r, campo], 0.02)
			await clicar("Testar", 0.05)
			await clicar("APROVAR", 0.3)
			conferir(c["acertou"] == false, "camada errada devia contar como erro")
			conferir(fala().contains("casas em vermelho"), "a fala devia apontar as casas em vermelho")
			var marcados := botoes_tela().filter(func(b): return (b as Button).text.ends_with("✗"))
			conferir(marcados.size() == 1 and marcados[0].get_meta("cel") == "1:c", "devia marcar ✗ só na casa errada (1:c)")
			conferir(not ligado("Testar") and not ligado("APROVAR"), "depois de aprovar os botões deviam travar")
			registrar_feedback("cenário na folha 1")
			await captura("celuloide_%s" % nivel)
		"keyframe":
			var pedidos: Array = p["pedidos"]
			var st: Dictionary = c["progresso"]
			for k in range(pedidos.size()):
				var ped: Dictionary = pedidos[k]
				var certo: Dictionary = ped["certo"]
				# Aprovar antes de gerar: só avisa.
				await clicar("APROVAR", 0.05)
				conferir(st["res"].size() == k and fala().contains("Antes de aprovar"), "aprovar sem gerar devia só avisar")
				conferir(not ligado("Testar"), "Testar devia ficar desligado antes de gerar")
				var k1: int = int(certo["k1"])
				var curva: String = certo["curva"]
				if k % 2 == 0:
					curva = "reta" if curva == "suave" else "suave"   # erro no caminho
				else:
					k1 = (k1 + 1) % ped["poses1"].size()               # erro na chave 1
				for g in ["k1", "k9"]:
					for b in botoes_tela():
						if b.has_meta("grupo") and b.get_meta("grupo") == g and int(b.get_meta("pose")) == (k1 if g == "k1" else int(certo["k9"])):
							b.pressed.emit()
				await clicar_meta("curva", curva)
				await clicar("Gerar intermediários", 0.1)
				conferir(ligado("Testar"), "depois de gerar, Testar devia ligar")
				# Mudar o caminho depois de gerar desliga o Testar de novo.
				await clicar_meta("curva", "reta" if curva == "suave" else "suave")
				conferir(not ligado("Testar") and not st["gerado"], "mudar o caminho depois de gerar devia pedir para gerar de novo")
				await clicar_meta("curva", curva)
				await clicar("APROVAR", 0.05)
				conferir(st["res"].size() == k, "aprovou sem ter gerado de novo")
				await clicar("Gerar intermediários", 0.1)
				await clicar("Testar", 0.05)
				await clicar("Parar", 0.05)
				await clicar("APROVAR", 0.2)
				conferir(st["res"].size() == k + 1 and st["res"][k] == false, "o pedido errado não foi registrado como erro")
				conferir(fala().begins_with("Aprovado com erro"), "a fala devia começar com Aprovado com erro")
				conferir(fala().contains("o caminho devia ser" if k % 2 == 0 else "a Chave 1 não bate"), "a fala devia dizer o que estava errado")
				registrar_feedback("pedido %d (%s)" % [k + 1, "caminho errado" if k % 2 == 0 else "chave 1 errada"])
				if k == 0:
					await captura("keyframe_%s" % nivel)
				if k + 1 < pedidos.size():
					await clicar("Próximo pedido >", 0.1)
			conferir(c["acertou"] == false, "tudo errado devia dar erro na tarefa")
		_:
			var dados: Array = Dados.PEDIDOS[p["lista"]]
			var itens: Array = p["itens"]
			var st: Dictionary = c["progresso"]
			for k in range(itens.size()):
				var d: Dictionary = dados[itens[k]]
				conferir(not ligado("Confirmar resposta"), "Confirmar devia começar desligado no pedido %d" % (k + 1))
				if d.get("tipo", "") == "ordem":
					var etapas: Array = d["etapas"].duplicate()
					etapas.reverse()
					await clicar_meta("etapa", etapas[0])
					conferir(not ligado("Confirmar resposta"), "Confirmar não pode ligar com a ordem incompleta")
					for e in etapas.slice(1):
						await clicar_meta("etapa", e)
					conferir(ligado("Confirmar resposta"), "com todas as etapas, Confirmar devia ligar")
					await clicar("Confirmar resposta", 0.15)
					var antes := copia(st["ordem"])
					await clicar_meta("etapa", etapas[0])   # depois de responder não muda mais
					conferir(copia(st["ordem"]) == antes, "clicar numa etapa depois de responder mudou a ordem")
					conferir(veredito().contains("1. " + str(d["etapas"][0])), "o veredito devia numerar a ordem certa")
				else:
					var opcoes: Array = p["opcoes"][str(itens[k])]
					var errada: String = opcoes.filter(func(o): return o != d["certa"])[0]
					await clicar_meta("carimbo", errada)
					await clicar("Confirmar resposta", 0.15)
					await clicar_meta("carimbo", d["certa"])   # depois de responder não muda mais
					conferir(st["escolha"] == errada, "clicar em outra opção depois de responder mudou a resposta")
					conferir(veredito().contains(str(d["certa"])), "o veredito devia mostrar a certa")
				conferir(st["res"].size() == k + 1 and st["res"][k] == false, "o pedido %d errado não foi registrado" % (k + 1))
				conferir(fala().begins_with("Não era essa. A resposta é"), "a fala devia dar a resposta certa")
				registrar_feedback("pedido %d errado%s" % [k + 1, " (ordem)" if d.get("tipo", "") == "ordem" else ""])
				if k == 0:
					await captura("%s_%s" % [c["tipo"], nivel])
					await clicar("◀ Área de trabalho", 0.2)
					await clicar("▶ ", 0.3)
					conferir(m.tela_atual == "pedidos" and veredito().contains("Você errou"), "ao voltar, o pedido respondido devia mostrar o veredito")
				if k + 1 < itens.size():
					await clicar("Próximo pedido >", 0.1)
			conferir(c["acertou"] == false, "tudo errado devia dar erro na tarefa")
			conferir(m.tela.find_child("Selo", true, false) == null, "errando tudo não pode aparecer selo")
	await concluir(c)


## Corrigir stop motion levado ao extremo: apaga todos os quadros e testa/aprova a linha vazia.
func linha_vazia() -> void:
	var c := await preparar("revisar_sm", "medio", "linha vazia")
	await clicar_meta("slot_idx", 0)
	var limite := 20
	while c["progresso"]["seq"].size() > 0 and limite > 0:
		limite -= 1
		await clicar("Excluir quadro", 0.02)
	conferir(c["progresso"]["seq"].is_empty(), "não consegui esvaziar a linha")
	await clicar("Excluir quadro", 0.05)
	await clicar("◀ Mover", 0.05)
	await clicar("Testar", 0.1)
	await clicar("Parar", 0.05)
	await clicar_meta("bib_idx", c["params"]["trecho"][0])
	conferir(c["progresso"]["seq"].size() == 1, "inserir da biblioteca na linha vazia não funcionou")
	await clicar("APROVAR", 0.3)
	conferir(c["acertou"] == false and fala().contains("aprovada com erro") and fala().contains("faltam"), "aprovar a linha quase vazia devia dizer que faltam quadros")
	registrar_feedback("aprovou com 1 quadro")
	await concluir(c)


# ---------------------------------------------------------------- 3. ir e voltar no meio

func passo_parcial(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	match c["tipo"]:
		"montar_sm":
			await clicar_meta("quadro_idx", p["indices"][1])
			await clicar_meta("quadro_idx", p["indices"][0])
		"revisar_sm":
			await clicar_meta("slot_idx", 2)
			await clicar("Excluir quadro", 0.05)
		"revisar_fps":
			await clicar("Reexportar em 12 fps", 0.05)
		"ajustar_fps":
			await clicar("12 fps", 0.05)
		"orcamento":
			var it: Dictionary = p["itens"][0]
			await clicar_meta("opcao", it["opcoes"].filter(func(o): return o != it["equipe"])[0])
		"celuloide":
			await clicar_meta("cel", "1:p")
		"keyframe":
			await clicar_meta("curva", "reta" if c["progresso"]["curva"] == "suave" else "suave")
		_:
			var d: Dictionary = Dados.PEDIDOS[p["lista"]][p["itens"][0]]
			if d.get("tipo", "") == "ordem":
				await clicar_meta("etapa", d["etapas"][0])
			else:
				await clicar_meta("carimbo", d["certa"])


func ir_e_voltar(tipo: String) -> void:
	var c := await preparar(tipo, "medio", "ir e voltar")
	await passo_parcial(c)
	var antes := copia(c.get("progresso", {}))
	var tela_tarefa: String = m.tela_atual
	# Manual e volta.
	var bm = m.tela.find_child("BotaoManual", true, false)
	conferir(bm != null, "sem botão Manual na tarefa")
	if bm != null:
		bm.pressed.emit()
		await esperar(0.3)
		conferir(m.tela_atual == "manual", "o Manual não abriu")
		await clicar("◀ Voltar ao programa", 0.3)
		conferir(m.tela_atual == tela_tarefa, "voltar do Manual não voltou à tarefa")
		conferir(copia(c.get("progresso", {})) == antes, "ir ao Manual e voltar perdeu o que eu tinha feito")
	# Área de trabalho e volta (pela lista de tarefas em andamento).
	await clicar("◀ Área de trabalho", 0.2)
	conferir(m.tela_atual == "computador" and c["status"] == "fazendo", "sair no meio não voltou à área de trabalho")
	await clicar("▶ ", 0.3)
	conferir(m.tela_atual == tela_tarefa, "não reabriu a tarefa pela lista em andamento")
	conferir(copia(c.get("progresso", {})) == antes, "sair e voltar perdeu o que eu tinha feito")
	# Pelo ícone do programa também.
	await clicar("◀ Área de trabalho", 0.2)
	var app := "App" + str(m._minigame(c))
	var ic = m.tela.find_child(app, true, false)
	conferir(ic != null, "ícone %s não encontrado" % app)
	if ic != null:
		ic.pressed.emit()
		await esperar(0.3)
		conferir(m.tela_atual == tela_tarefa, "o ícone do programa não reabriu a tarefa")
	# Salvar, fechar e carregar: continua igual.
	m._salvar()
	m.cartoes = []
	conferir(m._carregar_save(), "não carregou o save")
	var c2: Dictionary = {}
	for x in m.cartoes:
		if x["id"] == c["id"]:
			c2 = x
	conferir(not c2.is_empty() and copia(c2.get("progresso", {})) == antes, "salvar e carregar perdeu o que eu tinha feito")
	if not c2.is_empty():
		m._abrir_tarefa(c2)
		await esperar(0.3)
		conferir(m.tela_atual == tela_tarefa, "a tarefa carregada não abriu")
		await captura("voltar_%s" % tipo)
	# Sair do computador no meio: o cartão continua em andamento no quadro.
	await clicar("◀ Área de trabalho", 0.2)
	await clicar("◀ Sair do computador", 0.6)
	conferir(m.tela_atual == "escritorio", "Sair do computador não voltou ao escritório")
	conferir(m.cartoes[0]["status"] == "fazendo", "sair no meio mudou o status do cartão")


# ---------------------------------------------------------------- 4. cliques aleatórios

func macaco(tipo: String, nivel: String) -> void:
	var c := await preparar(tipo, nivel, "cliques aleatórios")
	var semente := rng.randi()
	var r := RandomNumberGenerator.new()
	r.seed = semente
	var registrado: Variant = null
	var tela_tarefa: String = m.tela_atual
	for i in range(50):
		var bs := botoes_tela().filter(func(b):
			var t: String = (b as Button).text
			return b.is_visible_in_tree() and not b.disabled and not t.begins_with("◀") and t != "Manual" and not t.begins_with("Concluir"))
		if bs.is_empty():
			break
		var b: Button = bs[r.randi_range(0, bs.size() - 1)]
		b.pressed.emit()
		if r.randf() < 0.15:
			b.mouse_entered.emit()
			b.mouse_exited.emit()
		await esperar(0.02)
		if m.tela_atual != tela_tarefa:
			conferir(false, "um clique (%s) tirou da tarefa (tela %s), semente %d" % [b.text, m.tela_atual, semente])
			return
		if c["status"] == "feito":
			if registrado == null:
				registrado = c["acertou"]
			conferir(c["acertou"] == registrado, "a resposta registrada mudou depois de registrada (semente %d)" % semente)
			conferir(m._achar_botao("Concluir tarefa") != null, "registrou a resposta mas não há Concluir (semente %d)" % semente)
		conferir(m._achar_botao("◀ Área de trabalho") != null, "sumiu o botão de sair da tarefa (semente %d)" % semente)
	if c["status"] == "feito":
		await concluir(c)
	else:
		await clicar("◀ Área de trabalho", 0.2)
		conferir(m.tela_atual == "computador", "não deu para sair depois dos cliques")


# ---------------------------------------------------------------- janela "Primeira vez" e tutorial

func primeira_vez() -> void:
	# Anterior/Próximo e fechar com Esc: o tutorial continua.
	var c := await preparar("celuloide", "medio", "primeira vez + Esc", true)
	conferir(m.camada_menu.find_child("ModalExemplo", true, false) != null, "a janela Primeira vez não abriu")
	conferir(m._achar_botao("◀ Anterior") == null, "Anterior devia começar desligado")
	await clicar("Próximo ▶", 0.05)
	await clicar("◀ Anterior", 0.05)
	await clicar("Próximo ▶", 0.05)
	await apertar_tecla(KEY_ESCAPE)
	conferir(not m.camada_menu.visible, "Esc não fechou a janela")
	conferir(int(c.get("tut", -1)) == 1 and fala().begins_with("Passo 1"), "depois do Esc o tutorial devia seguir no passo 1")
	await captura("primeira_vez_esc")
	# Sair no meio do tutorial e voltar: retoma do mesmo passo.
	await clicar("Próximo ▶", 0.05)
	var passo: int = int(c.get("tut", -1))
	await clicar("◀ Área de trabalho", 0.2)
	await clicar("▶ ", 0.3)
	conferir(int(c.get("tut", -1)) == passo and fala().begins_with("Passo %d" % passo), "voltar no meio do tutorial não retomou o passo")
	# Manual no meio do tutorial e volta.
	m.tela.find_child("BotaoManual", true, false).pressed.emit()
	await esperar(0.3)
	await clicar("◀ Voltar ao programa", 0.3)
	conferir(m.tela_atual == "celuloide" and fala().begins_with("Passo"), "voltar do Manual no meio do tutorial perdeu o passo")
	# Responder no meio do tutorial: o tutorial some e nada fica destacado.
	await clicar("APROVAR", 0.3)
	conferir(not c.has("tut") and m._achar_botao("Próximo ▶") == null, "responder no meio do tutorial devia encerrar o tutorial")
	await concluir(c)
	# Tecla P com a janela aberta: fecha o menu e o tutorial segue (sem travar).
	var c2 := await preparar("orcamento", "facil", "primeira vez + P", true)
	await apertar_tecla(KEY_P)
	conferir(not m.camada_menu.visible and int(c2.get("tut", -1)) == 1, "a tecla P com a janela aberta devia fechar e seguir o tutorial")
	await apertar_tecla(KEY_P)   # agora abre o menu de apresentação
	conferir(m.camada_menu.visible, "a tecla P não abriu o menu de apresentação")
	await apertar_tecla(KEY_ESCAPE)
	conferir(not m.camada_menu.visible and m.tela_atual == "orcamento", "Esc não fechou o menu de apresentação")


# ---------------------------------------------------------------- troca de tarefa pelo quadro kanban

func trocar_tarefa() -> void:
	cenarios += 1
	atual = "kanban/troca de tarefa"
	var a: Dictionary = m._criar_cartao("keyframe", "medio")
	var b: Dictionary = m._criar_cartao("ajustar_fps", "facil")
	m.cartoes = [a, b]
	m._tela_escritorio()
	await esperar(0.3)
	await m._clicar_objeto("ObjKanban")
	await m._continuar_dialogos()
	await clicar_meta("cartao_id", a["id"], 0.8)
	await m._continuar_dialogos()
	conferir(m.tela_atual == "keyframe" and a["status"] == "fazendo", "o cartão A não abriu")
	await passo_parcial(a)
	var antes := copia(a["progresso"])
	await clicar("◀ Área de trabalho", 0.2)
	await clicar("◀ Sair do computador", 0.6)
	await m._clicar_objeto("ObjKanban")
	await clicar_meta("cartao_id", b["id"], 0.8)
	await m._continuar_dialogos()
	conferir(m.tela_atual == "ajustar", "o cartão B não abriu")
	await clicar("%d fps" % ([6, 12, 24].filter(func(f): return f != int(b["params"]["pedido"]))[0]), 0.05)
	await clicar("Confirmar resposta", 0.3)
	conferir(b["acertou"] == false, "B errado devia registrar erro")
	await concluir(b)
	await m._clicar_objeto("ObjKanban")
	conferir(botao_meta("cartao_id", b["id"]) == null, "cartão já feito não pode reabrir")
	await clicar_meta("cartao_id", a["id"], 0.8)
	await m._continuar_dialogos()
	conferir(m.tela_atual == "keyframe" and copia(a["progresso"]) == antes, "voltar ao cartão A pelo quadro perdeu o que eu tinha feito")
	await clicar("◀ Área de trabalho", 0.2)


# ---------------------------------------------------------------- roda tudo

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas="):
			m._pasta_capturas = a.substr(11)
			DirAccess.make_dir_recursive_absolute(m._pasta_capturas)
	m._apagar_save()
	rng.randomize()
	for tipo in TIPOS:
		for nivel in NIVEIS:
			var c := await preparar(tipo, nivel, "errar")
			await errar(c)
			var c2 := await preparar(tipo, nivel, "acertar")
			await m._fazer_cartao(c2, true)
			await macaco(tipo, nivel)
		await ir_e_voltar(tipo)
	await linha_vazia()
	await primeira_vez()
	await trocar_tarefa()
	for f in m._falhas:
		falhas.append("(acertar) " + str(f))
	m._apagar_save()
	print("CENARIOS: %d · FEEDBACKS: %d" % [cenarios, feedback.size()])
	print("FALHAS: ", JSON.stringify(falhas))
	if falhas.is_empty():
		print("OK: teste de erros passou")
	m.get_tree().quit(0 if falhas.is_empty() else 1)
