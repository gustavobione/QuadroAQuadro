extends Control
## Quadro a Quadro (Godot 4) - versão 2: intensivo de 2 dias no Estúdio Lanterna Mágica.
## Porte fiel de jogo/js/jogo.js. Todas as telas são montadas por código.
## Conteúdo (falas, manual, quiz, regras dos dias) vem de scripts/dados.gd,
## gerado a partir de jogo/js/dados.js por ferramentas/gerar_dados_godot.js.
## Mídias em res://assets; sem elas o jogo usa versões provisórias feitas em código.

const Dados = preload("res://scripts/dados.gd")
const MidiSynth = preload("res://scripts/midi_synth.gd")
const _MONO: Font = preload("res://assets/fontes/IBMPlexMono-Regular.ttf")

const W := 1280.0
const H := 720.0
const C_FUNDO := Color("1e2433")
const C_CARTAO := Color("2d3650")
const C_CARTAO_CLARO := Color("3a4566")
const C_DESTAQUE := Color("ff8a3d")
const C_DESTAQUE_ESC := Color("d96a22")
const C_OK := Color("2fbf71")
const C_ERRO := Color("e5484d")
const C_VERMELHO_BTN := Color("b33a3e")
const C_TEXTO := Color("f4f4f4")
const C_FRACO := Color("aab3cc")
const C_TINTA := Color("141a26")
const C_PAPEL := Color("f3ead8")
const C_SM := Color("7fa7d9")
const C_FPS := Color("ffd166")

# Falas gravadas pela Gabriela (02/12) que não estão em Dados.FALAS: quando o Quadrinho
# diz um texto que começa com a frase gravada, a voz toca junto (no lugar do som de digitação).
const VOZ_POR_INICIO := {
	"Ainda faltam quadros na linha do tempo": "fala_faltam_quadros",
	"As fotos estão embaralhadas. Monte a sequência na linha de cima": "fala_fotos_embaralhadas",
	"Concluída! Volte para a mesa e escolha a próxima.": "fala_tarefa_concluida",
	"Esse elevador leva aos outros setores do estúdio.": "fala_elevador",
	"Você já está no setor de Animação.": "fala_ja_no_setor",
	"Trancado: esse setor só abre no jogo completo": "fala_setor_trancado",
	"Teste os 3 valores. Qual deixa a bola mais suave?": "fala_teste_3_valores"
}

## Falas da Gabriela usadas nos resultados das tarefas (tocam depois do "aprovado" ou no lugar do "erro").
const VOZES_RESULTADO := ["fala_certo_ordem_certa", "fala_certo_quadros_trocados", "fala_nao_quadros_trocados",
	"fala_certo_24fps_suave", "fala_nao_6fps", "fala_nao_24fps"]


func _voz_do_texto(texto: String) -> String:
	for k in VOZ_POR_INICIO.keys():
		if texto.begins_with(k):
			return VOZ_POR_INICIO[k]
	return ""

# ---------------------------------------------------------------- estado

var TOTAL_DIAS: int = Dados.DIAS_GODOT.size()
var tutorial_visto := {}     # tipo de cartão -> já teve o tutorial do Quadrinho
var pc_visto := false        # o Quadrinho já se apresentou no computador
var iniciado := false
var dia := 1
var cartoes: Array = []      # do dia atual: {id, tipo, nivel, params, status, acertou, dicas}
var historico: Array = []    # um por dia encerrado: {dia, total, acertos, tema_mais_errado, dicas}
var tipos_vistos: Array = []
var final_info: Dictionary = {}
var intro_vista := {"sm": false, "fps": false}
var proxima_entrega := 10
var manual_visto := false
var pagina := 0
var retorno_manual: Dictionary = {}
var musica_ligada := true
var dificuldade := 0   # -1 fácil, 0 normal, 1 difícil: desloca o nível de cada tarefa do dia
const NOMES_DIFICULDADE := {-1: "Fácil", 0: "Normal", 1: "Difícil"}
var quiz: Dictionary = {}
var tela_atual := ""
var proximo_id := 1

var fundo: Control
var tela: Control
var camada_dialogo: Control
var camada_menu: Control
var musica: AudioStreamPlayer
var voz: AudioStreamPlayer
var efeito: AudioStreamPlayer
var digitando: AudioStreamPlayer  # som de digitação enquanto o texto do Quadrinho/gerente aparece
var _thread_midi: Thread = null
var quadros: Array = []
var quadros_provisorios := false
var _cache_tex := {}


# ---------------------------------------------------------------- bola do FPS

class DemoFps extends Control:
	var fps := 6
	var k := 0
	var rotulo := ""
	var fonte: Font
	var timer: Timer

	func _ready() -> void:
		fonte = _MONO if _MONO != null else ThemeDB.fallback_font
		timer = Timer.new()
		add_child(timer)
		timer.timeout.connect(_passo)
		trocar(fps)

	func trocar(f: int) -> void:
		fps = f
		k = 0
		timer.stop()
		timer.wait_time = 1.0 / float(fps)
		timer.start()
		queue_redraw()

	func _passo() -> void:
		k += 1
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var q := k % fps
		var bx := 50.0 + (w - 100.0) * float(q) / float(fps - 1)
		draw_rect(Rect2(0, 0, w, h), Color("141a26"))
		draw_rect(Rect2(0, h - 26, w, 26), Color("2b3a55"))
		draw_circle(Vector2(bx, h - 56), 30, Color("ff8a3d"))
		var txt := rotulo if rotulo != "" else "%d fps  |  quadro %d de %d" % [fps, q + 1, fps]
		draw_string(fonte, Vector2(16, 30), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("aab3cc"))


# ---------------------------------------------------------------- início

func _ready() -> void:
	randomize()
	proxima_entrega = 10 + randi_range(0, 29)
	fundo = Control.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	tela = Control.new()
	tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tela)
	camada_dialogo = Control.new()
	camada_dialogo.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada_dialogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada_dialogo.visible = false
	add_child(camada_dialogo)
	camada_menu = Control.new()
	camada_menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada_menu.visible = false
	add_child(camada_menu)
	musica = AudioStreamPlayer.new()
	musica.volume_db = -8.0
	add_child(musica)
	voz = AudioStreamPlayer.new()
	add_child(voz)
	efeito = AudioStreamPlayer.new()
	efeito.volume_db = -2.0
	add_child(efeito)
	digitando = AudioStreamPlayer.new()
	digitando.volume_db = -10.0
	add_child(digitando)
	var th := Theme.new()
	th.default_font = _fonte("texto")
	th.set_font("font", "Button", _fonte("negrito"))
	theme = th
	_carregar_quadros()
	_tela_titulo()
	if OS.get_cmdline_user_args().has("--teste"):
		_rodar_teste.call_deferred()
	elif OS.get_cmdline_user_args().has("--teste-erros"):
		_teste_erros = load("res://scripts/teste_erros.gd").new(self)
		_teste_erros.rodar.call_deferred()


func _process(_delta: float) -> void:
	if _thread_midi != null and _thread_midi.is_started() and not _thread_midi.is_alive():
		var dados_audio: PackedByteArray = _thread_midi.wait_to_finish()
		_thread_midi = null
		_tocar_musica(dados_audio)


func _notification(what: int) -> void:
	# Fechou a janela no meio de uma tarefa: guarda o progresso.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_salvar()


func _exit_tree() -> void:
	if _thread_midi != null and _thread_midi.is_started():
		_thread_midi.wait_to_finish()


func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_P and not ev.ctrl_pressed and not ev.alt_pressed:
			_abrir_menu_apresentacao()
		elif ev.keycode == KEY_ESCAPE and camada_menu.visible:
			_fechar_menu()


# ---------------------------------------------------------------- utilidades

func _embaralhar(lista: Array) -> Array:
	var a := lista.duplicate()
	a.shuffle()
	return a


func _preencher(txt: String, v: Dictionary) -> String:
	var r := txt
	for k in v.keys():
		r = r.replace("{" + str(k) + "}", str(v[k]))
	return r


func _esperar(s: float) -> void:
	await get_tree().create_timer(s).timeout


# ---------------------------------------------------------------- mídias

func _tex(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		return load(caminho) as Texture2D
	return null


func _tex_primeira(base: String) -> Texture2D:
	for ext in [".svg", ".png", ".jpg", ".jpeg", ".webp"]:
		var t := _tex(base + ext)
		if t != null:
			return t
	return null


func _svg_tex(svg: String, escala: float = 2.0) -> Texture2D:
	var chave := str(svg.hash()) + "_" + str(escala)
	if _cache_tex.has(chave):
		return _cache_tex[chave]
	var img := Image.new()
	if img.load_svg_from_string(svg, escala) != OK:
		return null
	var t := ImageTexture.create_from_image(img)
	_cache_tex[chave] = t
	return t


func _audio(nome: String) -> AudioStream:
	for ext in [".mp3", ".ogg", ".wav"]:
		var caminho: String = "res://assets/audio/" + nome + ext
		if ResourceLoader.exists(caminho):
			return load(caminho) as AudioStream
	return null


func _tocar_voz(nome: String) -> void:
	voz.stop()
	if nome == "":
		return
	var s := _audio(nome)
	if s != null:
		voz.stream = s
		voz.play()


## Toca várias vozes uma depois da outra (pula as que não existem).
func _tocar_em_seguida(nomes: Array) -> void:
	var lista := nomes.filter(func(n): return str(n) != "" and _audio(str(n)) != null)
	_tocar_voz("" if lista.is_empty() else str(lista[0]))
	if lista.size() > 1:
		var atual := voz.stream
		var resto := lista.slice(1)
		voz.finished.connect(func() -> void:
			if voz.stream == atual:
				_tocar_em_seguida(resto), CONNECT_ONE_SHOT)


## Mostra o texto letra por letra com o som de digitação (gravado pelo Gustavo) tocando
## até o texto terminar de aparecer.
func _digitar(lbl: Label, texto: String, com_som: bool = true) -> void:
	if lbl.has_meta("tw_digitar"):
		var antigo: Tween = lbl.get_meta("tw_digitar")
		if antigo != null and antigo.is_valid():
			antigo.kill()
	lbl.visible_ratio = 0.0
	var tw := lbl.create_tween()
	tw.tween_property(lbl, "visible_ratio", 1.0, clampf(texto.length() * 0.015, 0.3, 2.5))
	lbl.set_meta("tw_digitar", tw)
	digitando.stop()
	var s := _audio("sfx_digitando")
	# Quando há voz gravada, ela toca no lugar da digitação.
	if s == null or not com_som:
		return
	digitando.stream = s
	digitando.play()
	tw.finished.connect(func() -> void:
		if is_instance_valid(digitando):
			digitando.stop())
	lbl.tree_exiting.connect(func() -> void:
		if is_instance_valid(digitando) and tw.is_valid() and tw.is_running():
			digitando.stop())


func _sfx(nome: String) -> void:
	var s := _audio(nome)
	if s != null:
		efeito.stream = s
		efeito.play()


func _iniciar_musica() -> void:
	if musica.playing or _thread_midi != null:
		return
	var caminho := "res://assets/music/trilha.mid"
	if not FileAccess.file_exists(caminho):
		return
	_thread_midi = Thread.new()
	_thread_midi.start(MidiSynth.renderizar_arquivo.bind(caminho))


func _tocar_musica(dados_audio: PackedByteArray) -> void:
	if dados_audio.is_empty():
		return
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MidiSynth.RATE
	wav.stereo = false
	wav.data = dados_audio
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = dados_audio.size() / 2
	musica.stream = wav
	musica.play()
	musica.stream_paused = not musica_ligada


func _carregar_quadros() -> void:
	quadros.clear()
	for n in range(1, 121):
		var t: Texture2D = null
		for ext in [".jpg", ".jpeg", ".png"]:
			t = _tex("res://assets/stopmotion/quadro_%02d%s" % [n, ext])
			if t != null:
				break
		if t == null:
			break
		quadros.append(t)
	if quadros.size() < 4:
		quadros_provisorios = true
		quadros = _gerar_quadros_provisorios(12)


func _gerar_quadros_provisorios(qtd: int) -> Array:
	var lista: Array = []
	for k in range(qtd):
		var img := Image.create_empty(480, 270, false, Image.FORMAT_RGBA8)
		img.fill(Color("2b3a55"))
		img.fill_rect(Rect2i(0, 225, 480, 45), Color("4a5a7a"))
		var cx: int = 30 + int(400.0 * k / float(qtd - 1))
		var cy: int = 200 - int(140.0 * sin(PI * k / float(qtd - 1)))
		for y in range(cy - 22, cy + 23):
			for x in range(cx - 22, cx + 23):
				if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= 484 and x >= 0 and x < 480 and y >= 0 and y < 270:
					img.set_pixel(x, y, C_DESTAQUE)
		lista.append(ImageTexture.create_from_image(img))
	return lista


## Quadrinho em pixel art (Gabriela): robo_normal, robo_acerto, robo_confuso, robo_erro (120 × 160).
func _robo_tex(expr: String = "normal") -> Texture2D:
	for nome in ["robo_" + expr, "robo_normal", "robo"]:
		var t := _tex_primeira("res://assets/img/" + nome)
		if t != null:
			return t
	return null


## Gerente em pixel art (Gabriela): um desenho só (gerente.png); gerente_<expressão> se existir.
func _gerente_tex(expr: String) -> Texture2D:
	var t := _tex_primeira("res://assets/img/gerente_" + expr)
	return t if t != null else _tex_primeira("res://assets/img/gerente")


func _e_provisorio(base: String) -> bool:
	return _tex_primeira(base) == null and _tex_primeira(base + "_normal") == null


## Imagem com rótulo "provisório" por cima quando ainda não há a mídia real.
func _imagem(pai: Control, t: Texture2D, pos: Vector2, tam: Vector2, provisorio: bool) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = t
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = pos
	tr.size = tam
	tr.pivot_offset = tam / 2.0
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(tr)
	# Pixel art ampliada 2× ou mais: sem suavizar. Reduzida: suaviza, para não sumir pixel.
	if t != null and tam.x >= t.get_width() * 2 and tam.y >= t.get_height() * 2:
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if provisorio:
		var l := _rotulo(tr, "provisório", Vector2(0, tam.y - 24), tam.x, 13 if tam.x >= 90 else 9, C_TEXTO, true)
		l.add_theme_color_override("font_outline_color", C_TINTA)
		l.add_theme_constant_override("outline_size", 4)
	return tr


func _robo_img(pai: Control, pos: Vector2, tam: Vector2, expr: String = "normal") -> TextureRect:
	return _imagem(pai, _robo_tex(expr), pos, tam, _e_provisorio("res://assets/img/robo"))


## Retrato do gerente num quadro 256 × 336 (o desenho é um busto: sem o quadro, ele parece cortado).
func _retrato_gerente(pai: Control, expr: String, pos: Vector2) -> Panel:
	var q := _painel(pai, pos, Vector2(256, 336), C_CARTAO, 16, C_TINTA)
	q.clip_contents = true
	_gerente_img(q, expr, Vector2(8, 16), Vector2(240, 320))
	return q


func _gerente_img(pai: Control, expr: String, pos: Vector2, tam: Vector2) -> TextureRect:
	var prov := _e_provisorio("res://assets/img/gerente_" + expr) and _e_provisorio("res://assets/img/gerente")
	return _imagem(pai, _gerente_tex(expr), pos, tam, prov)


# ---------------------------------------------------------------- fontes (contexto/18_fontes.md, todas SIL OFL)
# Cada fonte tem um papel. Símbolos que elas não têm (▶ ◀ ✓ ✗) vêm da fonte padrão do Godot.

const ARQ_FONTES := {
	"titulo": "Bungee-Regular.ttf",
	"texto": "AtkinsonHyperlegible-Regular.ttf",
	"negrito": "AtkinsonHyperlegible-Bold.ttf",
	"mao": "PatrickHand-Regular.ttf",
	"placa": "Overpass-Variavel.ttf:800",
	"visor": "VT323-Regular.ttf",
	"pc": "PixelifySans-Variavel.ttf:600",
	"mono": "IBMPlexMono-Regular.ttf"
}
var _fontes := {}
var _modo_pc := false


func _fonte(papel: String) -> Font:
	if _fontes.has(papel):
		return _fontes[papel]
	var partes: PackedStringArray = str(ARQ_FONTES[papel]).split(":")
	var f: Font = ThemeDB.fallback_font
	var base := load("res://assets/fontes/" + partes[0]) as FontFile
	if base != null:
		base.fallbacks = [ThemeDB.fallback_font]
		f = base
		if partes.size() > 1:
			var v := FontVariation.new()
			v.base_font = base
			var ts := TextServerManager.get_primary_interface()
			v.variation_opentype = {ts.name_to_tag("wght"): int(partes[1])}
			# A Pixelify Sans tem a ligadura "fi" quebrada ("Confirmar" vira "ConArmar"): desligar ligaduras.
			v.opentype_features = {ts.name_to_tag("liga"): 0, ts.name_to_tag("clig"): 0}
			f = v
	_fontes[papel] = f
	return f


func _com_fonte(n: Control, papel: String) -> Control:
	n.add_theme_font_override("font", _fonte(papel))
	return n


# ---------------------------------------------------------------- blocos de interface

func _estilo(cor: Color, raio: int = 16, borda: Color = Color(0, 0, 0, 0), largura_borda: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor
	sb.set_corner_radius_all(raio)
	if borda.a > 0.0:
		sb.border_color = borda
		sb.set_border_width_all(largura_borda)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _painel(pai: Control, pos: Vector2, tam: Vector2, cor: Color, raio: int = 16, borda: Color = Color(0, 0, 0, 0)) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = tam
	p.add_theme_stylebox_override("panel", _estilo(cor, raio, borda))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(p)
	return p


func _rotulo(pai: Control, texto: String, pos: Vector2, largura: float, fonte: int, cor: Color = C_TEXTO, centro: bool = false) -> Label:
	# Ordem importa no Godot 4.7: ligar a quebra de linha antes de definir texto e tamanho,
	# senão o rótulo cresce para a largura do texto inteiro.
	var l := Label.new()
	# Dentro do computador tudo é reduzido a 83,5%: abaixo de 16 fica ilegível no projetor.
	if _modo_pc and fonte < 16:
		fonte = 16
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(largura, 0)
	l.text = texto
	l.add_theme_font_size_override("font_size", fonte)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = pos
	l.size = Vector2(largura, 0)
	if centro:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pai.add_child(l)
	return l


## tipo: normal, principal, verde, vermelho, trancado, discreto
func _botao(pai: Control, texto: String, pos: Vector2, tam: Vector2, acao: Callable, tipo: String = "normal", fonte: int = 20) -> Button:
	var b := Button.new()
	if tam.y >= 90:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.text = texto
	b.position = pos
	b.size = tam
	b.pivot_offset = tam / 2.0
	b.add_theme_font_size_override("font_size", fonte)
	_estilizar_botao(b, tipo)
	if _modo_pc:
		b.add_theme_font_override("font", _fonte("pc"))
	b.pressed.connect(func() -> void: _sfx("sfx_clique"))
	b.pressed.connect(acao)
	b.mouse_entered.connect(func() -> void: if not b.disabled: _crescer(b, 1.05))
	b.mouse_exited.connect(func() -> void: _crescer(b, 1.0))
	pai.add_child(b)
	return b


func _estilizar_botao(b: Button, tipo: String, selecionado: bool = false) -> void:
	var cor := C_CARTAO_CLARO
	var txt := C_TEXTO
	match tipo:
		"principal":
			cor = C_DESTAQUE
			txt = C_TINTA
		"verde":
			cor = C_OK
			txt = C_TINTA
		"vermelho":
			cor = C_VERMELHO_BTN
		"trancado":
			cor = Color("555a66")
		"discreto":
			cor = Color(0, 0, 0, 0)
			txt = C_FRACO
		"certo":
			cor = C_OK
			txt = C_TINTA
		"errado":
			cor = C_ERRO
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		b.add_theme_color_override(k, txt)
	var borda := C_DESTAQUE if selecionado else Color(0, 0, 0, 0)
	b.add_theme_stylebox_override("normal", _estilo(cor, 8, borda))
	b.add_theme_stylebox_override("hover", _estilo(cor.lightened(0.12), 8, C_TINTA if tipo == "principal" else C_DESTAQUE))
	b.add_theme_stylebox_override("pressed", _estilo(cor.darkened(0.12), 8, borda))
	b.add_theme_stylebox_override("disabled", _estilo(cor, 8, borda))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _crescer(n: Control, fator: float) -> void:
	if not is_instance_valid(n):
		return
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector2(fator, fator), 0.12).set_trans(Tween.TRANS_SINE)


func _flutuar(n: Control, altura: float = 8.0) -> void:
	var y0: float = n.position.y
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "position:y", y0 - altura, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "position:y", y0, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _pulsar(n: Control) -> void:
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "scale", Vector2(1.04, 1.04), 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(n, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)


func _ret(r: Rect2, cor: Color) -> void:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.color = cor
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.add_child(c)


## Arte do cenário (pixel art 640 × 360) ocupando a tela toda, ampliada 2× sem suavizar.
func _arte(nome: String, pai: Control) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _tex("res://assets/cenario/" + nome + ".png")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = Vector2.ZERO
	tr.size = Vector2(W, H)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(tr)
	return tr


const FUNDOS_ARTE := {
	"mesa": "escritorio_completo",      # diálogos do gerente: o escritório inteiro
	"titulo": "escritorio_completo",    # tela inicial: o escritório inteiro, escurecido 30%
	"escritorio": "escritorio_fundo",   # escritório jogável: sem os objetos clicáveis
	"quadro": "tela_quadro",            # quadro kanban de perto
	"elevador": "tela_elevador",        # painel de botões do elevador
	"pc": "tela_pc"                     # moldura do monitor
}


## Fundos: os de FUNDOS_ARTE usam a arte do cenário; "liso" = cor lisa (resultados, créditos).
func _usar_fundo(tipo: String) -> void:
	for c in fundo.get_children():
		c.queue_free()
	if FUNDOS_ARTE.has(tipo) and _tex("res://assets/cenario/" + FUNDOS_ARTE[tipo] + ".png") != null:
		_ret(Rect2(0, 0, W, H), Color("141a1a"))
		_arte(FUNDOS_ARTE[tipo], fundo)
		if tipo == "titulo":
			_ret(Rect2(0, 0, W, H), Color(0, 0, 0, 0.3))
		return
	var base := Color("1f2638")
	if tipo == "mesa":
		base = Color("a8a4a1")
	elif tipo == "aco":
		base = Color("b3afa7")
	_ret(Rect2(0, 0, W, H), base)
	if tipo == "mesa":
		_ret(Rect2(0, 436, W, 116), Color("ee8fcd"))
		_ret(Rect2(0, 552, W, 36), Color("8d4f79"))
		_ret(Rect2(0, 588, W, H - 588), Color("6a6a6a"))
		_ret(Rect2(0, 588, 250, H - 588), Color("6d3c61"))
		_ret(Rect2(0, 600, 250, 6), Color("5a3150"))
		_ret(Rect2(840, 588, W - 840, H - 588), Color("6d3c61"))
		_ret(Rect2(1050, 690, 160, 8), Color("4b3a7a"))
	elif tipo == "aco":
		for k in range(0, int(W), 6):
			_ret(Rect2(k, 0, 2, H), Color(1, 1, 1, 0.07 if (k / 6) % 3 == 0 else 0.03))


func _nova_tela(nome: String, tipo_fundo: String = "mesa") -> void:
	_modo_pc = false
	tela.scale = Vector2.ONE
	tela.position = Vector2.ZERO
	tela_atual = nome
	for c in tela.get_children():
		tela.remove_child(c)
		c.queue_free()
	voz.stop()
	_usar_fundo(tipo_fundo)


## Faixa de título com o calendário do intensivo (HUD) sempre visível durante o jogo.
func _faixa(titulo: String, com_musica: bool = false, com_calendario: bool = true, x_titulo: float = 24.0) -> Panel:
	var f := _painel(tela, Vector2.ZERO, Vector2(W, 64), Color(0, 0, 0, 0.55), 0)
	_com_fonte(_rotulo(f, titulo, Vector2(x_titulo, 14), 760 - (x_titulo - 24.0), 28), "titulo")
	var x := W - 24.0
	if com_musica:
		x -= 220.0
		_botao_musica(f, Vector2(x, 10))
		x -= 16.0
	if iniciado and com_calendario:
		var cal := _painel(f, Vector2(x - 150, 14), Vector2(150, 36), C_PAPEL, 8)
		cal.name = "Calendario"
		_rotulo(cal, "Dia %d de %d" % [dia, TOTAL_DIAS], Vector2(0, 3), 150, 20, C_TINTA, true)
	return f


func _botao_musica(pai: Control, pos: Vector2) -> Button:
	var b := _botao(pai, "", pos, Vector2(220, 44), func() -> void: pass, "normal", 17)
	b.text = "Música: " + ("ligada" if musica_ligada else "desligada")
	b.pressed.connect(func() -> void:
		musica_ligada = not musica_ligada
		musica.stream_paused = not musica_ligada
		b.text = "Música: " + ("ligada" if musica_ligada else "desligada"))
	return b


## Toca uma sequência de quadros (índices de `quadros`) em loop.
func _player(pai: Control, pos: Vector2, tam: Vector2, seq: Array, fps: float) -> Panel:
	var p := _painel(pai, pos, tam, Color.BLACK, 10)
	p.clip_contents = true
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size = tam
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(tr)
	if quadros_provisorios:
		_rotulo(p, "quadro provisório", Vector2(10, 6), 300, 14, Color(1, 1, 1, 0.6))
	if seq.is_empty():
		return p
	var st := {"i": 0}
	tr.texture = _quadro_tex(seq[0])
	_aplicar_defeito(tr, int(seq[0]), tam)
	var t := Timer.new()
	t.wait_time = 1.0 / fps
	t.autostart = true
	t.timeout.connect(func() -> void:
		st["i"] = (int(st["i"]) + 1) % seq.size()
		tr.texture = _quadro_tex(seq[st["i"]])
		_aplicar_defeito(tr, int(seq[st["i"]]), tam))
	p.add_child(t)
	return p


## Textura de um quadro; índice >= 100 é a versão "câmera mexida" do quadro (índice - 100).
## Para o player de quadros (fica parado no quadro atual).
func _parar_player(p: Node) -> void:
	for t in p.get_children():
		if t is Timer:
			t.stop()


func _quadro_tex(i: int) -> Texture2D:
	return quadros[i % 100]


func _demo_fps(pai: Control, pos: Vector2, tam: Vector2, fps: int, rotulo: String = "") -> DemoFps:
	var d := DemoFps.new()
	d.position = pos
	d.size = tam
	d.fps = fps
	d.rotulo = rotulo
	d.clip_contents = true
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(d)
	return d


## Balão do robô dentro de uma tela (não bloqueia o jogo).
func _balao(pos: Vector2, largura: float, altura: float = 150.0) -> Dictionary:
	var caixa := _painel(tela, pos, Vector2(largura, altura), C_CARTAO)
	var r := _robo_img(caixa, Vector2(10, 10), Vector2(96, 128))
	_rotulo(caixa, Dados.ROBO, Vector2(118, 8), largura - 130, 18, C_DESTAQUE)
	var lbl := _rotulo(caixa, "", Vector2(118, 34), largura - 130, 18)
	return {"robo": r, "texto": lbl}


func _falar(b: Dictionary, texto: String, humor: String = "", aud: String = "") -> void:
	var lbl: Label = b["texto"]
	lbl.text = texto
	if aud == "":
		aud = _voz_do_texto(texto)
	# Várias vozes em sequência: "fala_aprovado+fala_certo_24fps_suave".
	var vozes := Array(aud.split("+", false))
	var primeira: String = "" if vozes.is_empty() else str(vozes[0])
	_digitar(lbl, texto, primeira == "" or _audio(primeira) == null)
	var r: TextureRect = b["robo"]
	if is_instance_valid(r):
		# Expressão desenhada pela Gabriela: acerto, confuso ou erro.
		var expr := "normal"
		if primeira == str(Dados.FALAS["erro"]["audio"]) or primeira.begins_with("fala_nao_") or texto.begins_with(_erro_texto()):
			expr = "erro"
		elif humor == "feliz":
			expr = "acerto"
		elif humor == "confuso":
			expr = "confuso"
		var t := _robo_tex(expr)
		if t != null:
			r.texture = t
	if is_instance_valid(r) and humor != "":
		var tw := r.create_tween()
		if humor == "feliz":
			for _k in range(2):
				tw.tween_property(r, "position:y", r.position.y - 16, 0.25)
				tw.tween_property(r, "position:y", r.position.y, 0.25)
		elif humor == "confuso":
			for _k in range(2):
				tw.tween_property(r, "rotation", deg_to_rad(-6), 0.1)
				tw.tween_property(r, "rotation", deg_to_rad(6), 0.1)
			tw.tween_property(r, "rotation", 0.0, 0.1)
	_tocar_em_seguida(vozes)


func _aviso(pos: Vector2, largura: float, texto: String) -> Panel:
	var p := _painel(tela, pos, Vector2(largura, 84), Color(0, 0, 0, 0.45), 16)
	_rotulo(p, texto, Vector2(14, 14), largura - 28, 19, C_FRACO, true)
	return p


# ---------------------------------------------------------------- kit de HUD (contexto/15_kit_de_hud.md)

## Barra de lote: uma bolinha por item. Estados: pendente, atual, preenchido, certo, errado.
func _barra_lote(pai: Control, pos: Vector2, estados: Array, tam: float = 40.0, gap: float = 12.0) -> Control:
	var h := Control.new()
	h.position = pos
	h.size = Vector2(estados.size() * (tam + gap) - gap, tam)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.name = "BarraLote"
	pai.add_child(h)
	for k in range(estados.size()):
		var e: String = estados[k]
		var cor := C_CARTAO_CLARO
		var borda := Color(0, 0, 0, 0)
		var simbolo := ""
		var cor_txt := C_TINTA
		match e:
			"atual":
				borda = C_DESTAQUE
			"preenchido":
				cor = C_SM
			"certo":
				cor = C_OK
				simbolo = "✓"
			"errado":
				cor = C_ERRO
				simbolo = "✗"
				cor_txt = C_TEXTO
		var b := _painel(h, Vector2(k * (tam + gap), 0), Vector2(tam, tam), cor, int(tam / 2.0), borda)
		b.set_meta("estado", e)
		if simbolo != "":
			_rotulo(b, simbolo, Vector2(0, tam * 0.12), tam, int(tam * 0.5), cor_txt, true)
	return h


## Barra de meta de qualidade: trilho, preenchimento, linha da meta (70%) e rótulo com o percentual.
func _meta_qualidade(pai: Control, pos: Vector2, pct: int, largura: float = 760.0, meta: int = 70) -> Control:
	var h := Control.new()
	h.position = pos
	h.size = Vector2(largura, 44)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.name = "MetaQualidade"
	pai.add_child(h)
	var trilho_w := largura - 76.0
	_rotulo(h, "meta %d%%" % meta, Vector2(trilho_w * meta / 100.0 - 60, -6), 120, 18, C_FRACO, true)
	var trilho := _painel(h, Vector2(0, 20), Vector2(trilho_w, 20), Color("10141e"), 10)
	var cheio := _painel(trilho, Vector2.ZERO, Vector2(0, 20), C_OK if pct >= meta else C_DESTAQUE, 10)
	cheio.create_tween().tween_property(cheio, "size:x", trilho_w * clampi(pct, 0, 100) / 100.0, 0.5).set_trans(Tween.TRANS_SINE)
	var linha := ColorRect.new()
	linha.color = C_PAPEL
	linha.position = Vector2(trilho_w * meta / 100.0 - 2, 16)
	linha.size = Vector2(4, 28)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(linha)
	_rotulo(h, "%d%%" % pct, Vector2(trilho_w + 8, 16), 68, 20, C_OK if pct >= meta else C_DESTAQUE)
	return h


## Resultado de uma pergunta sem ambiguidade: faixa verde "Você acertou!" ou vermelha "Você errou.",
## com a resposta certa escrita em branco (a opção certa também fica verde).
## `explica` (opcional): uma linha com o porquê (a conta ou a frase do Manual).
func _veredito(pai: Control, pos: Vector2, largura: float, certo: bool, certa: String = "", explica: String = "") -> Panel:
	var alt := 56.0 if certo or certa == "" else 94.0
	# Vermelho escurecido no erro: texto branco com contraste 5,3:1 (o vermelho da paleta dá 3,6:1).
	var p := _painel(pai, pos, Vector2(largura, alt), C_OK if certo else Color("b33a3e"), 10, C_TINTA)
	p.name = "Veredito"
	var cor := C_TINTA if certo else C_TEXTO
	_com_fonte(_rotulo(p, "✓  Você acertou!" if certo else "✗  Você errou.", Vector2(16, 12), largura - 32, 22, cor), "negrito")
	var y := 48.0
	if not certo and certa != "":
		var lc := _rotulo(p, "A certa (em verde): " + certa, Vector2(16, 52), largura - 32, 18, C_TEXTO)
		# A resposta certa pode quebrar em 2 linhas: o "Por quê" vem depois dela, sem encostar.
		y = 52.0 + _linhas_do_rotulo(lc, largura - 32.0) * 26.0 + 8.0
		p.size.y = y + 8.0
	if explica != "":
		var le := _rotulo(p, "Por quê: " + explica, Vector2(16, y), largura - 32, 17, cor)
		le.name = "Explica"
		var fs := le.get_theme_font_size("font_size")
		p.size.y = y + _linhas_do_rotulo(le, largura - 32.0) * (fs + 8.0) + 10.0
	return p


## Quantas linhas um rótulo com quebra ocupa (pela largura real do texto, com folga).
func _linhas_do_rotulo(le: Label, largura: float) -> int:
	var fs := le.get_theme_font_size("font_size")
	var larg_txt := le.get_theme_font("font").get_string_size(le.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	return maxi(1, ceili(larg_txt * 1.08 / largura))


## Etiqueta no canto de uma opção já respondida: "✓ certa", "✓ sua resposta" ou "✗ sua resposta".
func _etiqueta_opcao(bt: Button, texto: String, cor_txt: Color) -> void:
	_rotulo(bt, texto, Vector2(10, 4), bt.size.x - 20, 15, cor_txt)


## Selo "100%" (certo de primeira) ou "CORRIGIDO!" (certo depois de corrigir).
func _selo(texto: String, pos: Vector2) -> Control:
	var p := _painel(tela, pos, Vector2(160, 56), C_OK, 8, C_TINTA)
	p.name = "Selo"
	_rotulo(p, texto, Vector2(0, 12), 160, 22 if texto.length() <= 5 else 18, C_TINTA, true)
	p.pivot_offset = Vector2(80, 28)
	p.rotation = deg_to_rad(-8)
	p.scale = Vector2(1.8, 1.8)
	p.create_tween().tween_property(p, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return p


func _estados_cartoes() -> Array:
	var e: Array = []
	for c in cartoes:
		match c["status"]:
			"feito": e.append("certo" if c["acertou"] == true else "errado")
			"fazendo": e.append("atual")
			_: e.append("pendente")
	return e


# ---------------------------------------------------------------- diálogos

## Voz do gerente gravada pelo Gustavo: assets/audio/gerente_<nome> (lista em contexto/21_falas_do_gerente.md).
## Sem o arquivo, o texto aparece com o som de digitação, como antes.
func _fala_gerente(texto: String, expr: String = "normal", aud: String = "") -> Dictionary:
	return {"quem": "gerente", "expr": expr, "texto": texto, "audio": aud}


## Nome do arquivo de voz do gerente para uma chave de Dados.FALAS_GERENTE (usouIA -> gerente_usou_ia).
func _voz_gerente(chave: String) -> String:
	var nomes := {"usouIA": "usou_ia", "naoUsouIA": "nao_usou_ia", "naoFoi": "nao_foi"}
	return "gerente_" + str(nomes.get(chave, chave))


func _dialogo(falas: Array, ao_fim: Callable) -> void:
	_dialogo_passo(falas, 0, ao_fim)


func _dialogo_passo(falas: Array, i: int, ao_fim: Callable) -> void:
	for c in camada_dialogo.get_children():
		camada_dialogo.remove_child(c)
		c.queue_free()
	if i >= falas.size():
		camada_dialogo.visible = false
		voz.stop()
		ao_fim.call()
		return
	camada_dialogo.visible = true
	var f: Dictionary = falas[i]
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.5)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	camada_dialogo.add_child(veu)
	var gerente: bool = f.get("quem", "") == "gerente"
	# Retratos 120 × 160 ampliados 2× (240 × 320), apoiados na base da tela.
	if gerente:
		_gerente_img(camada_dialogo, str(f.get("expr", "normal")), Vector2(116, H - 340), Vector2(240, 320))
	else:
		var r := _robo_img(camada_dialogo, Vector2(116, H - 340), Vector2(240, 320), str(f.get("expr", "normal")))
		_flutuar(r)
	var caixa := _painel(camada_dialogo, Vector2(380, H - 280), Vector2(860, 240), C_CARTAO)
	_rotulo(caixa, (Dados.GERENTE + " · gerente") if gerente else Dados.ROBO, Vector2(26, 16), 600, 24, C_DESTAQUE)
	var texto: String = f["texto"]
	var lbl := _rotulo(caixa, texto, Vector2(26, 56), 808, 23)
	var aud: String = str(f.get("audio", ""))
	if aud == "" and not gerente:
		aud = _voz_do_texto(texto)
	_digitar(lbl, texto, aud == "" or _audio(aud) == null)
	var b := _botao(caixa, "Continuar >", Vector2(640, 168), Vector2(196, 56), func() -> void: _dialogo_passo(falas, i + 1, ao_fim), "principal")
	b.grab_focus()
	_tocar_voz(aud)


# ---------------------------------------------------------------- save automático
# Um save só, gravado sozinho a cada passo importante (escritório, cartão aberto, resultado,
# troca de dia, avaliação). FileAccess.store_var guarda os tipos do Godot (int continua int).
# O teste automático usa outro arquivo, para nunca apagar o save de quem joga.

var _fase := "escritorio"   # escritorio | avaliacao | final


func _arquivo_save() -> String:
	var args := OS.get_cmdline_user_args()
	return "user://save_teste.dat" if args.has("--teste") or args.has("--teste-erros") else "user://save.dat"


func _tem_save() -> bool:
	return FileAccess.file_exists(_arquivo_save())


func _salvar() -> void:
	if not iniciado:
		return
	var f := FileAccess.open(_arquivo_save(), FileAccess.WRITE)
	if f == null:
		return
	f.store_var({
		"versao": 1, "fase": _fase, "dia": dia, "cartoes": cartoes, "historico": historico,
		"tipos_vistos": tipos_vistos, "final_info": final_info, "intro_vista": intro_vista,
		"manual_visto": manual_visto, "tutorial_visto": tutorial_visto, "pc_visto": pc_visto,
		"proximo_id": proximo_id, "proxima_entrega": proxima_entrega, "dificuldade": dificuldade
	})


func _apagar_save() -> void:
	if _tem_save():
		DirAccess.remove_absolute(_arquivo_save())


func _carregar_save() -> bool:
	if not _tem_save():
		return false
	var f := FileAccess.open(_arquivo_save(), FileAccess.READ)
	if f == null:
		return false
	var d = f.get_var()
	if not d is Dictionary or int(d.get("versao", 0)) != 1:
		return false
	iniciado = true
	_fase = d["fase"]
	dia = d["dia"]
	cartoes = d["cartoes"]
	historico = d["historico"]
	tipos_vistos = d["tipos_vistos"]
	final_info = d["final_info"]
	intro_vista = d["intro_vista"]
	manual_visto = d["manual_visto"]
	tutorial_visto = d["tutorial_visto"]
	pc_visto = d["pc_visto"]
	proximo_id = d["proximo_id"]
	proxima_entrega = d["proxima_entrega"]
	dificuldade = int(d.get("dificuldade", 0))
	quiz = {}
	retorno_manual = {}
	return true


func _continuar_jogo() -> void:
	if not _carregar_save():
		_tela_titulo()
		return
	_iniciar_musica()
	match _fase:
		"avaliacao": _avaliacao_final()
		"final": _tela_ranking()
		_: _tela_escritorio()


## Novo jogo: se já existe um save, pergunta antes de apagar.
func _novo_jogo() -> void:
	if not _tem_save():
		_iniciar_musica()
		_iniciar_jogo()
		return
	_fechar_menu()
	camada_menu.visible = true
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.6)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	camada_menu.add_child(veu)
	var caixa := _painel(camada_menu, Vector2(340, 200), Vector2(600, 300), C_CARTAO, 16, C_DESTAQUE)
	caixa.name = "ModalNovoJogo"
	_com_fonte(_rotulo(caixa, "Recomeçar do zero?", Vector2(30, 24), 540, 28, C_DESTAQUE), "titulo")
	_rotulo(caixa, "Você tem um jogo em andamento. Começar um novo jogo apaga o último save, e não dá para desfazer.", Vector2(30, 80), 540, 21)
	_botao(caixa, "Apagar e recomeçar", Vector2(30, 216), Vector2(280, 56), func() -> void:
		_fechar_menu()
		_apagar_save()
		_iniciar_musica()
		_iniciar_jogo(), "vermelho")
	_botao(caixa, "Cancelar", Vector2(326, 216), Vector2(244, 56), _fechar_menu, "principal")


# ---------------------------------------------------------------- título e créditos

func _tela_titulo() -> void:
	_nova_tela("titulo", "titulo")
	# Escurece o cenário para o logo e os botões se destacarem (azul do fundo antigo, 70%).
	var veu := ColorRect.new()
	veu.color = Color(C_FUNDO, 0.7)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.size = Vector2(W, H)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(veu)
	var logo := _tex_primeira("res://assets/img/logo")
	if logo != null:
		var l := _imagem(tela, logo, Vector2(210, 40), Vector2(860, 270), false)
		_pulsar(l)
	else:
		var t := _rotulo(tela, "QUADRO A QUADRO", Vector2(0, 110), W, 92, C_DESTAQUE, true)
		_com_fonte(t, "titulo")
		t.pivot_offset = Vector2(W / 2.0, 60)
		t.add_theme_color_override("font_shadow_color", Color("7a3c12"))
		t.add_theme_constant_override("shadow_offset_y", 6)
		_pulsar(t)
	_rotulo(tela, "Intensivo de %d dias: uma demo sobre animação" % TOTAL_DIAS, Vector2(0, 340), W, 26, C_TEXTO, true)
	var y := 400.0
	if _tem_save():
		_botao(tela, "Continuar", Vector2(500, y), Vector2(280, 56), _continuar_jogo, "principal")
		y += 70.0
	_botao(tela, "Novo jogo", Vector2(500, y), Vector2(280, 56), _novo_jogo, "normal" if _tem_save() else "principal")
	_botao(tela, "Créditos", Vector2(500, y + 70.0), Vector2(280, 56), _tela_creditos)
	var todos: Array = []
	for k in range(quadros.size()):
		todos.append(k)
	_player(tela, Vector2(W - 330, H - 199), Vector2(300, 169), todos, 12)
	_botao_musica(tela, Vector2(24, 650))
	# Dificuldade do próximo Novo jogo (o jogo em andamento continua com a dele).
	var bd := _botao(tela, "", Vector2(256, 650), Vector2(240, 44), func() -> void: pass, "normal", 17)
	bd.text = "Dificuldade: " + NOMES_DIFICULDADE[dificuldade]
	bd.pressed.connect(func() -> void:
		dificuldade = 1 if dificuldade == 0 else (-1 if dificuldade == 1 else 0)
		bd.text = "Dificuldade: " + NOMES_DIFICULDADE[dificuldade])


func _tela_creditos() -> void:
	_nova_tela("creditos", "liso")
	_faixa("Créditos", false, false)
	var linhas := [
		"Quadro a Quadro",
		"Demo educativa sobre Animação como recurso para Sistemas Multimídia",
		"",
		"Gustavo Teixeira Bione (01250733) e Gabriela Caetano Correa (01701267) · turma 6NA",
		"Gustavo: fotos do stop motion, cenário em pixel art, vídeo e efeitos sonoros" + ("" if _e_provisorio("res://assets/img/logo") else " e o logo vetorial"),
		"Gabriela: falas gravadas do Quadrinho, pixel art do Quadrinho e do gerente e a música MIDI",
		"Feito em Godot Engine 4 (GDScript)",
		"Apoio na programação: Claude (assistente de IA)",
		"Fontes (SIL Open Font License): Bungee, Atkinson Hyperlegible, Patrick Hand,
Overpass, VT323, Pixelify Sans e IBM Plex Mono",
		"",
		"Sistemas Multimídia, 2026"
	]
	_rotulo(tela, "\n".join(linhas), Vector2(100, 110), W - 200, 23, C_TEXTO, true)
	_voltar("◀ Voltar ao menu", _tela_titulo)
	_botao(tela, "Modo apresentação (P)", Vector2(1010, 660), Vector2(250, 44), _abrir_menu_apresentacao, "discreto", 15)


# ---------------------------------------------------------------- desenhos dos minigames novos

## Objeto do cenário em pixel art: só conta o clique em cima do desenho (pixel com cor),
## não no retângulo inteiro. A arte é 640 × 360 e aparece ampliada 2× (1280 × 720).
class ObjetoPixel extends Button:
	var mascara: Image

	func _has_point(p: Vector2) -> bool:
		if mascara == null:
			return false
		var q := Vector2i(int(p.x / 2.0), int(p.y / 2.0))
		if q.x < 0 or q.y < 0 or q.x >= mascara.get_width() or q.y >= mascara.get_height():
			return false
		return mascara.get_pixelv(q).a > 0.08


## CelFolha: quadro montado em camadas (Base de papel + uma folha de celuloide por quadro).
class CenaCel extends Control:
	const REF := Vector2(520, 300)   # desenha em 520 x 300 e escala para o tamanho real
	var camadas: Array = []
	var quadro := 0
	var tocando := false
	var fixo := -1   # >= 0: mostra só este quadro, parado (tira "quadro a quadro")
	var timer: Timer

	func _ready() -> void:
		clip_contents = true
		timer = Timer.new()
		timer.wait_time = 0.3
		add_child(timer)
		timer.timeout.connect(_passo)
		if tocando and fixo < 0:
			timer.start()

	func _passo() -> void:
		quadro = (quadro + 1) % 4
		queue_redraw()

	func tocar(sim: bool) -> void:
		tocando = sim
		if timer == null:
			return
		if sim:
			timer.start()
		else:
			timer.stop()
		queue_redraw()

	func _cenario(d: Vector2, tom: float) -> void:
		var w := REF.x
		var h := REF.y
		draw_rect(Rect2(d, Vector2(w, h * 0.72)), Color("8fc6e8").darkened(tom))
		draw_rect(Rect2(d + Vector2(0, h * 0.72), Vector2(w, h * 0.28)), Color("6aa84f").darkened(tom))
		draw_circle(d + Vector2(w * 0.86, h * 0.18), h * 0.08, Color("ffd166"))
		draw_rect(Rect2(d + Vector2(w * 0.12, h * 0.44), Vector2(w * 0.04, h * 0.28)), Color("7a5233"))
		draw_circle(d + Vector2(w * 0.14, h * 0.4), h * 0.12, Color("3f8a3a").darkened(tom))
		draw_rect(Rect2(d + Vector2(w * 0.62, h * 0.46), Vector2(w * 0.16, h * 0.26)), Color("e8c4a8").darkened(tom))
		draw_colored_polygon(PackedVector2Array([d + Vector2(w * 0.6, h * 0.46), d + Vector2(w * 0.7, h * 0.33), d + Vector2(w * 0.8, h * 0.46)]), Color("b33a3e"))

	func _personagem(k: int, alfa: float, x_fixo: float = -1.0) -> void:
		var x := REF.x * (0.22 + 0.17 * k) if x_fixo < 0.0 else REF.x * x_fixo
		var y := REF.y * 0.74 - (12.0 if k % 2 == 1 and x_fixo < 0.0 else 0.0)
		var cor := Color(1.0, 0.54, 0.24, alfa)
		var tinta := Color(0.08, 0.1, 0.15, alfa)
		draw_rect(Rect2(x - 14, y - 62, 28, 44), cor)
		draw_circle(Vector2(x, y - 78), 16, cor)
		draw_line(Vector2(x - 8, y - 18), Vector2(x - 16 + (k % 2) * 12, y), tinta, 5)
		draw_line(Vector2(x + 8, y - 18), Vector2(x + 16 - (k % 2) * 12, y), tinta, 5)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("141a26"))
		if camadas.size() < 5:
			return
		var q := quadro if fixo < 0 else fixo
		draw_set_transform(Vector2.ZERO, 0.0, size / REF)
		var base: Dictionary = camadas[0]
		if base["c"]:
			_cenario(Vector2.ZERO, 0.0)
		if base["p"]:
			# Personagem desenhado na Base: fica parado em todos os quadros (um clone congelado).
			_personagem(0, 1.0, 0.9)
		var folha: Dictionary = camadas[q + 1]
		if folha["c"]:
			# Cenário redesenhado à mão em cada folha: nunca fica igual, a cena treme e muda de tom.
			_cenario(Vector2([-14, 10, -6, 14][q], [8, -10, 12, -4][q]), [0.0, 0.2, 0.08, 0.26][q])
		if folha["p"]:
			_personagem(q, 1.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var f: Font = _MONO if _MONO != null else ThemeDB.fallback_font
		if fixo < 0:
			draw_string(f, Vector2(12, 26), "Quadro %d de 4" % (q + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		else:
			draw_rect(Rect2(0, 0, 22, 20), Color(0, 0, 0, 0.6))
			draw_string(f, Vector2(6, 15), str(q + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)


## Interpola: objeto entre dois quadros-chave; o computador gera os intermediários.
class CenaInterp extends Control:
	var k1: Dictionary = {}
	var k9: Dictionary = {}
	var curva := "reta"
	var gerado := false
	var quadro := 0
	var n := 9            # total de quadros (2 chaves + intermediários)
	var auto := false     # manual: toca sozinho, em loop
	var timer: Timer

	func _ready() -> void:
		clip_contents = true
		timer = Timer.new()
		timer.wait_time = 1.0 / 8.0
		add_child(timer)
		timer.timeout.connect(_passo)
		if auto:
			timer.start()

	func _passo() -> void:
		if auto:
			quadro = (quadro + 1) % n
		elif quadro < n - 1:
			quadro += 1
		else:
			timer.stop()   # toca uma vez e fica parado no quadro final
		queue_redraw()

	func terminou() -> bool:
		return quadro == n - 1 and (timer == null or timer.is_stopped())

	func tocar() -> void:
		quadro = 0
		if timer != null:
			timer.start()
		queue_redraw()

	func parar() -> void:
		if timer != null:
			timer.stop()
		quadro = 0
		queue_redraw()

	func pose(t: float) -> Dictionary:
		var e := t if curva == "reta" else t * t * (3.0 - 2.0 * t)
		return {
			"x": lerpf(float(k1["x"]), float(k9["x"]), e),
			"rot": lerpf(float(k1["rot"]), float(k9["rot"]), e),
			"cor": Color(str(k1["cor"])).lerp(Color(str(k9["cor"])), e),
			"forma": lerpf(float(k1["forma"]), float(k9["forma"]), e)
		}

	func _objeto(p: Dictionary, alfa: float) -> void:
		var c := Vector2(70.0 + (size.x - 140.0) * float(p["x"]), size.y * 0.5)
		var r := minf(48.0, size.y * 0.3)
		var ang := deg_to_rad(float(p["rot"]))
		var pts := PackedVector2Array()
		for i in range(40):
			var a := TAU * i / 40.0
			var v := Vector2(cos(a), sin(a))
			var q := v / maxf(absf(v.x), absf(v.y)) * 0.88
			pts.append(c + v.lerp(q, float(p["forma"])).rotated(ang) * r)
		var cor: Color = p["cor"]
		cor.a = alfa
		draw_colored_polygon(pts, cor)
		draw_line(c, c + Vector2(r * 0.9, 0).rotated(ang), Color(1, 1, 1, alfa), 6)
		draw_circle(c, 6, Color(0.08, 0.1, 0.15, alfa))

	func _draw() -> void:
		var f: Font = _MONO if _MONO != null else ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO, size), Color("141a26"))
		if k1.is_empty():
			return
		var ult := float(n - 1)
		if not gerado:
			# Só as duas chaves: a inicial forte e a final apagada. Sem intermediários não há animação.
			_objeto(pose(1.0), 0.3)
			_objeto(pose(0.0), 1.0)
			draw_string(f, Vector2(14, 26), "Só as 2 chaves (início forte, fim apagado)", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("aab3cc"))
			draw_string(f, Vector2(14, size.y - 14), "Gere os intermediários para ver a animação.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("aab3cc"))
			return
		for k in range(1, n - 1):
			_objeto(pose(k / ult), 0.13)
		_objeto(pose(quadro / ult), 1.0)
		var chave := quadro == 0 or quadro == n - 1
		draw_string(f, Vector2(14, 26), "Quadro %d de %d%s" % [quadro + 1, n, "  (chave)" if chave else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("aab3cc"))
		if not auto and terminou():
			draw_string(f, Vector2(14, size.y - 14), "Fim. Clique em Testar para ver de novo.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("aab3cc"))


## Desenho pequeno de uma pose do Interpola (posição na trilha, giro, cor e forma), para os botões.
class IconePose extends Control:
	var pose: Dictionary = {}

	func _draw() -> void:
		if pose.is_empty():
			return
		var w := size.x
		var h := size.y
		draw_rect(Rect2(Vector2.ZERO, size), Color("141a26"))
		draw_line(Vector2(6, h - 6), Vector2(w - 6, h - 6), Color("3a4560"), 2)
		var r := minf(13.0, h * 0.32)
		var c := Vector2(6.0 + r + (w - 12.0 - 2.0 * r) * float(pose["x"]), h * 0.45)
		var ang := deg_to_rad(float(pose["rot"]))
		var pts := PackedVector2Array()
		for i in range(32):
			var a := TAU * i / 32.0
			var v := Vector2(cos(a), sin(a))
			var q := v / maxf(absf(v.x), absf(v.y)) * 0.88
			pts.append(c + v.lerp(q, float(pose["forma"])).rotated(ang) * r)
		draw_colored_polygon(pts, Color(str(pose["cor"])))
		draw_line(c, c + Vector2(r * 0.9, 0).rotated(ang), Color.WHITE, 3)


# ---------------------------------------------------------------- intensivo: dias e cartões

func _reiniciar_intensivo() -> void:
	iniciado = true
	_fase = "escritorio"
	manual_visto = false
	dia = 1
	historico = []
	tipos_vistos = []
	final_info = {}
	quiz = {}
	retorno_manual = {}
	tutorial_visto = {}
	pc_visto = false
	intro_vista = {"sm": false, "fps": false}
	cartoes = _gerar_cartoes(1)


func _iniciar_jogo() -> void:
	_reiniciar_intensivo()
	_nova_tela("chegada")
	_dialogo([
		_fala_gerente(Dados.FALAS_GERENTE["chegada"], "normal", _voz_gerente("chegada")),
		_fala_gerente(Dados.FALAS_GERENTE["ia"], "satisfeita", _voz_gerente("ia"))
	], func() -> void: _tela_escritorio())


func _numero_entrega() -> String:
	proxima_entrega += randi_range(1, 7)
	return "#%03d" % proxima_entrega


## Trecho da animação: n quadros em ordem, a partir de um ponto sorteado.
## Com o stop motion completo (72 quadros a 24 qps), pula quadros entre as fotos do trecho,
## para o movimento entre uma foto e outra ficar visível. Os últimos quadros (parados) ficam de fora.
func _trecho(n: int) -> Array:
	var total := quadros.size()
	# Menos fotos = mais espaço entre elas, para o movimento ficar claro (6 → a cada 4, 9 → 3, 12 → 2).
	var passo := (4 if n <= 6 else (3 if n <= 9 else 2)) if total >= 48 else 1
	n = mini(n, total)
	var limite := total if total <= 12 else mini(total, 66)
	var ultimo_inicio := maxi(0, limite - 1 - (n - 1) * passo)
	var inicio := randi_range(0, ultimo_inicio)
	var lista: Array = []
	for k in range(n):
		lista.append(mini(inicio + k * passo, total - 1))
	return lista


func _sequencia_certa() -> Array:
	var a: Array = []
	for k in range(quadros.size()):
		a.append(k)
	return a


func _params_montar(nivel: String) -> Dictionary:
	var n: int = {"facil": 6, "medio": 9, "dificil": 12}.get(nivel, 12)
	return {"indices": _trecho(n), "defeitos": DEFEITOS_NIVEL.get(nivel, [[1]]).pick_random()}


func _params_revisar_sm(nivel: String) -> Dictionary:
	var certa := _trecho(12)
	var n := certa.size()
	var p := {"entrega": _numero_entrega(), "trecho": certa}
	if randf() < 0.3:
		p.merge({"seq": certa, "certa": "aprovado", "motivo": "Todos os quadros estão na ordem certa: o movimento é contínuo."})
		return p
	var erros: Array = {"facil": ["distantes"], "medio": ["vizinhos", "faltando"], "dificil": ["repetido", "vizinhos", "faltando"]}[nivel]
	var erro: String = erros.pick_random()
	var seq := certa.duplicate()
	var k := randi_range(2, n - 3)
	var motivo := ""
	if erro == "distantes":
		var a := n / 3
		var z := (2 * n) / 3
		var tmp = seq[a]
		seq[a] = seq[z]
		seq[z] = tmp
		motivo = "Dois quadros estavam trocados, por isso o movimento dava um pulo."
	elif erro == "vizinhos":
		var tmp2 = seq[k]
		seq[k] = seq[k + 1]
		seq[k + 1] = tmp2
		motivo = "Dois quadros vizinhos estavam trocados: o objeto ia e voltava."
	elif erro == "faltando":
		seq.remove_at(k)
		motivo = "Faltava um quadro: o objeto saltava no meio do movimento."
	else:
		seq.insert(k, seq[k])
		motivo = "Um quadro estava repetido: o movimento travava."
	p.merge({"seq": seq, "certa": "devolvido", "erro": erro, "motivo": motivo})
	return p


func _params_ajustar_fps(nivel: String) -> Dictionary:
	# Fácil: o pedido diz o número; normal: o cliente mostra uma bola de referência; difícil: texto técnico.
	return {"pedido": [6, 12, 24].pick_random(), "tecnico": nivel == "dificil", "referencia": nivel == "medio"}


func _params_revisar_fps(nivel: String) -> Dictionary:
	var op: Dictionary = {
		"facil": {"regras": [24], "entregas": [6, 24]},
		"medio": {"regras": [24, 12], "entregas": [6, 12, 24]},
		"dificil": {"regras": [24, 12], "entregas": [12, 24]}
	}[nivel]
	var regra: int = op["regras"].pick_random()
	var correta := randf() < 0.3
	var fps := regra
	if not correta:
		var outras: Array = op["entregas"].filter(func(f): return f != regra)
		fps = outras.pick_random()
	return {"entrega": _numero_entrega(), "regra": regra, "fps": fps, "certa": "aprovado" if correta else "devolvido"}


func _milhar(n: int) -> String:
	var s := str(n)
	if n >= 1000:
		s = s.substr(0, s.length() - 3) + "." + s.substr(s.length() - 3)
	return s


## Um pedido da Calculadora de Quadros 98, já com o valor deixado pela equipe (certo ou errado).
func _item_orcamento(it: Dictionary) -> Dictionary:
	match it["tipo"]:
		"imagens":
			var s: int = it["s"]
			var f: int = it["f"]
			var p := s * f
			var dur := "1 minuto" if s == 60 else "%d segundos" % s
			it["pergunta"] = "Animação de %s a %d quadros por segundo. Quantas imagens precisamos fazer?" % [dur, f]
			it["opcoes"] = _embaralhar([_milhar(p), _milhar(s + f), _milhar(p * 2), _milhar(p / 2)])
			it["certa"] = _milhar(p)
			it["explica"] = "%d × %d = %s imagens." % [s, f, _milhar(p)]
			it["conta"] = "imagens = segundos × qps = %d × %d = %s imagens." % [s, f, _milhar(p)]
		"duracao":
			it["pergunta"] = "A equipe fez 24 quadros para durar 2 segundos (12 quadros por segundo). O player tocou a 24 quadros por segundo, sem quadros novos. Quanto tempo durou?"
			it["opcoes"] = _embaralhar(["1 s", "2 s", "4 s", "0,5 s"])
			it["certa"] = "1 s"
			it["explica"] = "24 ÷ 24 = 1 segundo: tocada a 24 qps sem quadros novos, a animação de 12 qps fica duas vezes mais rápida."
			it["conta"] = "duração = quadros ÷ qps = 24 ÷ 24 = 1 segundo (e não os 2 segundos planejados)."
		_:
			var f2: int = it["f"]
			it["pergunta"] = "O jogo do cliente roda a %d quadros por segundo. Para animação em tempo real, aprovamos?" % f2
			it["opcoes"] = ["Aprovar", "Reprovar"]
			it["certa"] = "Aprovar" if f2 >= 15 else "Reprovar"
			it["conta"] = "%d qps %s 15 qps, o mínimo do tempo real: %s." % [f2, "é maior ou igual a" if f2 >= 15 else "é menor que", "aprovar" if f2 >= 15 else "reprovar"]
			it["explica"] = "Tempo real precisa de pelo menos 15 quadros por segundo, e %d está %s disso. Para manter a taxa, o frame buffer usa dois buffers: um mostra o quadro atual e o outro prepara o próximo." % [f2, "acima" if f2 >= 15 else "abaixo"]
	var certa: String = it["certa"]
	var erradas: Array = it["opcoes"].filter(func(o): return o != certa)
	it["equipe"] = certa if randf() < 0.4 else erradas.pick_random()
	return it


## Fácil: 3 contas curtas; normal: 4 (com 1 minuto e tempo real); difícil: 5 (mais uma conta sorteada).
func _params_orcamento(nivel: String) -> Dictionary:
	var itens: Array = []
	if nivel == "facil":
		itens = [
			_item_orcamento({"tipo": "imagens", "s": 2, "f": 12}),
			_item_orcamento({"tipo": "imagens", "s": 3, "f": [8, 12].pick_random()}),
			_item_orcamento({"tipo": "duracao"})
		]
	else:
		itens = [
			_item_orcamento({"tipo": "imagens", "s": 60, "f": 24}),
			_item_orcamento({"tipo": "imagens", "s": 2, "f": 12}),
			_item_orcamento({"tipo": "duracao"}),
			_item_orcamento({"tipo": "tempo_real", "f": [8, 10, 12, 30, 60].pick_random()})
		]
		if nivel == "dificil":
			itens.append(_item_orcamento({"tipo": "imagens", "s": [5, 10, 30].pick_random(), "f": [12, 30].pick_random()}))
	return {"itens": _embaralhar(itens)}


func _camadas_certas() -> Array:
	var a: Array = [{"c": true, "p": false}]
	for _k in range(4):
		a.append({"c": false, "p": true})
	return a


func _params_celuloide(nivel: String) -> Dictionary:
	var cam := _camadas_certas()
	# Fácil: 1 erro (e a contagem dá a dica); normal: 2; difícil: 3.
	var correta := nivel != "facil" and randf() < 0.2
	if not correta:
		var erros := _embaralhar(["cenario_folha", "personagem_base", "sem_cenario_base", "falta_personagem"])
		for e in erros.slice(0, {"facil": 1, "medio": 2}.get(nivel, 3)):
			match e:
				"cenario_folha":
					for k in [1, 2, 3, 4]:
						cam[k]["c"] = true
				"personagem_base":
					cam[0]["p"] = true
				"sem_cenario_base":
					cam[0]["c"] = false
				_:
					cam[randi_range(1, 4)]["p"] = false
	return {"entrega": _numero_entrega(), "camadas": cam, "certa": "aprovado" if correta else "devolvido"}


func _pedidos_keyframe() -> Array:
	var azul := "4f7fd9"
	var verm := "e5484d"
	return [
		{"texto": "A bola sai da esquerda e vai até a direita dando meia volta (girando 180°). O movimento tem de ser suave: acelera no começo e freia no fim.",
		 "poses1": [{"rotulo": "Esquerda, sem girar", "x": 0.0, "rot": 0.0, "cor": azul, "forma": 0.0},
					{"rotulo": "Direita, sem girar", "x": 1.0, "rot": 0.0, "cor": azul, "forma": 0.0},
					{"rotulo": "Centro, sem girar", "x": 0.5, "rot": 0.0, "cor": azul, "forma": 0.0}],
		 "poses9": [{"rotulo": "Direita, meia volta", "x": 1.0, "rot": 180.0, "cor": azul, "forma": 0.0},
					{"rotulo": "Direita, sem girar", "x": 1.0, "rot": 0.0, "cor": azul, "forma": 0.0},
					{"rotulo": "Esquerda, meia volta", "x": 0.0, "rot": 180.0, "cor": azul, "forma": 0.0}],
		 "certo": {"k1": 0, "k9": 0, "curva": "suave"},
		 "explica": "Em 2D, o objeto é transladado e girado um pouco a cada quadro. A curva suave faz como as curvas cúbicas da coreografia 3D: acelera e freia."},
		{"texto": "No centro da tela, um círculo azul se transforma num quadrado vermelho (morphing com mudança de cor), em ritmo constante.",
		 "poses1": [{"rotulo": "Círculo azul", "x": 0.5, "rot": 0.0, "cor": azul, "forma": 0.0},
					{"rotulo": "Quadrado azul", "x": 0.5, "rot": 0.0, "cor": azul, "forma": 1.0},
					{"rotulo": "Círculo vermelho", "x": 0.5, "rot": 0.0, "cor": verm, "forma": 0.0}],
		 "poses9": [{"rotulo": "Quadrado vermelho", "x": 0.5, "rot": 0.0, "cor": verm, "forma": 1.0},
					{"rotulo": "Quadrado azul", "x": 0.5, "rot": 0.0, "cor": azul, "forma": 1.0},
					{"rotulo": "Círculo vermelho", "x": 0.5, "rot": 0.0, "cor": verm, "forma": 0.0}],
		 "certo": {"k1": 0, "k9": 0, "curva": "reta"},
		 "quadros": 17,
		 "explica": "Morphing transforma uma imagem em outra por interpolação. E mudar de cor também é animação, mesmo sem movimento."}
	]


## Fácil: 1 pedido com no máximo 1 campo errado; normal: 2 pedidos; difícil: 2 pedidos e até 2 campos errados.
func _params_keyframe(nivel: String) -> Dictionary:
	var lista := _pedidos_keyframe()
	if nivel == "facil":
		lista = [lista.pick_random()]
	for p in lista:
		var eq: Dictionary = p["certo"].duplicate()
		if randf() < 0.75:
			var campos := _embaralhar(["k1", "k9", "curva"])
			var qtd := 2 if nivel == "dificil" and randf() < 0.5 else 1
			for campo in campos.slice(0, qtd):
				match campo:
					"k1":
						eq["k1"] = randi_range(1, 2)
					"k9":
						eq["k9"] = randi_range(1, 2)
					_:
						eq["curva"] = "reta" if eq["curva"] == "suave" else "suave"
		p["equipe"] = eq
	return {"pedidos": lista}


## Fácil: 3 clientes; normal: 4; difícil: todos (5).
func _params_pedidos(lista: String, nivel: String = "dificil") -> Dictionary:
	var dados: Array = Dados.PEDIDOS[lista]
	var idx: Array = []
	var opcoes := {}
	for k in range(dados.size()):
		idx.append(k)
		var d: Dictionary = dados[k]
		opcoes[str(k)] = _embaralhar(d["etapas"] if d.get("tipo", "") == "ordem" else d["opcoes"])
	var qtd: int = mini(dados.size(), {"facil": 3, "medio": 4}.get(nivel, dados.size()))
	return {"lista": lista, "itens": _embaralhar(idx).slice(0, qtd), "opcoes": opcoes}


func _criar_cartao(tipo: String, nivel: String) -> Dictionary:
	var params: Dictionary
	match tipo:
		"montar_sm": params = _params_montar(nivel)
		"revisar_sm": params = _params_revisar_sm(nivel)
		"ajustar_fps": params = _params_ajustar_fps(nivel)
		"revisar_fps": params = _params_revisar_fps(nivel)
		"orcamento": params = _params_orcamento(nivel)
		"celuloide": params = _params_celuloide(nivel)
		"keyframe": params = _params_keyframe(nivel)
		"pedidos_tecnicas": params = _params_pedidos("tecnicas", nivel)
		_: params = _params_pedidos("computador", nivel)
	var c := {"id": proximo_id, "tipo": tipo, "nivel": nivel, "params": params, "status": "afazer", "acertou": null, "dicas": 0}
	proximo_id += 1
	return c


## Cartões do dia pela tabela Dados.DIAS_GODOT ("revisao" sorteia Corrigir stop motion ou Corrigir FPS).
func _gerar_cartoes(d: int) -> Array:
	var cfg: Dictionary = Dados.DIAS_GODOT[d - 1]
	var tipos: Array = cfg["cartoes"]
	var niveis: Array = cfg["nivel"]
	var lista: Array = []
	for k in range(tipos.size()):
		var t: String = tipos[k]
		if t == "revisao":
			t = ["revisar_sm", "revisar_fps"].pick_random()
		if not tipos_vistos.has(t):
			tipos_vistos.append(t)
		var nv: String = niveis[mini(k, niveis.size() - 1)]
		var ordem_niveis := ["facil", "medio", "dificil"]
		nv = ordem_niveis[clampi(ordem_niveis.find(nv) + dificuldade, 0, 2)]
		lista.append(_criar_cartao(t, nv))
	return lista


func _texto_cartao(c: Dictionary) -> String:
	var p: Dictionary = c["params"]
	match c["tipo"]:
		"montar_sm": return "%d quadros" % p["indices"].size()
		"revisar_sm", "celuloide": return "Entrega " + str(p["entrega"])
		"ajustar_fps":
			if p["tecnico"]:
				return "pedido técnico"
			return "copiar a referência" if p.get("referencia", false) else "pedido: %d fps" % p["pedido"]
		"revisar_fps": return "Entrega " + str(p["entrega"])
		"orcamento": return "%d pedidos" % p["itens"].size()
		"keyframe": return "1 pedido" if p["pedidos"].size() == 1 else "%d pedidos" % p["pedidos"].size()
		"pedidos_tecnicas", "pedidos_computador": return "%d clientes" % p["itens"].size()
	return ""


func _minigame(c: Dictionary) -> String:
	return Dados.CARTOES[c["tipo"]]["minigame"]


func _cor_mg(mg: String) -> Color:
	return {"sm": C_SM, "fps": C_FPS, "calc": Color("9be7a1"), "cel": Color("f2a7c3"), "key": Color("c3a6ff"), "ped": Color("e9dcc0")}.get(mg, C_PAPEL)


func _resumo_dia(lista: Array) -> Dictionary:
	var erros := {}
	var acertos := 0
	var dicas := 0
	for c in lista:
		dicas += int(c["dicas"])
		if c["status"] == "feito":
			if c["acertou"] == true:
				acertos += 1
			else:
				var tema: String = Dados.CARTOES[c["tipo"]]["tema"]
				erros[tema] = int(erros.get(tema, 0)) + 1
	var pior := "stop motion"
	var maior := 0
	for t in erros.keys():
		if int(erros[t]) > maior:
			maior = int(erros[t])
			pior = t
	return {"dia": dia, "total": lista.size(), "acertos": acertos, "dicas": dicas, "tema_mais_errado": pior}


# ---------------------------------------------------------------- escritório (tela central)
# Cenário provisório (base: imagem de referência do Gustavo): quadro branco com o kanban no meio,
# computador à direita, gerente à esquerda, seta "Finalizar o dia" embaixo à direita.
# Só o kanban e o computador são clicáveis. O Quadrinho não aparece aqui: ele vive no computador.

var cartao_aberto := -1   # id do cartão aberto no computador
var camada_transicao: ColorRect
var _lbl_gerente: Label


func _tela_mesa(_abrindo: int = -1) -> void:
	_tela_escritorio()


func _todas_feitas() -> bool:
	return cartoes.all(func(c): return c["status"] == "feito")


func _ultimo_dia() -> bool:
	return Dados.DIAS_GODOT[dia - 1].get("avaliacaoFinal", false)


## Transição em fade entre lugares (escritório, quadro, computador, elevador).
func _transicao(depois: Callable) -> void:
	if camada_transicao == null:
		camada_transicao = ColorRect.new()
		camada_transicao.color = Color(0, 0, 0, 0)
		camada_transicao.set_anchors_preset(Control.PRESET_FULL_RECT)
		camada_transicao.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(camada_transicao)
	move_child(camada_transicao, get_child_count() - 1)
	camada_transicao.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := camada_transicao.create_tween()
	tw.tween_property(camada_transicao, "color:a", 1.0, 0.18)
	await tw.finished
	depois.call()
	var tw2 := camada_transicao.create_tween()
	tw2.tween_property(camada_transicao, "color:a", 0.0, 0.18)
	await tw2.finished
	camada_transicao.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Botão de voltar: sempre no canto superior esquerdo.
func _voltar(texto: String, acao: Callable, pai: Control = null, largura: float = 224.0) -> Button:
	var b := _botao(pai if pai != null else tela, texto, Vector2(12 if largura >= 200.0 else 6, 7), Vector2(largura, 44), acao, "normal", 16)
	b.name = "Voltar"
	return b


## Objeto clicável do cenário em pixel art: contorno branco e etiqueta ao passar o mouse.
## arquivo_mascara: área clicável, quando parte do objeto fica atrás de outra camada (o elevador atrás da mesa).
func _objeto_pixel(arquivo: String, nome: String, id: String, acao: Callable, pos_etiqueta: Vector2, arquivo_mascara: String = "") -> ObjetoPixel:
	var bt := ObjetoPixel.new()
	bt.flat = true
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		bt.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	bt.position = Vector2.ZERO
	bt.size = Vector2(W, H)
	bt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bt.name = id
	var t := _tex("res://assets/cenario/" + (arquivo_mascara if arquivo_mascara != "" else arquivo) + ".png")
	bt.mascara = t.get_image() if t != null else null
	tela.add_child(bt)
	_arte(arquivo, bt)
	var contorno := _arte(arquivo + "_contorno", bt)
	contorno.name = "Contorno"
	contorno.visible = false
	var etiqueta := _painel(tela, pos_etiqueta, Vector2(260, 38), C_TINTA, 8, C_TEXTO)
	_rotulo(etiqueta, nome, Vector2(0, 6), 260, 18, C_TEXTO, true)
	etiqueta.visible = false
	bt.pressed.connect(func() -> void:
		_sfx("sfx_clique")
		acao.call())
	bt.mouse_entered.connect(func() -> void:
		contorno.visible = true
		etiqueta.visible = true)
	bt.mouse_exited.connect(func() -> void:
		contorno.visible = false
		etiqueta.visible = false)
	return bt


func _falar_gerente_escritorio(texto: String) -> void:
	if _lbl_gerente != null and is_instance_valid(_lbl_gerente):
		_lbl_gerente.text = texto


## Escritório (arte do cenário): elevador à esquerda (ir embora), quadro de tarefas no meio,
## computador à direita. Só esses três são clicáveis.
func _tela_escritorio() -> void:
	cartao_aberto = -1
	retorno_manual = {}
	_fase = "escritorio"
	_salvar()
	_nova_tela("escritorio", "escritorio")
	# Camadas, de trás para a frente: fundo → elevador → mesa → quadro → monitor.
	_objeto_pixel("obj_elevador", "Elevador: ir embora", "ObjElevador", func() -> void: _transicao(_tela_elevador), Vector2(86, 340), "obj_elevador_mascara")
	if _tex("res://assets/cenario/escritorio_mesa.png") != null:
		_arte("escritorio_mesa", tela)
	_objeto_pixel("obj_quadro", "Quadro de tarefas", "ObjKanban", _tela_kanban, Vector2(511, 318))
	_objeto_pixel("obj_pc", "Computador", "ObjComputador", func() -> void:
		_transicao(func() -> void: _entrar_pc(_tela_computador)), Vector2(930, 300))

	# HUD na parede livre, em cima à direita.
	var cal := _painel(tela, Vector2(884, 12), Vector2(150, 36), C_PAPEL, 8, C_TINTA)
	cal.name = "Calendario"
	_com_fonte(_rotulo(cal, "Dia %d de %d" % [dia, TOTAL_DIAS], Vector2(0, 3), 150, 20, C_TINTA, true), "mao")
	_barra_lote(tela, Vector2(884, 58), _estados_cartoes(), 30.0, 8.0)
	_botao(tela, "◀ Menu inicial", Vector2(1076, 8), Vector2(192, 48), func() -> void:
		_salvar()
		_tela_titulo(), "normal", 16)

	# Recado do gerente sobre a mesa.
	var balao := _painel(tela, Vector2(436, 604), Vector2(420, 104), C_PAPEL, 10, C_TINTA)
	balao.rotation = deg_to_rad(-1.0)
	_com_fonte(_rotulo(balao, "Recado de " + Dados.GERENTE, Vector2(14, 4), 392, 18, Color("8a4b14")), "mao")
	_lbl_gerente = _rotulo(balao, "", Vector2(14, 28), 392, 18, C_TINTA)
	_com_fonte(_lbl_gerente, "mao")
	var pendentes := cartoes.filter(func(c): return c["status"] != "feito").size()
	var em_andamento := cartoes.filter(func(c): return c["status"] == "fazendo").size()
	if pendentes == 0:
		_falar_gerente_escritorio("Quadro limpo! Pegue o elevador, à esquerda, para " + ("ir à avaliação final." if _ultimo_dia() else "encerrar o dia."))
	elif em_andamento > 0:
		_falar_gerente_escritorio("Você tem tarefa em andamento no computador. Pode continuar ou pegar outra no quadro.")
	else:
		_falar_gerente_escritorio("Clique no quadro para escolher uma tarefa. O trabalho é feito no computador.")


# ---------------------------------------------------------------- quadro kanban (visto de perto)

## Colunas desenhadas na arte (tela_quadro.png): x e largura de A fazer, Em andamento, Concluído.
const COLUNAS_QUADRO := [[76.0, 340.0], [450.0, 358.0], [842.0, 362.0]]
## Altura da área dos post-its: de y 276 até antes do fim das divisórias (deixa a moldura marrom livre).
const KANBAN_ALTURA := 324.0


func _tela_kanban() -> void:
	_nova_tela("kanban", "quadro")
	_voltar("◀ Voltar ao escritório", func() -> void: _transicao(_tela_escritorio))
	_barra_lote(tela, Vector2(1080, 14), _estados_cartoes(), 26.0, 8.0)
	var pendentes := cartoes.filter(func(c): return c["status"] != "feito").size()
	var chaves := ["afazer", "fazendo", "feito"]
	for ci in range(3):
		var lista := cartoes.filter(func(c): return c["status"] == chaves[ci])
		var x: float = COLUNAS_QUADRO[ci][0]
		var larg: float = COLUNAS_QUADRO[ci][1]
		# Os post-its ficam acima do fim das divisórias da arte (y 600): se não couberem, a coluna rola.
		var n := lista.size() + (1 if ci == 0 and _ultimo_dia() else 0)
		var sobra := n * 76 + 8 > KANBAN_ALTURA
		var larg_c := larg - 22.0 if sobra else larg
		var rol := _rolagem(tela, Vector2(x - 6, 276), Vector2(larg + (0.0 if sobra else 14.0), KANBAN_ALTURA))
		rol.name = "Coluna%d" % ci
		var conteudo := Control.new()
		conteudo.custom_minimum_size = Vector2(larg_c + 12, n * 76 + 8)
		conteudo.mouse_filter = Control.MOUSE_FILTER_PASS
		rol.add_child(conteudo)
		for k in range(lista.size()):
			_desenhar_cartao(conteudo, lista[k], Vector2(6, 4 + k * 76), larg_c)
		if ci == 0 and _ultimo_dia():
			_cartao_avaliacao(conteudo, Vector2(6, 4 + lista.size() * 76), larg_c, pendentes == 0)
	var dica := ("Tudo feito! Clique em Avaliação final, aqui no quadro, ou desça pelo elevador do escritório." if _ultimo_dia() else "Tudo feito! Volte ao escritório e pegue o elevador para sair.") if pendentes == 0 else "Clique num cartão de \"A fazer\" ou \"Em andamento\": ele vai para o computador. Dá para sair no meio e trocar de tarefa."
	var l := _rotulo(tela, dica, Vector2(60, 672), 1160, 17, C_PAPEL, true)
	l.add_theme_color_override("font_outline_color", C_TINTA)
	l.add_theme_constant_override("outline_size", 6)


## Área com rolagem vertical e barra grossa (fácil de pegar com o mouse no projetor).
func _rolagem(pai: Control, pos: Vector2, tam: Vector2, cor_barra: Color = C_DESTAQUE) -> ScrollContainer:
	var r := ScrollContainer.new()
	r.position = pos
	r.size = tam
	r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_barra_grossa(r, cor_barra)
	pai.add_child(r)
	return r


func _barra_grossa(r: ScrollContainer, cor_barra: Color = C_DESTAQUE) -> void:
	var vb := r.get_v_scroll_bar()
	vb.custom_minimum_size.x = 14
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = Color(0, 0, 0, 0.3)
	trilho.set_corner_radius_all(7)
	trilho.content_margin_left = 7
	trilho.content_margin_right = 7
	var pega := StyleBoxFlat.new()
	pega.bg_color = cor_barra
	pega.set_corner_radius_all(7)
	var pega_luz := pega.duplicate()
	pega_luz.bg_color = cor_barra.lightened(0.25)
	vb.add_theme_stylebox_override("scroll", trilho)
	vb.add_theme_stylebox_override("scroll_focus", trilho)
	vb.add_theme_stylebox_override("grabber", pega)
	vb.add_theme_stylebox_override("grabber_highlight", pega_luz)
	vb.add_theme_stylebox_override("grabber_pressed", pega_luz)


func _botao_invisivel(pai: Control, tam: Vector2, acao: Callable) -> Button:
	var bt := Button.new()
	bt.flat = true
	bt.size = tam
	bt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	bt.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	bt.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	bt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bt.pressed.connect(acao)
	pai.add_child(bt)
	return bt


func _desenhar_cartao(col: Control, c: Dictionary, pos: Vector2, largura: float) -> void:
	var info: Dictionary = Dados.CARTOES[c["tipo"]]
	var borda := C_TEXTO if c["status"] == "fazendo" else Color(0, 0, 0, 0)
	var t := _painel(col, pos, Vector2(largura, 72), _cor_mg(info["minigame"]), 8, borda)
	t.pivot_offset = Vector2(largura / 2.0, 36)
	if c["status"] == "feito":
		t.modulate = Color(1, 1, 1, 0.85)
	_com_fonte(_rotulo(t, info["nome"], Vector2(12, 8), largura - 50, 18, C_TINTA), "mao")
	var sub := str(info["app"]) + " · " + _texto_cartao(c)
	if c["status"] == "fazendo":
		sub += " · em andamento"
	_rotulo(t, sub, Vector2(12, 40), largura - 50, 14, C_TINTA)
	if c["status"] == "feito":
		var ok: bool = c["acertou"] == true
		var m := _painel(t, Vector2(largura - 26, 46), Vector2(36, 36), C_OK if ok else C_ERRO, 18, C_TINTA)
		_rotulo(m, "✓" if ok else "✗", Vector2(0, 2), 36, 20, C_TINTA if ok else C_TEXTO, true)
	else:
		var bt := _botao_invisivel(t, Vector2(largura, 72), func() -> void:
			_sfx("sfx_clique")
			_abrir_cartao(c))
		bt.set_meta("cartao_id", c["id"])
		bt.mouse_entered.connect(func() -> void: _crescer(t, 1.03))
		bt.mouse_exited.connect(func() -> void: _crescer(t, 1.0))


## Cartão laranja da avaliação final (último dia): libera quando as tarefas acabam.
func _cartao_avaliacao(col: Control, pos: Vector2, largura: float, liberado: bool) -> void:
	var t := _painel(col, pos, Vector2(largura, 72), C_DESTAQUE, 8)
	t.pivot_offset = Vector2(largura / 2.0, 36)
	if not liberado:
		t.modulate = Color(1, 1, 1, 0.55)
	_rotulo(t, "Avaliação final", Vector2(12, 8), largura - 24, 18, C_TINTA)
	_rotulo(t, "pronta: clique aqui" if liberado else "depois das tarefas", Vector2(12, 40), largura - 24, 16, C_TINTA)
	if liberado:
		_pulsar(t)
		var bt := _botao_invisivel(t, Vector2(largura, 72), func() -> void:
			_sfx("sfx_clique")
			_transicao(_avaliacao_final))
		bt.name = "CartaoAvaliacao"


## Leva o cartão ao computador (fica em "Fazendo" até ser concluído).
func _abrir_cartao(c: Dictionary) -> void:
	if c["status"] == "afazer":
		c["status"] = "fazendo"
	cartao_aberto = c["id"]
	_salvar()
	_transicao(func() -> void: _entrar_pc(func() -> void: _abrir_tarefa(c)))


func cartao_ativo() -> Variant:
	for c in cartoes:
		if c["id"] == cartao_aberto:
			return c
	return null


## Na primeira vez no computador, o Quadrinho se apresenta e dá a definição de animação.
func _entrar_pc(depois: Callable) -> void:
	if pc_visto:
		depois.call()
		return
	pc_visto = true
	_tela_computador()
	_dialogo([Dados.FALAS["abertura"], Dados.FALAS["definicao"]], depois)


func _abrir_tarefa(c: Dictionary) -> void:
	cartao_aberto = c["id"]
	var mg := _minigame(c)
	var abrir: Callable
	match c["tipo"]:
		"montar_sm": abrir = _tarefa_montar
		"ajustar_fps": abrir = _tarefa_ajustar_fps
		"revisar_sm": abrir = _tarefa_revisar_sm
		"revisar_fps": abrir = _tarefa_revisar_fps
		"orcamento": abrir = _tarefa_orcamento
		"celuloide": abrir = _tarefa_celuloide
		"keyframe": abrir = _tarefa_keyframe
		_: abrir = _tarefa_pedidos
	if intro_vista.has(mg) and not intro_vista[mg]:
		intro_vista[mg] = true
		_nova_tela("intro", "liso")
		_faixa_app("Lanterna OS", "Abrindo " + str(Dados.CARTOES[c["tipo"]]["app"]))
		_dialogo([Dados.FALAS["stopmotion"] if mg == "sm" else Dados.FALAS["fps"]], func() -> void: abrir.call(c))
	else:
		abrir.call(c)


## Marca o resultado do cartão na hora (acerto ou erro é revelado logo).
func _registrar(c: Dictionary, acertou: bool) -> void:
	c["status"] = "feito"
	c["acertou"] = acertou
	_salvar()


# ---------------------------------------------------------------- computador (Lanterna OS)
# Layout de todo programa (referência Photosoup do Gustavo): barra laranja com ◀ no canto,
# área de trabalho à esquerda (x 24..848), ferramentas à direita (x 864..1256) e o painel do
# Quadrinho embaixo à direita.

const TX := 864.0
const TW := 392.0
## Barra de meta (70%): sempre no mesmo lugar, na coluna da direita, logo acima do painel do Quadrinho.
const META_POS := Vector2(TX, 428)


## Área da tela dentro da moldura do monitor (tela_pc.png): de (56, 56) a (1224, 660).
## O programa inteiro (1280 × 720) é reduzido para caber nela.
const PC_ESCALA := 0.835
const PC_POS := Vector2(105, 57)


## Barra de título de programa (laranja), dentro da moldura do monitor.
func _faixa_app(app: String, titulo: String, txt_voltar: String = "", acao_voltar: Callable = Callable()) -> Panel:
	_modo_pc = true   # botões do computador usam a fonte pixel
	_usar_fundo("pc")
	tela.scale = Vector2(PC_ESCALA, PC_ESCALA)
	tela.position = PC_POS
	var f := _painel(tela, Vector2.ZERO, Vector2(W, 58), C_DESTAQUE, 0)
	var sbf: StyleBoxFlat = f.get_theme_stylebox("panel")
	sbf.corner_radius_top_left = 18
	sbf.corner_radius_top_right = 18
	var x := 14.0
	if txt_voltar != "":
		_voltar(txt_voltar, acao_voltar, f)
		x = 250.0
	var icone := _painel(f, Vector2(x, 11), Vector2(36, 36), C_PAPEL, 8, C_TINTA)
	_rotulo(icone, ICONE_APP.get(app, app.substr(0, 1)), Vector2(0, 4), 36, 20 if ICONE_APP.get(app, "x").length() == 1 else 15, C_TINTA, true)
	_com_fonte(_rotulo(f, app + "  ·  " + titulo, Vector2(x + 48, 14), W - x - 260, 22, C_TINTA), "pc")
	if iniciado:
		var cal := _painel(f, Vector2(W - 184, 11), Vector2(150, 36), C_PAPEL, 8, C_TINTA)
		cal.name = "Calendario"
		_rotulo(cal, "Dia %d de %d" % [dia, TOTAL_DIAS], Vector2(0, 3), 150, 20, C_TINTA, true)
	return f


## Letra (ou símbolo) do ícone de cada programa: Calculadora e CelFolha não podem ter o mesmo "C".
const ICONE_APP := {"Calculadora de Quadros 98": "98", "Calculadora 98": "98", "Bastidores": "▶", "Projetor": "▶", "Lanterna OS": "L"}


## Painel do Quadrinho (só existe dentro do computador): ícone, texto, botão Manual e passo do tutorial.
func _painel_quadrinho(c: Variant, pos: Vector2 = Vector2(TX, 478), tam: Vector2 = Vector2(TW, 228)) -> Dictionary:
	var caixa := _painel(tela, pos, tam, C_CARTAO, 14, C_CARTAO_CLARO)
	caixa.name = "PainelQuadrinho"
	var r := _robo_img(caixa, Vector2(10, 12), Vector2(56, 74))
	_com_fonte(_rotulo(caixa, Dados.ROBO + " · IA do estúdio", Vector2(76, 8), tam.x - 90, 17, C_DESTAQUE), "pc")
	var lbl := _rotulo(caixa, "", Vector2(76, 34), tam.x - 86, 18)
	lbl.name = "TextoQuadrinho"
	var bm :=_botao(caixa, "Manual", Vector2(tam.x - 132, tam.y - 48), Vector2(120, 38), func() -> void:
		if c is Dictionary:
			_perguntar_quadrinho(c)
		else:
			_manual_inicio(), "normal", 16)
	bm.name = "BotaoManual"
	var prox := _botao(caixa, "Próximo ▶", Vector2(12, tam.y - 48), Vector2(150, 38), func() -> void: pass, "principal", 16)
	prox.visible = false
	return {"robo": r, "texto": lbl, "manual": bm, "proximo": prox, "caixa": caixa}


# ---- tutorial do Quadrinho (primeira vez de cada tipo de tarefa)

var _moldura_destaque: Control = null


func _destacar(alvo: String) -> void:
	_limpar_destaque()
	var no := tela.find_child(alvo, true, false) as Control
	if no == null:
		no = _achar_botao(alvo, tela)
	if no == null:
		return
	var m := Panel.new()
	m.name = "Destaque"
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = Color("ffd166")
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(12)
	m.add_theme_stylebox_override("panel", sb)
	var gr := no.get_global_rect()
	m.position = tela.get_global_transform().affine_inverse() * gr.position - Vector2(8, 8)
	m.size = gr.size / tela.scale.x + Vector2(16, 16)
	m.z_index = 20
	tela.add_child(m)
	var tw := m.create_tween().set_loops()
	tw.tween_property(m, "modulate:a", 0.25, 0.5)
	tw.tween_property(m, "modulate:a", 1.0, 0.5)
	_moldura_destaque = m


func _limpar_destaque() -> void:
	if _moldura_destaque != null and is_instance_valid(_moldura_destaque):
		_moldura_destaque.queue_free()
	_moldura_destaque = null


func _iniciar_tutorial(c: Dictionary, b: Dictionary, padrao: String) -> void:
	if c["status"] == "feito":
		return
	var tipo: String = c["tipo"]
	if not c.has("tut"):
		if tutorial_visto.get(tipo, false):
			_falar(b, padrao + " " + str(Dados.FALAS["sempreManual"]["texto"]))
			return
		tutorial_visto[tipo] = true
		c["tut"] = 0
	_passo_tutorial(c, b)


## Modal "Primeira vez": exemplo resolvido, um passo por vez (Dados.AJUDA[..]["passos"], o mesmo do Manual).
func _modal_exemplo(tipo: String, ao_fechar: Callable) -> void:
	var idx: int = int(Dados.AJUDA_POR_CARTAO.get(tipo, -1))
	var aj: Dictionary = Dados.AJUDA[idx] if idx >= 0 else {}
	var passos: Array = aj.get("passos", [])
	if passos.is_empty():
		ao_fechar.call()
		return
	_fechar_menu()
	camada_menu.visible = true
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.6)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	camada_menu.add_child(veu)
	var caixa := _painel(camada_menu, Vector2(140, 36), Vector2(1000, 648), C_CARTAO, 16, C_DESTAQUE)
	caixa.name = "ModalExemplo"
	_com_fonte(_rotulo(caixa, "Primeira vez · " + str(aj["titulo"]), Vector2(28, 18), 944, 26, C_DESTAQUE), "titulo")
	_rotulo(caixa, "Um exemplo resolvido, passo a passo. Ele fica no Manual para consultar depois.", Vector2(28, 60), 944, 17, C_FRACO)
	var area := _painel(caixa, Vector2(28, 92), Vector2(944, 262), C_PAPEL, 12)
	var dentro := Control.new()
	dentro.position = Vector2(16, 14)
	dentro.size = Vector2(912, 234)
	dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(dentro)
	if str(aj.get("exemplo", "")) != "":
		_exemplo(dentro, str(aj["exemplo"]))
	elif str(aj.get("carta", "")) != "":
		_rotulo(dentro, str(aj["carta"]), Vector2(10, 70), 892, 24, C_TINTA)
	var st := {"i": 0}
	var lbl_n := _rotulo(caixa, "", Vector2(28, 370), 944, 18, C_DESTAQUE)
	var lbl_t := _rotulo(caixa, "", Vector2(28, 400), 944, 22, C_TEXTO)
	lbl_t.name = "TextoPasso"
	var ant := _botao(caixa, "◀ Anterior", Vector2(28, 568), Vector2(220, 56), func() -> void: pass)
	var prox := _botao(caixa, "Próximo ▶", Vector2(712, 568), Vector2(260, 56), func() -> void: pass, "principal")
	var mostrar := func() -> void:
		var i: int = st["i"]
		var marcas := ""
		for k in range(passos.size()):
			marcas += "●" if k == i else "○"
		lbl_n.text = "Passo %d de %d   %s" % [i + 1, passos.size(), marcas]
		lbl_t.text = str(passos[i])
		ant.disabled = i == 0
		prox.text = "Próximo ▶" if i + 1 < passos.size() else "Começar a tarefa ✓"
	ant.pressed.connect(func() -> void:
		st["i"] = maxi(0, int(st["i"]) - 1)
		mostrar.call())
	prox.pressed.connect(func() -> void:
		_sfx("sfx_clique")
		if int(st["i"]) + 1 < passos.size():
			st["i"] = int(st["i"]) + 1
			mostrar.call()
		else:
			_fechar_menu()   # chama ao_fechar (guardado em _ao_fechar_modal)
	)
	mostrar.call()
	# Fechar com Esc (ou P) também continua o tutorial, senão ele ficaria parado no passo 0.
	_ao_fechar_modal = ao_fechar


func _passo_tutorial(c: Dictionary, b: Dictionary) -> void:
	var passos: Array = Dados.TUTORIAL.get(c["tipo"], [])
	var i: int = c["tut"]
	var prox: Button = b["proximo"]
	_limpar_destaque()
	if i == 0:
		# Primeira vez: o modal com o exemplo resolvido; ao fechar, o Quadrinho mostra cada parte da tela.
		_falar(b, "Primeira vez nesta tarefa! Veja o exemplo passo a passo. Depois eu te mostro cada parte da tela.")
		prox.visible = false
		_modal_exemplo(c["tipo"], func() -> void:
			if int(c.get("tut", -1)) == 0:
				c["tut"] = 1
			if is_instance_valid(prox):
				_passo_tutorial(c, b))
		return
	elif i - 1 < passos.size():
		var p: Dictionary = passos[i - 1]
		_falar(b, "Passo %d de %d: %s" % [i, passos.size(), p["texto"]])
		_destacar(str(p["alvo"]))
		prox.text = "Próximo ▶" if i < passos.size() else "Entendi ✓"
	else:
		c.erase("tut")
		prox.visible = false
		_falar(b, "Agora é com você. " + str(Dados.FALAS["sempreManual"]["texto"]))
		return
	prox.visible = true
	for con in prox.pressed.get_connections():
		prox.pressed.disconnect(con["callable"])
	prox.pressed.connect(func() -> void:
		_sfx("sfx_clique")
		c["tut"] = int(c["tut"]) + 1
		_passo_tutorial(c, b))


func _fim_tutorial(c: Dictionary, b: Dictionary) -> void:
	c.erase("tut")
	var prox: Button = b["proximo"]
	if is_instance_valid(prox):
		prox.visible = false
	_limpar_destaque()


func _sair_do_computador() -> void:
	cartao_aberto = -1
	retorno_manual = {}
	_transicao(_tela_escritorio)


## Área de trabalho: programas, tarefas em andamento e o Quadrinho.
func _tela_computador() -> void:
	cartao_aberto = -1
	retorno_manual = {}
	_nova_tela("computador", "liso")
	_faixa_app("Lanterna OS", "Área de trabalho", "◀ Sair do computador", _sair_do_computador)
	var b := _painel_quadrinho(null)
	_falar(b, "Cada programa abre as tarefas dele que você pegou no quadro. " + str(Dados.FALAS["sempreManual"]["texto"]))
	var apps := [
		["QuadroShop", "Stop motion", "sm"], ["VelociPlayer", "Quadros por segundo", "fps"],
		["Calculadora 98", "Orçamento", "calc"], ["CelFolha", "Camadas", "cel"],
		["Interpola", "Quadros-chave", "key"], ["Pedidos.exe", "Clientes", "ped"],
		["Manual", "Quadrinho / Manual", "manual"], ["Bastidores", "Time-lapse do cenário", "video"],
		["Projetor", "Stop motion completo", "projecao"]
	]
	for k in range(apps.size()):
		var a: Array = apps[k]
		var tipo: String = a[2]
		var ic := _painel(tela, Vector2(24 + (k % 4) * 206, 72 + (k / 4) * 192), Vector2(194, 180), C_CARTAO, 16)
		ic.pivot_offset = Vector2(97, 90)
		var cor := C_PAPEL if tipo == "manual" else (C_CARTAO_CLARO if tipo == "video" or tipo == "projecao" else _cor_mg(tipo))
		var q := _painel(ic, Vector2(57, 14), Vector2(80, 80), cor, 12, C_TINTA)
		_rotulo(q, ICONE_APP.get(a[0], a[0].substr(0, 1)), Vector2(0, 14), 80, 40, C_TINTA, true)
		_com_fonte(_rotulo(ic, a[0], Vector2(6, 100), 182, 17, C_TEXTO, true), "pc")
		_rotulo(ic, a[1], Vector2(6, 146), 182, 16, C_FRACO, true)
		var bt := _botao_invisivel(ic, Vector2(194, 180), func() -> void:
			_sfx("sfx_clique")
			if tipo == "manual":
				_manual_inicio()
				return
			if tipo == "video":
				_tela_bastidores()
				return
			if tipo == "projecao":
				_tela_projecao()
				return
			var lista := cartoes.filter(func(c): return c["status"] == "fazendo" and _minigame(c) == tipo)
			if lista.is_empty():
				_falar(b, "Nenhuma tarefa deste programa em andamento. Escolha uma no quadro kanban do escritório.", "confuso")
			else:
				_abrir_tarefa(lista[0]))
		bt.name = "App" + {"manual": "Manual", "video": "Bastidores", "projecao": "Projetor"}.get(tipo, tipo)
		bt.mouse_entered.connect(func() -> void: _crescer(ic, 1.05))
		bt.mouse_exited.connect(func() -> void: _crescer(ic, 1.0))
	var painel := _painel(tela, Vector2(TX, 72), Vector2(TW, 386), C_CARTAO, 16)
	_rotulo(painel, "Tarefas em andamento", Vector2(18, 12), TW - 36, 20, C_DESTAQUE)
	var andamento := cartoes.filter(func(c): return c["status"] == "fazendo")
	if andamento.is_empty():
		_rotulo(painel, "Nenhuma. Pegue uma tarefa no quadro kanban do escritório.", Vector2(18, 52), TW - 36, 17, C_FRACO)
	for k in range(andamento.size()):
		var c: Dictionary = andamento[k]
		var bt2 := _botao(painel, "▶ " + str(Dados.CARTOES[c["tipo"]]["nome"]), Vector2(18, 50 + k * 64), Vector2(TW - 36, 54), func() -> void: _abrir_tarefa(c), "normal", 17)
		bt2.clip_text = true


func _perguntar_quadrinho(c: Dictionary) -> void:
	c["dicas"] = int(c["dicas"]) + 1
	if int(c.get("tut", -1)) == 0:
		c["tut"] = 1
	pagina = int(Dados.AJUDA_POR_CARTAO[c["tipo"]])
	retorno_manual = {"cartao": c, "texto": "Abri o tópico desta tarefa: passo a passo, exemplo e a teoria por trás. Quando terminar, clique em ◀ Voltar ao programa, no canto de cima."}
	_tela_manual()


## Concluir: o Quadrinho conta um "Você sabia?" e volta ao escritório.
func _concluir_botao(c: Dictionary, pos: Vector2, largura: float, altura: float = 56.0) -> Button:
	# Depois de responder, o botão de aprovar/confirmar (já desativado) some: fica só o Concluir.
	for n in tela.find_children("*", "Button", true, false):
		var bt := n as Button
		if bt.disabled and bt.text in ["APROVAR", "Confirmar resposta", "Confirmar entrega", "Confirmar"]:
			bt.visible = false
	return _botao(tela, "Concluir tarefa", pos, Vector2(largura, altura), func() -> void:
		var fato: String = Dados.VOCE_SABIA.get(c["tipo"], "")
		if fato != "":
			_dialogo([{"texto": "Você sabia? " + fato}] + _fala_proxima_tarefa(), _sair_do_computador)
		else:
			_sair_do_computador(), "principal", 20)


## Depois do "Você sabia?": se ainda há tarefa no quadro, o Quadrinho manda escolher a próxima.
func _fala_proxima_tarefa() -> Array:
	if cartoes.any(func(x): return x["status"] != "feito"):
		return [{"texto": "Concluída! Volte para a mesa e escolha a próxima."}]
	return []


func _erro_texto() -> String:
	return str(Dados.FALAS["erro"]["texto"]).replace(" Tente de novo.", "")


func _carimbo(tipo: String, pos: Vector2) -> void:
	var t := _tex_primeira("res://assets/img/carimbo_" + tipo)
	var node: Control
	if t != null:
		node = _imagem(tela, t, pos, Vector2(400, 140), false)
	else:
		var cor := C_OK if tipo == "aprovado" else C_ERRO
		var p := _painel(tela, pos, Vector2(400, 140), Color(0, 0, 0, 0.35), 14, cor)
		var sb: StyleBoxFlat = p.get_theme_stylebox("panel")
		sb.set_border_width_all(6)
		_rotulo(p, tipo.to_upper(), Vector2(0, 36), 400, 48, cor, true)
		node = p
	node.pivot_offset = node.size / 2.0
	node.rotation = deg_to_rad(-12)
	node.scale = Vector2(2.2, 2.2)
	node.modulate.a = 0.0
	var tw := node.create_tween().set_parallel()
	tw.tween_property(node, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "modulate:a", 1.0, 0.2)
	_sfx("sfx_carimbo")


## Miniatura de quadro. Índice >= 100 = foto estragada (o defeito é idx / 100; ver DEFEITOS).
func _miniatura(pai: Control, pos: Vector2, tam: Vector2, idx: int, borda: Color = Color(0, 0, 0, 0)) -> Panel:
	var m := _painel(pai, pos, tam, Color.BLACK, 6, borda)
	m.clip_contents = true
	var im := TextureRect.new()
	im.texture = _quadro_tex(idx)
	im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	im.size = tam
	im.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aplicar_defeito(im, idx, tam)
	m.add_child(im)
	m.move_child(im, 0)
	return m


## Barra de meta + selo ao fim de tarefas com lote (orçamento, quadros-chave, pedidos).
func _pct(res: Array) -> int:
	var certos := res.filter(func(r): return r == true).size()
	return roundi(100.0 * certos / maxi(1, res.size()))


# ---------------------------------------------------------------- QuadroShop: montar stop motion

## Fotos estragadas misturadas às boas: índice da foto + 100 × tipo do defeito.
const DEFEITOS := {
	1: {"nome": "com a câmera mexida", "erro": "foi tirada com a câmera mexida: a cena inteira treme. No stop motion a câmera fica parada."},
	2: {"nome": "com as cores invertidas", "erro": "está com as cores invertidas (negativo): esse quadro pisca diferente dos outros."},
	3: {"nome": "espelhada", "erro": "está espelhada: os dados pulam para o outro lado e voltam."},
	4: {"nome": "de cabeça para baixo", "erro": "está de cabeça para baixo: a cena vira e desvira."}
}
## Defeitos por nível: os do fácil se veem de longe; no difícil são dois, um deles sutil.
const DEFEITOS_NIVEL := {"facil": [[2], [4]], "medio": [[3], [1]], "dificil": [[1, 3], [1, 2], [1, 4]]}
var _shader_negativo: Shader


## Aplica o defeito da foto (índice >= 100) num TextureRect de tamanho tam; índice < 100 = foto boa.
func _aplicar_defeito(im: TextureRect, idx: int, tam: Vector2) -> void:
	im.pivot_offset = tam / 2.0
	im.rotation = 0.0
	im.scale = Vector2.ONE
	im.position = Vector2.ZERO
	im.flip_h = false
	im.flip_v = false
	im.material = null
	match idx / 100:
		1:
			im.rotation = deg_to_rad(9)
			im.scale = Vector2(1.25, 1.25)
			im.position = Vector2(tam.x * 0.08, -tam.y * 0.06)
		2:
			if _shader_negativo == null:
				_shader_negativo = Shader.new()
				_shader_negativo.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tCOLOR = vec4(vec3(1.0) - c.rgb, c.a);\n}\n"
			var m := ShaderMaterial.new()
			m.shader = _shader_negativo
			im.material = m
		3:
			im.flip_h = true
		4:
			im.flip_v = true


func _tarefa_montar(c: Dictionary) -> void:
	var ordem: Array = c["params"]["indices"].duplicate()
	var n := ordem.size()
	if not c.has("progresso"):
		var defeitos: Array = c["params"].get("defeitos", [1])
		var bases := _embaralhar(range(1, n - 1)).slice(0, defeitos.size())
		var estragadas: Array = []
		for k in range(defeitos.size()):
			estragadas.append(int(ordem[bases[k]]) + 100 * int(defeitos[k]))
		c["progresso"] = {"seq": [], "mistura": _embaralhar(ordem + estragadas)}
	var st: Dictionary = c["progresso"]
	# Linha do tempo com casas fixas (-1 = vazia), como no termo.ooo: dá para pular uma casa e voltar.
	var seq: Array = st["seq"]
	while seq.size() < n:
		seq.append(-1)
	if not st.has("sel"):
		st["sel"] = seq.find(-1)
	if not st.has("hist"):
		st["hist"] = []
	# ui["redesenhar"] fica num dicionário: as funções criadas antes dela a enxergam (variável local seria copiada vazia).
	var ui := {"concluir": null, "lote": null, "meta": null, "selo": null, "confirmar": null, "marcar": -1, "redesenhar": Callable()}
	_nova_tela("montar", "liso")
	_faixa_app("QuadroShop", "Montar stop motion · %d quadros" % n, "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var mistura: Array = st["mistura"]
	var cheias := func() -> int:
		return seq.filter(func(v): return int(v) >= 0).size()
	var atualizar_lote := func(resultado: Array) -> void:
		if ui["lote"] != null:
			ui["lote"].queue_free()
		var est: Array = []
		for k in range(n):
			if not resultado.is_empty():
				est.append(resultado[k])
			elif int(seq[k]) >= 0:
				est.append("preenchido")
			elif k == int(st["sel"]):
				est.append("atual")
			else:
				est.append("pendente")
		ui["lote"] = _barra_lote(tela, Vector2(24, 666), est, 30.0, 8.0)
	var slot_w := (820.0 - 6.0 * (n - 1)) / float(n)
	var slot_h := clampf(slot_w * 0.5625, 40.0, 76.0)
	_rotulo(tela, "Clique numa casa para escolher, numa foto da linha para tirar; arraste para trocar de lugar.", Vector2(24, 60), 820, 16, C_FRACO)
	var linha := Control.new()
	linha.name = "Linha"
	linha.position = Vector2(24, 88)
	linha.size = Vector2(820, slot_h)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(linha)
	var linhas_pilha := int(ceil(mistura.size() / 4.0))
	var pilha := Control.new()
	pilha.name = "Pilha"
	pilha.position = Vector2(24, 88 + slot_h + 16)
	pilha.size = Vector2(818, linhas_pilha * 119 - 8)
	pilha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(pilha)
	var preview := Control.new()
	preview.position = Vector2(TX, 68)
	preview.size = Vector2(TW, 200)
	tela.add_child(preview)
	_painel(preview, Vector2.ZERO, Vector2(TW, 200), Color.BLACK, 10)
	var miniaturas := {}

	# Ações na linha do tempo (todas chamam redesenhar no fim).
	var proxima_vazia := func(de: int) -> int:
		for d in range(n):
			var k := (de + d) % n
			if int(seq[k]) < 0:
				return k
		return -1
	var tirar := func(k: int) -> void:
		seq[k] = -1
		st["sel"] = k
	var colocar := func(idx: int, k: int) -> void:
		if seq.has(idx):
			# Já está na linha: muda de lugar, empurrando as outras.
			var de := seq.find(idx)
			seq.remove_at(de)
			seq.insert(k, idx)
		elif int(seq[k]) < 0:
			seq[k] = idx
		else:
			# Casa ocupada: abre espaço empurrando até a casa vazia mais próxima.
			var vazia := seq.find(-1, k)
			if vazia < 0:
				vazia = seq.rfind(-1, k)
			if vazia >= 0:
				seq.remove_at(vazia)
				seq.insert(k, idx)
			else:
				seq[k] = idx
		st["hist"].append(idx)
		st["sel"] = proxima_vazia.call(k)
	var mover := func(de: int, para: int) -> void:
		var v = seq[de]
		seq.remove_at(de)
		seq.insert(para, v)

	var preview_arraste := func(idx: int) -> Control:
		var pv := TextureRect.new()
		pv.texture = _quadro_tex(idx)
		pv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pv.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pv.size = Vector2(120, 68)
		_aplicar_defeito(pv, idx, pv.size)
		pv.modulate.a = 0.85
		return pv

	var desenhar_linha := func() -> void:
		for x in linha.get_children():
			x.queue_free()
		for k in range(n):
			var kk := k
			var v: int = int(seq[k])
			var borda := C_DESTAQUE if k == int(st["sel"]) else Color(0, 0, 0, 0)
			if k == int(ui["marcar"]):
				borda = C_ERRO
			var s: Panel
			if v >= 0:
				s = _miniatura(linha, Vector2(k * (slot_w + 6), 0), Vector2(slot_w, slot_h), v, borda)
			else:
				s = _painel(linha, Vector2(k * (slot_w + 6), 0), Vector2(slot_w, slot_h), C_CARTAO_CLARO, 8, borda)
				_rotulo(s, str(k + 1), Vector2(0, slot_h / 2.0 - 10.0), slot_w, 16, C_FRACO, true)
			var bt := _botao_invisivel(s, Vector2(slot_w, slot_h), func() -> void:
				_sfx("sfx_clique")
				if int(seq[kk]) >= 0:
					tirar.call(kk)
				else:
					st["sel"] = kk
				ui["redesenhar"].call())
			bt.set_meta("linha_idx", k)
			var arrastar := func(_p: Vector2) -> Variant:
				if int(seq[kk]) < 0:
					return null
				bt.set_drag_preview(preview_arraste.call(int(seq[kk])))
				return {"de": "linha", "k": kk}
			var aceita := func(_p: Vector2, dado: Variant) -> bool:
				return dado is Dictionary and dado.has("de")
			var soltar := func(_p: Vector2, dado: Variant) -> void:
				if dado["de"] == "linha":
					mover.call(int(dado["k"]), kk)
				else:
					colocar.call(int(dado["idx"]), kk)
				_sfx("sfx_clique")
				ui["redesenhar"].call()
			bt.set_drag_forwarding(arrastar, aceita, soltar)
			bt.set_meta("teste_soltar", soltar)   # o teste de erros solta fotos aqui sem mouse

	ui["redesenhar"] = func() -> void:
		ui["marcar"] = -1
		desenhar_linha.call()
		for idx in miniaturas.keys():
			miniaturas[idx].modulate.a = 0.2 if seq.has(idx) else 1.0
		atualizar_lote.call([])

	for k in range(mistura.size()):
		var idx: int = mistura[k]
		var m := _miniatura(pilha, Vector2((k % 4) * 206, (k / 4) * 119), Vector2(198, 111), idx)
		m.pivot_offset = Vector2(99, 55)
		miniaturas[idx] = m
		var bt := _botao_invisivel(m, Vector2(198, 111), func() -> void:
			if seq.has(idx):
				return
			var alvo := int(st["sel"])
			if alvo < 0:
				alvo = proxima_vazia.call(0)
			if alvo < 0:
				_falar(b, "A linha está cheia. Clique numa foto da linha para tirar ou arraste para trocar de lugar.", "confuso")
				return
			colocar.call(idx, alvo)
			_sfx("sfx_clique")
			ui["redesenhar"].call())
		bt.set_meta("quadro_idx", idx)
		bt.mouse_entered.connect(func() -> void: _crescer(m, 1.05))
		bt.mouse_exited.connect(func() -> void: _crescer(m, 1.0))
		var arrastar_p := func(_p: Vector2) -> Variant:
			if seq.has(idx):
				return null
			bt.set_drag_preview(preview_arraste.call(idx))
			return {"de": "pilha", "idx": idx}
		var aceita_p := func(_p: Vector2, dado: Variant) -> bool:
			return dado is Dictionary and dado.get("de", "") == "linha"
		var soltar_p := func(_p: Vector2, dado: Variant) -> void:
			# Foto da linha solta de volta na pilha: sai da linha.
			tirar.call(int(dado["k"]))
			ui["redesenhar"].call()
		bt.set_drag_forwarding(arrastar_p, aceita_p, soltar_p)
		bt.set_meta("teste_soltar", soltar_p)

	var desfazer := func() -> void:
		var hist: Array = st["hist"]
		while not hist.is_empty():
			var ult: int = hist.pop_back()
			var k := seq.find(ult)
			if k >= 0:
				tirar.call(k)
				break
		ui["redesenhar"].call()

	# Testar e Parar só tocam a animação. Quem registra a resposta é o "Confirmar resposta".
	var testar := func() -> void:
		for x in preview.get_children():
			x.queue_free()
		if cheias.call() < n:
			_falar(b, "Ainda faltam quadros na linha do tempo: %d." % (n - cheias.call()), "confuso")
			return
		_player(preview, Vector2.ZERO, Vector2(TW, 200), seq.duplicate(), 8)

	var confirmar := func() -> void:
		if cheias.call() < n:
			_falar(b, "Complete a linha do tempo antes de confirmar: faltam %d quadros." % (n - cheias.call()), "confuso")
			return
		_fim_tutorial(c, b)
		testar.call()
		var primeira: bool = c["status"] != "feito"
		var resultado: Array = []
		var certos := 0
		for k in range(n):
			resultado.append("certo" if seq[k] == ordem[k] else "errado")
			if seq[k] == ordem[k]:
				certos += 1
		atualizar_lote.call(resultado)
		if ui["meta"] != null:
			ui["meta"].queue_free()
		ui["meta"] = _meta_qualidade(tela, META_POS, roundi(100.0 * certos / n), TW)
		if ui["selo"] != null:
			ui["selo"].queue_free()
			ui["selo"] = null
		var certo: bool = seq == ordem
		var estragadas: Array = mistura.filter(func(v): return int(v) >= 100)
		if certo:
			if primeira:
				_registrar(c, true)
			_sfx("sfx_acerto")
			var fora := " e ".join(estragadas.map(func(v): return "a foto " + str(DEFEITOS[int(v) / 100]["nome"])))
			if c["acertou"] == true:
				_falar(b, str(Dados.FALAS["acerto"]["texto"]) + " Sequência perfeita, e você deixou de fora " + fora + ".", "feliz", Dados.FALAS["acerto"]["audio"])
				ui["selo"] = _selo("100%", Vector2(1090, 76))
			else:
				_falar(b, "Agora sim, sequência certa. Mas a primeira resposta já foi registrada como erro.", "feliz")
				ui["selo"] = _selo("CORRIGIDO!", Vector2(1090, 76))
		else:
			if primeira:
				_registrar(c, false)
			var errado := 0
			while errado < n and seq[errado] == ordem[errado]:
				errado += 1
			_sfx("sfx_erro")
			ui["marcar"] = errado
			desenhar_linha.call()
			if int(seq[errado]) >= 100:
				_falar(b, _erro_texto() + " A foto da posição %d %s O erro foi registrado; corrija e confirme de novo para ver o certo." % [errado + 1, DEFEITOS[int(seq[errado]) / 100]["erro"]], "confuso", Dados.FALAS["erro"]["audio"])
			else:
				_falar(b, _erro_texto() + " A animação dá um pulo: o quadro da posição %d está fora de ordem. O erro foi registrado; corrija e confirme de novo para ver o certo." % (errado + 1), "confuso", Dados.FALAS["erro"]["audio"])
		# Botões depois da resposta: certo = só Concluir; errado = Confirmar de novo + Concluir.
		var bc: Button = ui["confirmar"]
		if ui["concluir"] != null:
			ui["concluir"].queue_free()
		if certo:
			bc.visible = false
			ui["concluir"] = _concluir_botao(c, Vector2(TX, 378), TW, 44.0)
		else:
			bc.text = "Confirmar de novo"
			bc.add_theme_font_size_override("font_size", 16)   # cabe em 190 px sem encostar no Concluir
			bc.size = Vector2(190, 44)
			ui["concluir"] = _concluir_botao(c, Vector2(TX + 202, 378), 190, 44.0)

	ui["redesenhar"].call()
	_botao(tela, "Desfazer", Vector2(TX, 276), Vector2(190, 44), desfazer)
	_botao(tela, "Limpar", Vector2(TX + 202, 276), Vector2(190, 44), func() -> void:
		for k in range(n):
			seq[k] = -1
		st["sel"] = 0
		st["hist"] = []
		ui["redesenhar"].call())
	_botao(tela, "Testar animação", Vector2(TX, 328), Vector2(250, 46), testar, "principal")
	_botao(tela, "Parar", Vector2(TX + 262, 328), Vector2(130, 46), func() -> void:
		for x in preview.get_children():
			_parar_player(x))
	ui["confirmar"] = _botao(tela, "Confirmar resposta", Vector2(TX, 378), Vector2(TW, 44), confirmar, "verde")
	_iniciar_tutorial(c, b, "As fotos estão embaralhadas. Monte a sequência na linha de cima e deixe de fora as fotos estragadas. Clique numa foto da linha para tirar; arraste para mudar de lugar." if cheias.call() == 0 else "Continuando de onde você parou.")


# ---------------------------------------------------------------- QuadroShop: corrigir entrega de stop motion

func _tarefa_revisar_sm(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	var certa: Array = p.get("trecho", _sequencia_certa())
	if not c.has("progresso"):
		c["progresso"] = {"seq": p["seq"].duplicate(), "modificado": false, "sel": -1}
	var st: Dictionary = c["progresso"]
	var ui := {"player": null, "linha": null, "bib": null, "botoes": [], "redesenhar": null}
	_nova_tela("revisar_sm", "liso")
	_faixa_app("QuadroShop", "Corrigir entrega %s" % p["entrega"], "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	_rotulo(tela, "Regra do estúdio: quadros na ordem certa, sem faltar nem repetir. Se a entrega estiver errada, corrija antes de aprovar.", Vector2(24, 64), 820, 16, C_DESTAQUE)
	var bib_painel := _painel(tela, Vector2(516, 112), Vector2(332, 270), C_CARTAO, 12)
	bib_painel.name = "Biblioteca"
	_rotulo(bib_painel, "Biblioteca: quadros fora da linha. Clique para inserir depois do selecionado.", Vector2(12, 8), 308, 14, C_FRACO)
	_rotulo(tela, "Linha do tempo: passe o mouse para ver com a lupa; clique num quadro para selecionar", Vector2(24, 392), 820, 16, C_FRACO)

	var tocar := func() -> void:
		if ui["player"] != null:
			ui["player"].queue_free()
		ui["player"] = _player(tela, Vector2(24, 112), Vector2(480, 270), st["seq"].duplicate(), 8)
		ui["player"].name = "Player"

	# Lupa: o quadro sob o mouse ampliado, com o anterior por cima em transparência
	# (como o papel vegetal do animador). Onde os dois ficam longe, o movimento pula.
	var esconder_lupa := func() -> void:
		if ui.get("lupa") != null and is_instance_valid(ui["lupa"]):
			ui["lupa"].queue_free()
		ui["lupa"] = null
	var mostrar_lupa := func(k: int) -> void:
		esconder_lupa.call()
		var sq: Array = st["seq"]
		if k < 0 or k >= sq.size():
			return
		var mm := maxi(sq.size(), 1)
		var ww := minf(96.0, (820.0 - 6.0 * (mm - 1)) / mm)
		var lx := clampf(24.0 + k * (ww + 6.0) + ww / 2.0 - 168.0, 24.0, 848.0 - 336.0)
		var lupa := _painel(tela, Vector2(lx, 186), Vector2(336, 226), C_CARTAO, 10, C_DESTAQUE)
		lupa.name = "Lupa"
		lupa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lupa.z_index = 30
		var tam := Vector2(320, 180)
		var janela := Control.new()
		janela.position = Vector2(8, 8)
		janela.size = tam
		janela.clip_contents = true
		janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lupa.add_child(janela)
		var camadas_lupa: Array = [[int(sq[k]), 1.0]]
		if k > 0:
			camadas_lupa.append([int(sq[k - 1]), 0.45])
		for cl in camadas_lupa:
			var im := TextureRect.new()
			im.texture = _quadro_tex(cl[0])
			im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			im.size = tam
			im.mouse_filter = Control.MOUSE_FILTER_IGNORE
			im.modulate.a = cl[1]
			janela.add_child(im)
			_aplicar_defeito(im, cl[0], tam)
		_rotulo(lupa, ("Quadro %d  +  quadro %d em transparência" % [k + 1, k]) if k > 0 else "Quadro 1 (o primeiro)", Vector2(10, 194), 316, 16, C_TEXTO)
		ui["lupa"] = lupa

	ui["redesenhar"] = func() -> void:
		esconder_lupa.call()
		if ui["linha"] != null:
			ui["linha"].queue_free()
		if ui["bib"] != null:
			ui["bib"].queue_free()
		var seq: Array = st["seq"]
		var linha := Control.new()
		linha.name = "Linha"
		linha.position = Vector2(24, 418)
		linha.size = Vector2(820, 60)
		linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tela.add_child(linha)
		ui["linha"] = linha
		var m := maxi(seq.size(), 1)
		var w := minf(96.0, (820.0 - 6.0 * (m - 1)) / m)
		for k in range(seq.size()):
			var sel: bool = k == int(st["sel"])
			var mini := _miniatura(linha, Vector2(k * (w + 6), 0), Vector2(w, 60), seq[k], C_DESTAQUE if sel else Color(0, 0, 0, 0))
			_rotulo(mini, str(k + 1), Vector2(4, 38), 30, 14, C_TEXTO)
			var kk := k
			var bt := _botao_invisivel(mini, Vector2(w, 60), func() -> void:
				st["sel"] = kk
				ui["redesenhar"].call())
			bt.set_meta("slot_idx", k)
			bt.mouse_entered.connect(func() -> void: mostrar_lupa.call(kk))
			bt.mouse_exited.connect(func() -> void: esconder_lupa.call())
		var bib := Control.new()
		bib.position = Vector2(530, 166)
		bib.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tela.add_child(bib)
		ui["bib"] = bib
		var fora: Array = []
		for k in certa:
			if not seq.has(k):
				fora.append(k)
		if fora.is_empty():
			_rotulo(bib, "(vazia: todos os quadros estão na linha)", Vector2(0, 30), 300, 15, C_FRACO)
		for k in range(fora.size()):
			var idx: int = fora[k]
			var mini := _miniatura(bib, Vector2((k % 2) * 156, (k / 2) * 96), Vector2(148, 88), idx)
			var bt := _botao_invisivel(mini, Vector2(148, 88), func() -> void:
				var pos_ins: int = int(st["sel"]) + 1
				seq.insert(pos_ins, idx)
				st["sel"] = pos_ins
				st["modificado"] = true
				ui["redesenhar"].call())
			bt.set_meta("bib_idx", idx)

	var mover := func(delta: int) -> void:
		var seq: Array = st["seq"]
		var i: int = st["sel"]
		var j := i + delta
		if i < 0 or j < 0 or j >= seq.size():
			_falar(b, "Selecione um quadro na linha do tempo primeiro." if i < 0 else "Não dá para mover mais para esse lado.", "confuso")
			return
		var tmp = seq[i]
		seq[i] = seq[j]
		seq[j] = tmp
		st["sel"] = j
		st["modificado"] = true
		ui["redesenhar"].call()

	var excluir := func() -> void:
		var seq: Array = st["seq"]
		var i: int = st["sel"]
		if i < 0:
			_falar(b, "Selecione o quadro que quer excluir.", "confuso")
			return
		seq.remove_at(i)
		st["sel"] = mini(i, seq.size() - 1)
		st["modificado"] = true
		ui["redesenhar"].call()

	var aprovar := func() -> void:
		for x in ui["botoes"]:
			x.disabled = true
		_fim_tutorial(c, b)
		var seq: Array = st["seq"]
		var ok: bool = seq == certa
		_registrar(c, ok)
		tocar.call()
		_carimbo("aprovado" if ok else "com erro", Vector2(64, 180))
		if ok:
			_sfx("sfx_acerto")
			var corrigiu: bool = st["modificado"] and p["certa"] == "devolvido"
			var extra := " Isso! Todos os quadros estão na ordem certa, o movimento é contínuo."
			var voz_extra := "fala_certo_ordem_certa"
			if corrigiu and p["erro"] == "distantes":
				extra = " Isso, dois quadros estão trocados, por isso o movimento dá pulo. Você consertou a entrega."
				voz_extra = "fala_certo_quadros_trocados"
			elif corrigiu:
				extra = " Você consertou a entrega: " + str(p["motivo"])
				voz_extra = ""
			_falar(b, str(Dados.FALAS["acerto"]["texto"]) + extra, "feliz", str(Dados.FALAS["acerto"]["audio"]) + ("+" + voz_extra if voz_extra != "" else ""))
			_selo("CORRIGIDO!" if corrigiu else "100%", Vector2(600, 300))
		else:
			_sfx("sfx_erro")
			if not st["modificado"] and p["certa"] == "devolvido" and ["distantes", "vizinhos"].has(str(p.get("erro", ""))):
				_falar(b, "Não, dois quadros estão trocados. A entrega foi aprovada com erro. " + str(p["motivo"]), "confuso", "fala_nao_quadros_trocados")
			elif not st["modificado"]:
				_falar(b, _erro_texto() + " A entrega foi aprovada com erro. " + str(p["motivo"]), "confuso", Dados.FALAS["erro"]["audio"])
			else:
				# Mexeu e ainda ficou errado: explica o problema da linha como ela está agora.
				var problema := ""
				var dif := absi(seq.size() - certa.size())
				if seq.size() < certa.size():
					problema = ("falta 1 quadro" if dif == 1 else "faltam %d quadros" % dif) + ", e o objeto salta no meio do movimento."
				elif seq.size() > certa.size():
					problema = ("sobra 1 quadro repetido" if dif == 1 else "sobram %d quadros repetidos" % dif) + ", e o movimento trava."
				else:
					var k_err := 0
					while k_err < seq.size() and seq[k_err] == certa[k_err]:
						k_err += 1
					problema = "o quadro da posição %d está fora de ordem, e o movimento pula." % (k_err + 1)
				_falar(b, _erro_texto() + " A entrega foi aprovada com erro: " + problema + (" Ela estava certa e foi alterada." if p["certa"] == "aprovado" else ""), "confuso", Dados.FALAS["erro"]["audio"])
		var certos := 0
		for k in range(mini(seq.size(), certa.size())):
			if seq[k] == certa[k]:
				certos += 1
		_meta_qualidade(tela, META_POS, roundi(100.0 * certos / maxi(seq.size(), certa.size())), TW)
		_concluir_botao(c, Vector2(TX, 248), TW, 64.0)

	tocar.call()
	ui["redesenhar"].call()
	ui["botoes"].append(_botao(tela, "◀ Mover", Vector2(TX, 68), Vector2(190, 52), func() -> void: mover.call(-1)))
	ui["botoes"].append(_botao(tela, "Mover ▶", Vector2(TX + 202, 68), Vector2(190, 52), func() -> void: mover.call(1)))
	ui["botoes"].append(_botao(tela, "Excluir quadro", Vector2(TX, 128), Vector2(TW, 52), excluir))
	ui["botoes"].append(_botao(tela, "Testar", Vector2(TX, 188), Vector2(250, 52), tocar, "principal"))
	ui["botoes"].append(_botao(tela, "Parar", Vector2(TX + 262, 188), Vector2(130, 52), func() -> void:
		if ui["player"] != null:
			_parar_player(ui["player"])))
	ui["botoes"].append(_botao(tela, "APROVAR", Vector2(TX, 250), Vector2(TW, 64), aprovar, "verde"))
	_iniciar_tutorial(c, b, "Assista: o movimento pula, volta ou trava? Conserte na linha do tempo e aprove.")


# ---------------------------------------------------------------- VelociPlayer: corrigir entrega de FPS

func _tarefa_revisar_fps(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	var regra: int = p["regra"]
	if not c.has("progresso"):
		c["progresso"] = {"fps": p["fps"], "modificado": false}
	var st: Dictionary = c["progresso"]
	var ui := {"botoes": []}
	_nova_tela("revisar_fps", "liso")
	_faixa_app("VelociPlayer", "Corrigir entrega %s" % p["entrega"], "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var texto_regra := "Regra do cliente: a animação deve estar em %d fps." % regra
	if c["nivel"] == "dificil":
		texto_regra = "Regra do cliente: a animação deve estar %s." % Dados.PEDIDOS_TECNICOS[str(regra)]
	var lr := _rotulo(tela, texto_regra + " Se estiver errada, reexporte na taxa certa e aprove.", Vector2(24, 64), 820, 19, C_DESTAQUE)
	lr.name = "Pedido"
	var rotulo := func() -> String:
		return "Entrega %s  |  %s" % [p["entrega"], ("reexportada em %d fps" % st["fps"]) if st["modificado"] else "taxa não informada"]
	var demo := _demo_fps(tela, Vector2(24, 130), Vector2(820, 320), int(st["fps"]), rotulo.call())
	demo.name = "Demo"
	for k in range(3):
		var f: int = [6, 12, 24][k]
		var bt := _botao(tela, "Reexportar em %d fps" % f, Vector2(TX, 68 + k * 58), Vector2(TW, 50), func() -> void: pass, "normal", 18)
		ui["botoes"].append(bt)
		if st["modificado"] and int(st["fps"]) == f:
			_estilizar_botao(bt, "normal", true)
		bt.pressed.connect(func() -> void:
			st["fps"] = f
			st["modificado"] = true
			demo.rotulo = rotulo.call()
			demo.trocar(f)
			for x in ui["botoes"]:
				if x.text.begins_with("Reexportar"):
					_estilizar_botao(x, "normal", x == bt))
	var aprovar := func() -> void:
		for x in ui["botoes"]:
			x.disabled = true
		_fim_tutorial(c, b)
		var ok: bool = int(st["fps"]) == regra
		_registrar(c, ok)
		_carimbo("aprovado" if ok else "com erro", Vector2(234, 220))
		if ok:
			_sfx("sfx_acerto")
			var corrigiu: bool = st["modificado"] and int(p["fps"]) != regra
			if regra == 24:
				_falar(b, str(Dados.FALAS["acerto"]["texto"]) + " Isso está em 24 fps, como o cliente pediu, o movimento é suave." + (" Você reexportou na taxa certa." if corrigiu else ""), "feliz", str(Dados.FALAS["acerto"]["audio"]) + "+fala_certo_24fps_suave")
			else:
				_falar(b, str(Dados.FALAS["acerto"]["texto"]) + (" Você reexportou em %d fps, como pede a regra." % regra if corrigiu else " A entrega já estava na taxa certa."), "feliz", Dados.FALAS["acerto"]["audio"])
			_selo("CORRIGIDO!" if corrigiu else "100%", Vector2(40, 470))
		else:
			_sfx("sfx_erro")
			if [6, 24].has(int(st["fps"])):
				_falar(b, "Hmm, não. Está em %d fps, mas a regra pede %d fps." % [st["fps"], regra], "confuso", "fala_nao_%dfps" % int(st["fps"]))
			else:
				_falar(b, _erro_texto() + " A entrega saiu em %d fps, mas a regra pede %d fps." % [st["fps"], regra], "confuso", Dados.FALAS["erro"]["audio"])
		_concluir_botao(c, Vector2(TX, 248), TW, 64.0)
	ui["botoes"].append(_botao(tela, "APROVAR", Vector2(TX, 248), Vector2(TW, 64), aprovar, "verde"))
	_iniciar_tutorial(c, b, "Compare a bola com a regra: em 24 fps ela desliza, em 12 anda em passinhos, em 6 dá pulos.")


# ---------------------------------------------------------------- VelociPlayer: ajustar FPS

func _tarefa_ajustar_fps(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	if not c.has("progresso"):
		c["progresso"] = {"escolhida": 0}
	var st: Dictionary = c["progresso"]
	var ui := {"botoes": [], "confirmar": null}
	_nova_tela("ajustar", "liso")
	_faixa_app("VelociPlayer", "Ajustar FPS", "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var pedido := ""
	var com_ref: bool = p.get("referencia", false) and not p["tecnico"]
	if p["tecnico"]:
		pedido = "Pedido do cliente: \"Quero esta animação %s.\"" % Dados.PEDIDOS_TECNICOS[str(p["pedido"])]
	elif com_ref:
		pedido = "Pedido do cliente: \"Quero a bola andando igual à da nossa referência.\""
	else:
		pedido = "Pedido do cliente: \"Quero esta animação em %d fps.\"" % p["pedido"]
	var lp := _rotulo(tela, pedido, Vector2(24, 64), 820, 21, C_DESTAQUE)
	lp.name = "Pedido"
	_rotulo(tela, "A bola atravessa a tela em 1 segundo. " + ("Compare as duas bolas, escolha a taxa e confirme." if com_ref else "Escolha a taxa e confirme a entrega."), Vector2(24, 104), 820, 17)
	var inicial: int = int(st["escolhida"]) if int(st["escolhida"]) > 0 else 6
	var demo: DemoFps
	var ref: DemoFps = null
	if com_ref:
		# Duas bolas para comparar: a do cliente (taxa escondida) e a sua.
		ref = _demo_fps(tela, Vector2(24, 136), Vector2(820, 146), int(p["pedido"]), "Referência do cliente (taxa não informada)")
		ref.name = "Referencia"
		demo = _demo_fps(tela, Vector2(24, 290), Vector2(820, 146), inicial)
	else:
		demo = _demo_fps(tela, Vector2(24, 136), Vector2(820, 300), inicial)
	demo.name = "Demo"
	var info := _rotulo(tela, "Escolha 6, 12 ou 24 fps.", Vector2(24, 448), 820, 19, C_DESTAQUE)
	_com_fonte(info, "mono")
	for k in range(3):
		var f: int = [6, 12, 24][k]
		var bt := _botao(tela, "%d fps" % f, Vector2(TX + k * 134, 68), Vector2(124, 56), func() -> void: pass)
		ui["botoes"].append(bt)
		if int(st["escolhida"]) == f:
			_estilizar_botao(bt, "normal", true)
		bt.pressed.connect(func() -> void:
			st["escolhida"] = f
			demo.trocar(f)
			if ref != null:
				ref.trocar(ref.fps)   # recomeça junto, para comparar lado a lado
			for x in ui["botoes"]:
				_estilizar_botao(x, "normal", x == bt)
			info.text = "%d fps: cada quadro fica %s s na tela; em 1 segundo são %d quadros." % [f, ("%.2f" % (1.0 / f)).replace(".", ","), f]
			ui["confirmar"].disabled = false)
	var confirmar := _botao(tela, "Confirmar resposta", Vector2(TX, 136), Vector2(TW, 60), func() -> void:
		for x in ui["botoes"]:
			x.disabled = true
		ui["confirmar"].disabled = true
		_fim_tutorial(c, b)
		var esc: int = st["escolhida"]
		var ok: bool = esc == int(p["pedido"])
		_registrar(c, ok)
		if ok:
			_sfx("sfx_acerto")
			if int(p["pedido"]) == 24:
				_falar(b, str(Dados.FALAS["acerto"]["texto"]) + " Isso está em 24 fps, como o cliente pediu, o movimento é suave.", "feliz", str(Dados.FALAS["acerto"]["audio"]) + "+fala_certo_24fps_suave")
			else:
				_falar(b, str(Dados.FALAS["acerto"]["texto"]) + " O cliente pediu %d fps." % p["pedido"], "feliz", Dados.FALAS["acerto"]["audio"])
			_selo("100%", Vector2(1090, 210))
		else:
			_sfx("sfx_erro")
			if [6, 24].has(esc):
				_falar(b, "Hmm, não. Está em %d fps, mas o pedido era %d fps." % [esc, p["pedido"]], "confuso", "fala_nao_%dfps" % esc)
			else:
				_falar(b, _erro_texto() + " Você entregou %d fps, mas o pedido era %d fps." % [esc, p["pedido"]], "confuso", Dados.FALAS["erro"]["audio"])
		_concluir_botao(c, Vector2(TX, 136), TW, 60.0), "verde")
	confirmar.disabled = int(st["escolhida"]) == 0
	ui["confirmar"] = confirmar
	_iniciar_tutorial(c, b, "Teste os 3 valores. Qual deixa a bola mais suave? Depois, escolha a taxa que o cliente pediu.")


# ---------------------------------------------------------------- Calculadora de Quadros 98: orçamento

func _tarefa_orcamento(c: Dictionary) -> void:
	var itens: Array = c["params"]["itens"]
	if not c.has("progresso"):
		c["progresso"] = {"i": 0, "escolha": str(itens[0]["equipe"]), "res": [], "corrigiu": 0, "respondido": false}
	var st: Dictionary = c["progresso"]
	_nova_tela("orcamento", "liso")
	_faixa_app("Calculadora de Quadros 98", "Orçamento de quadros", "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var form := _painel(tela, Vector2(24, 272), Vector2(820, 120), C_CARTAO, 12)
	form.name = "Formula"
	_com_fonte(_rotulo(form, "imagens = segundos × quadros por segundo", Vector2(20, 12), 780, 22, C_FPS), "mono")
	_com_fonte(_rotulo(form, "duração = quadros ÷ quadros por segundo", Vector2(20, 46), 780, 20, C_TEXTO), "mono")
	_com_fonte(_rotulo(form, "tempo real (jogos): no mínimo 15 quadros por segundo", Vector2(20, 80), 780, 18, C_FRACO), "mono")
	var i: int = st["i"]
	var estados: Array = []
	for k in range(itens.size()):
		if k < st["res"].size():
			estados.append("certo" if st["res"][k] else "errado")
		else:
			estados.append("atual" if k == i else "pendente")
	var lote_orc := _barra_lote(tela, Vector2(24, 406), estados)
	var it: Dictionary = itens[mini(i, itens.size() - 1)]
	var carta := _painel(tela, Vector2(24, 66), Vector2(820, 196), C_PAPEL, 12, Color("c9b892"))
	carta.name = "Carta"
	_rotulo(carta, "Pedido %d de %d" % [i + 1, itens.size()], Vector2(20, 12), 400, 16, Color("6b5b45"))
	_rotulo(carta, it["pergunta"], Vector2(20, 40), 780, 21, C_TINTA)
	_rotulo(carta, "Valor deixado pela equipe: " + str(it["equipe"]), Vector2(20, 160), 780, 20, Color("8a4b14"))
	var op := Control.new()
	op.name = "Opcoes"
	op.position = Vector2(TX, 68)
	op.size = Vector2(TW, 126)
	tela.add_child(op)
	var lista: Array = it["opcoes"]
	var botoes: Array = []
	for k in range(lista.size()):
		var v: String = lista[k]
		var bt := _botao(op, v, Vector2((k % 2) * 202, (k / 2) * 68), Vector2(190, 58), func() -> void: pass, "normal", 20)
		_com_fonte(bt, "mono")
		bt.set_meta("opcao", v)
		botoes.append(bt)
		if v == st["escolha"]:
			_estilizar_botao(bt, "normal", true)
		bt.pressed.connect(func() -> void:
			st["escolha"] = v
			for x in botoes:
				_estilizar_botao(x, "normal", x == bt))

	var depois := func() -> void:
		for x in botoes:
			x.disabled = true
			if x.get_meta("opcao") == it["certa"]:
				_estilizar_botao(x, "certo")
			elif x.get_meta("opcao") == st["escolha"]:
				_estilizar_botao(x, "errado")
		var ok_o: bool = st["res"][mini(i, st["res"].size() - 1)]
		var est_orc: Array = estados.duplicate()
		est_orc[mini(i, est_orc.size() - 1)] = "certo" if ok_o else "errado"
		lote_orc.queue_free()
		_barra_lote(tela, Vector2(24, 406), est_orc)
		_veredito(tela, Vector2(24, 452), 820, ok_o, "" if ok_o else str(it["certa"]), str(it.get("conta", "")))
		if i + 1 < itens.size():
			_botao(tela, "Próximo pedido >", Vector2(TX, 206), Vector2(TW, 60), func() -> void:
				st["i"] = i + 1
				st["escolha"] = str(itens[i + 1]["equipe"])
				st["respondido"] = false
				_tarefa_orcamento(c), "principal")
		else:
			var pct := _pct(st["res"])
			var ok := pct >= 70
			_registrar(c, ok)
			_fim_tutorial(c, b)
			_meta_qualidade(tela, META_POS, pct, TW)
			if ok:
				_sfx("sfx_acerto")
				_selo("CORRIGIDO!" if int(st["corrigiu"]) > 0 else "100%", Vector2(660, 612))
			_concluir_botao(c, Vector2(TX, 206), TW)

	var confirmar := func() -> void:
		var certo: bool = st["escolha"] == it["certa"]
		st["res"].append(certo)
		st["respondido"] = true
		if certo and str(it["equipe"]) != str(it["certa"]):
			st["corrigiu"] = int(st["corrigiu"]) + 1
		_limpar_destaque()
		if certo:
			_sfx("sfx_acerto")
			_falar(b, ("Corrigido! " if str(it["equipe"]) != str(it["certa"]) else "Certo! ") + str(it["explica"]), "feliz")
		else:
			_sfx("sfx_erro")
			_falar(b, "Não era " + str(st["escolha"]) + ". " + str(it["explica"]), "confuso")
		depois.call()

	if st["respondido"]:
		depois.call()
		_falar(b, str(it["explica"]))
	else:
		_botao(tela, "Confirmar resposta", Vector2(TX, 206), Vector2(TW, 60), func() -> void:
			if st["respondido"]:
				return
			confirmar.call(), "verde")
		_iniciar_tutorial(c, b, "Confira o valor que a equipe deixou; se estiver errado, escolha o certo e confirme.")


# ---------------------------------------------------------------- CelFolha: animação em camadas (celuloide)

func _tarefa_celuloide(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	if not c.has("progresso"):
		c["progresso"] = {"camadas": p["camadas"].duplicate(true), "modificado": false}
	var st: Dictionary = c["progresso"]
	var ui := {"botoes": []}
	_nova_tela("celuloide", "liso")
	_faixa_app("CelFolha", "Corrigir entrega %s" % p["entrega"], "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var cena := CenaCel.new()
	cena.name = "Cena"
	cena.position = Vector2(24, 66)
	cena.size = Vector2(520, 300)
	cena.camadas = st["camadas"]
	tela.add_child(cena)
	var cont := _painel(tela, Vector2(556, 66), Vector2(288, 300), C_CARTAO, 12)
	cont.name = "Contagem"
	var facil: bool = c.get("nivel", "") == "facil"
	var lbl := _rotulo(cont, "", Vector2(16, 10), 256, 16)
	_rotulo(cont, "Quadro a quadro:", Vector2(16, 102), 256, 16, C_FRACO)
	# Tira com os 4 quadros parados: dá para comparar um com o outro sem tocar.
	var minis: Array = []
	for q in range(4):
		var m := CenaCel.new()
		m.fixo = q
		m.position = Vector2(16 + (q % 2) * 134, 128 + floori(q / 2.0) * 78)
		m.size = Vector2(124, 72)
		m.camadas = st["camadas"]
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cont.add_child(m)
		minis.append(m)
	var atualizar := func() -> void:
		var cen := 0
		var per := 0
		for k in range(5):
			if st["camadas"][k]["c"]:
				cen += 1
			if st["camadas"][k]["p"]:
				per += 1
		lbl.text = "Cenário desenhado: %d vez(es)\nPersonagem desenhado: %d vez(es)" % [cen, per]
		if facil:
			lbl.text += "\n(o certo: cenário 1, personagem 4)"
		cena.camadas = st["camadas"]
		cena.queue_redraw()
		for m in minis:
			m.camadas = st["camadas"]
			m.queue_redraw()
	var tab := Control.new()
	tab.name = "Camadas"
	tab.position = Vector2(24, 378)
	tab.size = Vector2(820, 290)
	tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(tab)
	_rotulo(tab, "Camada (de baixo para cima)", Vector2(14, 0), 280, 15, C_FRACO)
	_rotulo(tab, "Cenário", Vector2(300, 0), 220, 15, C_FRACO, true)
	_rotulo(tab, "Personagem", Vector2(560, 0), 220, 15, C_FRACO, true)
	for r in range(5):
		var y := 26.0 + r * 52.0
		_painel(tab, Vector2(0, y), Vector2(820, 46), C_CARTAO, 8)
		_rotulo(tab, "Base (papel)" if r == 0 else "Folha %d (celuloide)" % r, Vector2(14, y + 11), 270, 18)
		for campo in ["c", "p"]:
			var rr := r
			var cc: String = campo
			var bt := _botao(tab, "", Vector2(300.0 if campo == "c" else 560.0, y + 4), Vector2(220, 38), func() -> void: pass, "normal", 16)
			bt.set_meta("cel", "%d:%s" % [r, campo])
			var pintar := func() -> void:
				var on: bool = st["camadas"][rr][cc]
				bt.text = "Desenhado" if on else "Vazio"
				_estilizar_botao(bt, "normal" if on else "discreto", on)
			pintar.call()
			ui["botoes"].append(bt)
			ui["cel_" + str(r) + cc] = bt
			bt.pressed.connect(func() -> void:
				st["camadas"][rr][cc] = not st["camadas"][rr][cc]
				st["modificado"] = true
				cena.tocar(false)
				pintar.call()
				atualizar.call())
	atualizar.call()
	ui["botoes"].append(_botao(tela, "Testar", Vector2(TX, 68), Vector2(250, 56), func() -> void: cena.tocar(true), "principal"))
	ui["botoes"].append(_botao(tela, "Parar", Vector2(TX + 262, 68), Vector2(130, 56), func() -> void: cena.tocar(false)))
	ui["botoes"].append(_botao(tela, "APROVAR", Vector2(TX, 132), Vector2(TW, 64), func() -> void:
		for x in ui["botoes"]:
			x.disabled = true
		_fim_tutorial(c, b)
		var certas := _camadas_certas()
		var iguais := 0
		for k in range(5):
			for campo in ["c", "p"]:
				var x: Button = ui["cel_" + str(k) + campo]
				var on: bool = st["camadas"][k][campo]
				if on == certas[k][campo]:
					iguais += 1
					_estilizar_botao(x, "certo")
					x.text = ("Desenhado" if on else "Vazio") + " ✓"
				else:
					_estilizar_botao(x, "errado")
					x.text = ("Desenhado" if on else "Vazio") + " ✗"
		var ok := iguais == 10
		_registrar(c, ok)
		cena.tocar(true)
		_carimbo("aprovado" if ok else "com erro", Vector2(84, 146))
		if ok:
			_sfx("sfx_acerto")
			var corrigiu: bool = st["modificado"] and p["certa"] == "devolvido"
			_falar(b, str(Dados.FALAS["acerto"]["texto"]) + (" Você consertou as camadas: cenário uma vez só, na Base, e o personagem em cada folha." if corrigiu else " A entrega já estava certa."), "feliz", Dados.FALAS["acerto"]["audio"])
			_selo("CORRIGIDO!" if corrigiu else "100%", Vector2(600, 290))
		else:
			_sfx("sfx_erro")
			_falar(b, _erro_texto() + " As casas em vermelho estavam erradas. O certo é o cenário desenhado uma vez, na Base, e o personagem em cada folha de celuloide: só o que muda é redesenhado.", "confuso", Dados.FALAS["erro"]["audio"])
		_meta_qualidade(tela, META_POS, roundi(10.0 * iguais), TW)
		_concluir_botao(c, Vector2(TX, 132), TW, 64.0), "verde"))
	_iniciar_tutorial(c, b, "Confira as camadas da entrega: cenário só na Base, personagem em cada folha. Corrija e aprove.")


# ---------------------------------------------------------------- Interpola: quadros-chave

func _carregar_equipe_keyframe(c: Dictionary) -> void:
	var st: Dictionary = c["progresso"]
	var eq: Dictionary = c["params"]["pedidos"][st["i"]]["equipe"]
	st["k1"] = eq["k1"]
	st["k9"] = eq["k9"]
	st["curva"] = eq["curva"]
	st["gerado"] = false
	st["respondido"] = false


func _tarefa_keyframe(c: Dictionary) -> void:
	var pedidos: Array = c["params"]["pedidos"]
	if not c.has("progresso"):
		c["progresso"] = {"i": 0, "res": [], "corrigiu": 0}
		_carregar_equipe_keyframe(c)
	var st: Dictionary = c["progresso"]
	var i: int = st["i"]
	var ped: Dictionary = pedidos[i]
	var ui := {"botoes": []}
	_nova_tela("keyframe", "liso")
	_faixa_app("Interpola", "Quadros-chave · pedido %d de %d" % [i + 1, pedidos.size()], "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var lp := _rotulo(tela, "Pedido: " + str(ped["texto"]), Vector2(24, 62), 820, 17, C_DESTAQUE)
	lp.name = "Pedido"
	var nq: int = int(ped.get("quadros", 9))
	var cena := CenaInterp.new()
	cena.name = "Cena"
	cena.position = Vector2(24, 132)
	cena.size = Vector2(820, 232)
	cena.n = nq
	tela.add_child(cena)
	var linha := Control.new()
	linha.position = Vector2(24, 372)
	linha.size = Vector2(820, 40)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(linha)
	var aplicar := func() -> void:
		cena.parar()   # mudou chave ou caminho: a animação para e volta ao quadro 1
		cena.k1 = ped["poses1"][int(st["k1"])]
		cena.k9 = ped["poses9"][int(st["k9"])]
		cena.curva = st["curva"]
		cena.gerado = st["gerado"]
		cena.queue_redraw()
		if ui.has("testar"):
			ui["testar"].disabled = not st["gerado"]
		for x in linha.get_children():
			x.queue_free()
		var sw := (820.0 - 6.0 * (nq - 1)) / float(nq)
		for k in range(nq):
			var chave := k == 0 or k == nq - 1
			var cor := C_DESTAQUE if chave else (C_OK if st["gerado"] else C_CARTAO_CLARO)
			var s := _painel(linha, Vector2(k * (sw + 6), 0), Vector2(sw, 40), cor, 6)
			var txt := str(k + 1)
			if chave:
				txt = ("CHAVE %d" % (k + 1)) if sw >= 80 else ("C%d" % (k + 1))
			_com_fonte(_rotulo(s, txt, Vector2(0, 9), sw, 15, C_TINTA if chave or st["gerado"] else C_FRACO, true), "mono")
	var chaves := Control.new()
	chaves.name = "Chaves"
	chaves.position = Vector2(24, 422)
	chaves.size = Vector2(820, 116)
	chaves.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(chaves)
	var grupos := {"k1": [], "k9": [], "curva": []}
	var pintar := func() -> void:
		for g in ["k1", "k9"]:
			for x in grupos[g]:
				_estilizar_botao(x, "normal", int(x.get_meta("pose")) == int(st[g]))
		for x in grupos["curva"]:
			_estilizar_botao(x, "normal", x.get_meta("curva") == st["curva"])
	for g in ["k1", "k9"]:
		var y := 0.0 if g == "k1" else 60.0
		_rotulo(chaves, "Chave 1 (início):" if g == "k1" else "Chave %d (fim):" % nq, Vector2(0, y + 14), 160, 16)
		var poses: Array = ped["poses1"] if g == "k1" else ped["poses9"]
		for k in range(poses.size()):
			var gg: String = g
			var kk := k
			var bt := _botao(chaves, "", Vector2(164 + k * 220, y), Vector2(210, 56), func() -> void: pass, "normal", 15)
			# Desenho da pose à esquerda e o nome à direita.
			var ic := IconePose.new()
			ic.pose = poses[k]
			ic.position = Vector2(6, 8)
			ic.size = Vector2(50, 40)
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bt.add_child(ic)
			var lr := _rotulo(bt, poses[k]["rotulo"], Vector2(62, 2), 144, 15, C_TEXTO)
			lr.size.y = 52
			lr.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_com_fonte(lr, "pc")
			bt.set_meta("pose", k)
			bt.set_meta("grupo", g)
			grupos[g].append(bt)
			ui["botoes"].append(bt)
			bt.pressed.connect(func() -> void:
				st[gg] = kk
				st["gerado"] = false
				pintar.call()
				aplicar.call())
	_rotulo(tela, "Você define 2 quadros-chave; o computador gera os %d intermediários. Quadro a quadro, seriam %d desenhos." % [nq - 2, nq], Vector2(24, 548), 820, 16, C_FRACO)
	var estados: Array = []
	for k in range(pedidos.size()):
		if k < st["res"].size():
			estados.append("certo" if st["res"][k] else "errado")
		else:
			estados.append("atual" if k == i else "pendente")
	_barra_lote(tela, Vector2(24, 600), estados)
	for k in range(2):
		var cv: String = ["reta", "suave"][k]
		var bt := _botao(tela, "Reta (linear)" if k == 0 else "Curva suave (cúbica)", Vector2(TX + k * 202, 68), Vector2(190, 52), func() -> void: pass, "normal", 15)
		bt.set_meta("curva", cv)
		grupos["curva"].append(bt)
		ui["botoes"].append(bt)
		bt.pressed.connect(func() -> void:
			st["curva"] = cv
			st["gerado"] = false
			pintar.call()
			aplicar.call())
	ui["botoes"].append(_botao(tela, "Gerar intermediários", Vector2(TX, 128), Vector2(TW, 52), func() -> void:
		st["gerado"] = true
		aplicar.call()
		cena.tocar()))
	ui["testar"] = _botao(tela, "Testar", Vector2(TX, 188), Vector2(250, 52), func() -> void: cena.tocar(), "principal")
	ui["botoes"].append(ui["testar"])
	ui["botoes"].append(_botao(tela, "Parar", Vector2(TX + 262, 188), Vector2(130, 52), func() -> void: cena.parar()))

	var depois := func() -> void:
		for x in ui["botoes"]:
			x.disabled = true
		if i + 1 < pedidos.size():
			_botao(tela, "Próximo pedido >", Vector2(TX, 322), Vector2(TW, 56), func() -> void:
				st["i"] = i + 1
				_carregar_equipe_keyframe(c)
				_tarefa_keyframe(c), "principal")
		else:
			var pct := _pct(st["res"])
			var ok := pct >= 70
			_registrar(c, ok)
			_fim_tutorial(c, b)
			_meta_qualidade(tela, META_POS, pct, TW)
			if ok:
				_selo("CORRIGIDO!" if int(st["corrigiu"]) > 0 else "100%", Vector2(640, 150))
			_concluir_botao(c, Vector2(TX, 248), TW, 64.0)

	ui["botoes"].append(_botao(tela, "APROVAR", Vector2(TX, 248), Vector2(TW, 64), func() -> void:
		if not st["gerado"]:
			_falar(b, "Antes de aprovar, clique em Gerar intermediários e teste a animação.", "confuso")
			return
		var certo: Dictionary = ped["certo"]
		var erros: Array = []
		if int(st["k1"]) != int(certo["k1"]):
			erros.append("a Chave 1 não bate com o início do pedido")
		if int(st["k9"]) != int(certo["k9"]):
			erros.append("a chave final não bate com o fim do pedido")
		if st["curva"] != certo["curva"]:
			erros.append("o caminho devia ser " + ("a curva suave (acelera e freia)" if certo["curva"] == "suave" else "a reta (ritmo constante)"))
		var ok := erros.is_empty()
		st["res"].append(ok)
		st["respondido"] = true
		var eq: Dictionary = ped["equipe"]
		var corrigiu: bool = ok and (int(eq["k1"]) != int(certo["k1"]) or int(eq["k9"]) != int(certo["k9"]) or eq["curva"] != certo["curva"])
		if corrigiu:
			st["corrigiu"] = int(st["corrigiu"]) + 1
		_limpar_destaque()
		_carimbo("aprovado" if ok else "com erro", Vector2(234, 180))
		if ok:
			_sfx("sfx_acerto")
			_falar(b, ("Corrigido! " if corrigiu else "Certo! ") + str(ped["explica"]), "feliz")
		else:
			_sfx("sfx_erro")
			_falar(b, "Aprovado com erro: " + ", e ".join(erros) + ". " + str(ped["explica"]), "confuso")
		depois.call(), "verde"))

	pintar.call()
	aplicar.call()
	if st["respondido"]:
		depois.call()
	else:
		_iniciar_tutorial(c, b, "A equipe já marcou as chaves e o caminho. Confira com o pedido, gere os intermediários e aprove.")


# ---------------------------------------------------------------- Pedidos.exe: técnicas e animação por computador

func _tarefa_pedidos(c: Dictionary) -> void:
	var p: Dictionary = c["params"]
	var dados: Array = Dados.PEDIDOS[p["lista"]]
	var itens: Array = p["itens"]
	if not c.has("progresso"):
		c["progresso"] = {"i": 0, "res": [], "ordem": [], "respondido": false, "escolha": ""}
	var st: Dictionary = c["progresso"]
	var i: int = st["i"]
	var d: Dictionary = dados[itens[i]]
	var e_ordem: bool = d.get("tipo", "") == "ordem"
	_nova_tela("pedidos", "liso")
	_faixa_app("Pedidos.exe", str(Dados.CARTOES[c["tipo"]]["nome"]) + " · pedido %d de %d" % [i + 1, itens.size()], "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(c)
	var carta := _painel(tela, Vector2(24, 66), Vector2(820, 300), C_PAPEL, 10, Color("c9b892"))
	carta.name = "Carta"
	_rotulo(carta, "De: " + str(d["cliente"]), Vector2(24, 18), 600, 18, Color("6b5b45"))
	_rotulo(carta, d["texto"], Vector2(24, 56), 772, 24, C_TINTA)
	var lbl_ordem := _rotulo(carta, "", Vector2(24, 196), 520, 20, C_TINTA)   # até x 544: o carimbo fica em x 560
	var estados: Array = []
	for k in range(itens.size()):
		if k < st["res"].size():
			estados.append("certo" if st["res"][k] else "errado")
		else:
			estados.append("atual" if k == i else "pendente")
	var lote_ped := _barra_lote(tela, Vector2(24, 380), estados)
	var area := Control.new()
	area.name = "Carimbos"
	area.position = Vector2(24, 436)
	area.size = Vector2(820, 156)
	area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(area)
	var opcoes: Array = p["opcoes"][str(itens[i])]
	var botoes: Array = []
	var ui := {"confirmar": null, "escolha": ""}

	var depois := func() -> void:
		for x in botoes:
			x.disabled = true
		if ui["confirmar"] != null and is_instance_valid(ui["confirmar"]):
			ui["confirmar"].queue_free()
		var ok_i: bool = st["res"][i]
		# A bolinha do pedido respondido já fica verde ou vermelha.
		var est_ped: Array = estados.duplicate()
		est_ped[i] = "certo" if ok_i else "errado"
		lote_ped.queue_free()
		_barra_lote(tela, Vector2(24, 380), est_ped)
		var marca := _painel(carta, Vector2(560, 214), Vector2(236, 66), Color(0, 0, 0, 0), 10, C_OK.darkened(0.3) if ok_i else C_ERRO)
		marca.rotation = deg_to_rad(-6)
		_com_fonte(_rotulo(marca, "ACEITO" if ok_i else "RECUSADO", Vector2(0, 14), 236, 26, C_OK.darkened(0.3) if ok_i else C_ERRO, true), "titulo")
		# Opções: a certa fica verde; a sua, se errada, vermelha (como no quiz).
		if not e_ordem:
			for x in botoes:
				if x.get_meta("carimbo") == d["certa"]:
					_estilizar_botao(x, "certo")
					_etiqueta_opcao(x, "✓ sua resposta" if ok_i else "✓ certa", C_TINTA)
				elif x.get_meta("carimbo") == st["escolha"]:
					_estilizar_botao(x, "errado")
					_etiqueta_opcao(x, "✗ sua resposta", C_TEXTO)
		else:
			# Etapas: cada botão mostra a posição certa; verde se você pôs no lugar certo, vermelho se não.
			for x in botoes:
				var nome_etapa: String = x.get_meta("etapa")
				var pos_certa: int = d["etapas"].find(nome_etapa)
				var pos_sua: int = st["ordem"].find(nome_etapa)
				var no_lugar := pos_certa == pos_sua
				_estilizar_botao(x, "certo" if no_lugar else "errado")
				x.text = nome_etapa
				_etiqueta_opcao(x, ("✓ %dª etapa" % (pos_certa + 1)) if no_lugar else ("✗ certa: %dª (você pôs %s)" % [pos_certa + 1, ("%dª" % (pos_sua + 1)) if pos_sua >= 0 else "—"]), C_TINTA if no_lugar else C_TEXTO)
		var certa_txt := ""
		if not ok_i:
			if e_ordem:
				var partes: Array = []
				for k in range(d["etapas"].size()):
					partes.append("%d. %s" % [k + 1, d["etapas"][k]])
				certa_txt = "   ".join(partes)
			else:
				certa_txt = str(d["certa"])
		_veredito(tela, Vector2(24, 604), 820, ok_i, certa_txt)
		if i + 1 < itens.size():
			_botao(tela, "Próximo pedido >", Vector2(TX, 68), Vector2(TW, 60), func() -> void:
				st["i"] = i + 1
				st["respondido"] = false
				st["ordem"] = []
				st["escolha"] = ""
				_tarefa_pedidos(c), "principal")
		else:
			var pct := _pct(st["res"])
			var ok := pct >= 70
			_registrar(c, ok)
			_fim_tutorial(c, b)
			_meta_qualidade(tela, META_POS, pct, TW)
			if ok:
				_sfx("sfx_acerto")
				_selo("100%" if pct == 100 else "%d%%" % pct, Vector2(640, 110))
			_concluir_botao(c, Vector2(TX, 68), TW, 60.0)

	var responder := func(certo: bool, escolha: String) -> void:
		st["res"].append(certo)
		st["respondido"] = true
		st["escolha"] = escolha
		_limpar_destaque()
		if certo:
			_sfx("sfx_carimbo")
			_falar(b, "Certo! " + str(d["explica"]), "feliz")
		else:
			_sfx("sfx_erro")
			var certa := " → ".join(d["etapas"]) if e_ordem else str(d["certa"])
			_falar(b, "Não era essa. A resposta é " + certa + ". " + str(d["explica"]), "confuso")
		depois.call()

	# Nada é enviado no clique: a resposta só vale no "Confirmar resposta" (evita erro por clique sem querer).
	var pintar_ordem := func() -> void:
		var partes: Array = []
		for k in range(st["ordem"].size()):
			partes.append("%d. %s" % [k + 1, st["ordem"][k]])
		lbl_ordem.text = "Sua ordem: " + ("  ".join(partes) if not partes.is_empty() else "(clique nas etapas abaixo; clique de novo para tirar)")
		for x in botoes:
			var nome_etapa: String = x.get_meta("etapa")
			var pos_e: int = st["ordem"].find(nome_etapa)
			x.text = ("%d.  %s" % [pos_e + 1, nome_etapa]) if pos_e >= 0 else nome_etapa
			_estilizar_botao(x, "normal", pos_e >= 0)
		if ui["confirmar"] != null:
			ui["confirmar"].disabled = st["ordem"].size() != d["etapas"].size()
	if e_ordem:
		for k in range(opcoes.size()):
			var v: String = opcoes[k]
			var bt := _botao(area, v, Vector2((k % 2) * 418, (k / 2) * 84), Vector2(406, 72), func() -> void: pass, "normal", 20)
			bt.set_meta("etapa", v)
			botoes.append(bt)
			bt.pressed.connect(func() -> void:
				if st["respondido"]:
					return
				if st["ordem"].has(v):
					st["ordem"].erase(v)   # clicar de novo tira a etapa
				else:
					st["ordem"].append(v)
				pintar_ordem.call())
	else:
		for k in range(opcoes.size()):
			var v2: String = opcoes[k]
			var bt := _botao(area, v2, Vector2((k % 2) * 418, (k / 2) * 84), Vector2(406, 72), func() -> void: pass, "normal", 20)
			bt.set_meta("carimbo", v2)
			botoes.append(bt)
			bt.pressed.connect(func() -> void:
				if st["respondido"]:
					return
				ui["escolha"] = v2
				for x in botoes:
					_estilizar_botao(x, "normal", x == bt)
				ui["confirmar"].disabled = false)
	if not st["respondido"]:
		ui["confirmar"] = _botao(tela, "Confirmar resposta", Vector2(TX, 68), Vector2(TW, 60), func() -> void:
			if st["respondido"]:
				return
			if e_ordem:
				responder.call(st["ordem"] == d["etapas"], " → ".join(st["ordem"]))
			else:
				responder.call(ui["escolha"] == d["certa"], ui["escolha"]), "verde")
		ui["confirmar"].disabled = true
		if e_ordem:
			pintar_ordem.call()
	if st["respondido"]:
		depois.call()
		_falar(b, str(d["explica"]))
	else:
		_iniciar_tutorial(c, b, "Leia o pedido e carimbe a resposta certa.")


# ---------------------------------------------------------------- fim do dia e manhã seguinte

func _tela_fim_dia() -> void:
	var r := _resumo_dia(cartoes)
	_nova_tela("fim_dia", "liso")
	_faixa("Fim do dia %d" % dia)
	var p := _painel(tela, Vector2(60, 84), Vector2(760, 440), C_CARTAO)
	_rotulo(p, "Resumo do dia %d" % dia, Vector2(30, 20), 700, 30, C_DESTAQUE)
	var linhas := [
		"Tarefas feitas: %d" % r["total"],
		"Acertos: %d de %d (%d%%)" % [r["acertos"], r["total"], roundi(100.0 * r["acertos"] / max(1, r["total"]))],
		"Consultas ao Manual com o Quadrinho: %d" % r["dicas"]
	]
	_rotulo(p, "\n".join(linhas), Vector2(30, 66), 700, 21)
	var y := 172.0
	for c in cartoes:
		var ok: bool = c["acertou"] == true
		_rotulo(p, ("✓ " if ok else "✗ ") + str(Dados.CARTOES[c["tipo"]]["nome"]) + " · " + _texto_cartao(c), Vector2(30, y), 700, 18, Color("7fe0a8") if ok else Color("ff9a9d"))
		y += 30
	_barra_lote(p, Vector2(30, y + 6), _estados_cartoes())
	_meta_qualidade(p, Vector2(30, y + 56), roundi(100.0 * r["acertos"] / max(1, r["total"])), 700)
	_retrato_gerente(tela, "satisfeita", Vector2(922, 104))
	var av := _aviso(Vector2(60, 540), 760, "À noite, o gerente revisa tudo o que você entregou.")
	av.size.y = 60
	_botao(tela, "Ir para o dia %d >" % (dia + 1), Vector2(860, 600), Vector2(380, 60), _proximo_dia, "principal")


func _proximo_dia() -> void:
	historico.append(_resumo_dia(cartoes))
	dia += 1
	cartoes = _gerar_cartoes(dia)
	_salvar()
	_tela_manha()


## Retorno do gerente sobre o dia anterior.
func _falas_manha() -> Array:
	var h: Dictionary = historico[historico.size() - 1]
	var pct: float = 100.0 * h["acertos"] / float(max(1, h["total"]))
	var G: Dictionary = Dados.FALAS_GERENTE
	var txt: String
	var expr: String
	if pct >= 100.0:
		txt = G["manha100"]; expr = "satisfeita"
	elif pct >= 70.0:
		txt = G["manha70"]; expr = "satisfeita"
	elif pct >= 40.0:
		txt = G["manha40"]; expr = "seria"
	else:
		txt = G["manha0"]; expr = "preocupada"
	return [
		_fala_gerente(_preencher(txt, {"n": h["total"], "x": h["acertos"], "tema": h["tema_mais_errado"]}), expr, _voz_manha(h)),
		_fala_gerente(G["usouIA"] if int(h["dicas"]) > 0 else G["naoUsouIA"], expr, _voz_gerente("usouIA" if int(h["dicas"]) > 0 else "naoUsouIA"))
	]


## Voz do retorno da manhã: uma gravação por resultado do dia 1 (4 tarefas): gerente_manha_0 … _4.
## Com 2 de 4 o texto cita o tema mais errado, então há uma gravação por tema (gerente_manha_2_<tema>).
func _voz_manha(h: Dictionary) -> String:
	if int(h["total"]) != 4:
		return ""
	var x := int(h["acertos"])
	if x == 2:
		var temas := {"stop motion": "stopmotion", "quadros por segundo": "fps", "quadros por segundo e tempo real": "tempo_real", "técnicas de animação": "tecnicas"}
		return "gerente_manha_2_" + str(temas.get(str(h["tema_mais_errado"]), "x"))
	return "gerente_manha_%d" % x


func _tela_manha() -> void:
	_nova_tela("manha")
	_dialogo(_falas_manha(), func() -> void: _tela_escritorio())


# ---------------------------------------------------------------- manual (programa do computador)
# Tópicos clicáveis, como um livro de regras: "Como fazer" (Dados.AJUDA, com exemplo e teoria por trás)
# e "Teoria" (Dados.MANUAL). `pagina` indexa a lista junta.

func _topicos_manual() -> Array:
	return Dados.AJUDA + Dados.MANUAL


func _manual_inicio() -> void:
	if manual_visto:
		_tela_manual()
		return
	manual_visto = true
	_nova_tela("intro_manual", "liso")
	_faixa_app("Manual", "Quadrinho / Manual do Estagiário")
	_dialogo([Dados.FALAS["manual"]], _tela_manual)


func _secao(caixa: Control, texto: String) -> void:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", 16)
	l.add_theme_color_override("font_color", Color("b5651d"))
	caixa.add_child(l)


func _paragrafos(caixa: Control, texto: String) -> void:
	for l in texto.split("\n"):
		if l.strip_edges() == "":
			continue
		var p := Label.new()
		p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p.custom_minimum_size = Vector2(812, 0)
		p.text = ("•  " + l.substr(2)) if l.begins_with("- ") else l
		p.add_theme_font_size_override("font_size", 19)
		p.add_theme_color_override("font_color", Color("2a2a2a"))
		caixa.add_child(p)


func _exemplo(caixa: Control, id: String) -> void:
	var h := Control.new()
	caixa.add_child(h)
	var legenda := ""
	match id:
		"quadros":
			h.custom_minimum_size = Vector2(812, 180)
			_player(h, Vector2.ZERO, Vector2(320, 180), _sequencia_certa(), 12)
			legenda = "O stop motion completo tocando a 12 quadros por segundo: cada foto é um quadro e os dados andam só um pouco de uma para a outra."
		"fps":
			h.custom_minimum_size = Vector2(812, 160)
			_demo_fps(h, Vector2.ZERO, Vector2(400, 160), 6, "6 fps: dá pulos")
			_demo_fps(h, Vector2(412, 0), Vector2(400, 160), 24, "24 fps: desliza")
		"calc":
			h.custom_minimum_size = Vector2(812, 130)
			var pc := _painel(h, Vector2.ZERO, Vector2(812, 130), C_CARTAO, 10)
			_rotulo(pc, "3 segundos a 12 qps = 3 × 12 = 36 imagens\n1 minuto a 24 qps = 60 × 24 = 1.440 imagens\n48 quadros a 24 qps = 48 ÷ 24 = 2 segundos", Vector2(18, 12), 776, 21, C_FPS)
		"cel":
			h.custom_minimum_size = Vector2(812, 230)
			var cc := CenaCel.new()
			cc.size = Vector2(400, 230)
			cc.camadas = _camadas_certas()
			cc.tocando = true
			h.add_child(cc)
			legenda = "Base com o cenário, desenhado uma vez só, e 4 folhas de celuloide só com o personagem."
		"key":
			h.custom_minimum_size = Vector2(812, 220)
			var ped: Dictionary = _pedidos_keyframe()[0]
			var ci := CenaInterp.new()
			ci.size = Vector2(500, 220)
			ci.k1 = ped["poses1"][0]
			ci.k9 = ped["poses9"][0]
			ci.curva = "suave"
			ci.gerado = true
			ci.auto = true
			h.add_child(ci)
			legenda = "Duas chaves (início e fim). Os fantasmas são os 7 quadros que o computador gerou, mais juntos nas pontas: a curva suave acelera e freia."
	if legenda != "":
		var x := 412.0 if id == "cel" else (512.0 if id == "key" else 332.0)
		var l := _rotulo(h, legenda, Vector2(x, 10), 812 - x, 17, Color("2a2a2a"))
		l.name = "Legenda"


func _tela_manual() -> void:
	var topicos := _topicos_manual()
	var n_ajuda: int = Dados.AJUDA.size()
	pagina = clampi(pagina, 0, topicos.size() - 1)
	_nova_tela("manual", "liso")
	if not retorno_manual.is_empty():
		_faixa_app("Manual", "Quadrinho / Manual do Estagiário", "◀ Voltar ao programa", func() -> void:
			var c: Dictionary = retorno_manual["cartao"]
			retorno_manual = {}
			_abrir_tarefa(c))
	else:
		_faixa_app("Manual", "Quadrinho / Manual do Estagiário", "◀ Área de trabalho", _tela_computador)
	var indice := ScrollContainer.new()
	indice.position = Vector2(24, 68)
	indice.size = Vector2(344, 636)
	indice.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_barra_grossa(indice)
	tela.add_child(indice)
	var lista := VBoxContainer.new()
	lista.custom_minimum_size = Vector2(326, 0)
	lista.add_theme_constant_override("separation", 4)
	indice.add_child(lista)
	for k in range(topicos.size()):
		if k == 0 or k == n_ajuda:
			var cab := Label.new()
			cab.text = "COMO FAZER" if k == 0 else "TEORIA"
			cab.add_theme_font_size_override("font_size", 16)
			cab.add_theme_color_override("font_color", C_DESTAQUE)
			lista.add_child(cab)
		var kk := k
		var bi := _botao(lista, topicos[k]["titulo"], Vector2.ZERO, Vector2(326, 36), func() -> void:
			pagina = kk
			_tela_manual(), "principal" if k == pagina else "normal", 14)
		bi.custom_minimum_size = Vector2(326, 36)
		bi.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bi.clip_text = true
		if k == pagina:
			# Página aberta sempre à vista no índice (senão ela fica abaixo da dobra).
			indice.ensure_control_visible.call_deferred(bi)
	var alt := 636.0 if retorno_manual.is_empty() else 480.0
	var folha := _painel(tela, Vector2(380, 68), Vector2(876, alt), C_PAPEL, 14)
	var rolagem := ScrollContainer.new()
	rolagem.position = Vector2(24, 16)
	rolagem.size = Vector2(836, alt - 32)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_barra_grossa(rolagem)
	folha.add_child(rolagem)
	var caixa := VBoxContainer.new()
	caixa.custom_minimum_size = Vector2(812, 0)
	caixa.add_theme_constant_override("separation", 10)
	rolagem.add_child(caixa)
	var atual: Dictionary = topicos[pagina]
	var tit := Label.new()
	tit.text = atual["titulo"]
	tit.add_theme_font_size_override("font_size", 28)
	tit.add_theme_color_override("font_color", Color("2a2a2a"))
	caixa.add_child(tit)
	if pagina < n_ajuda:
		_secao(caixa, "COMO FAZER")
		_paragrafos(caixa, atual["texto"])
		if str(atual["exemplo"]) != "":
			_secao(caixa, "EXEMPLO")
			_exemplo(caixa, atual["exemplo"])
		var passos_m: Array = atual.get("passos", [])
		if not passos_m.is_empty():
			_secao(caixa, "PASSO A PASSO DE UM EXEMPLO")
			if str(atual.get("carta", "")) != "":
				_paragrafos(caixa, str(atual["carta"]))
			var linhas_p: Array = []
			for k in range(passos_m.size()):
				linhas_p.append("%d. %s" % [k + 1, passos_m[k]])
			_paragrafos(caixa, "\n".join(linhas_p))
		if str(atual["porTras"]) != "":
			_secao(caixa, "POR TRÁS DA TAREFA")
			_paragrafos(caixa, atual["porTras"])
		var teoria := int(atual["teoria"])
		if teoria > 0:
			var bt := _botao(caixa, "Ler a teoria: página %d ▶" % teoria, Vector2.ZERO, Vector2(360, 44), func() -> void:
				pagina = n_ajuda + teoria - 1
				_tela_manual(), "principal", 17)
			bt.custom_minimum_size = Vector2(360, 44)
			bt.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	else:
		if atual.get("imagem", "") == "quadros":
			_exemplo(caixa, "quadros")
		_paragrafos(caixa, atual["texto"])
	if not retorno_manual.is_empty():
		var d := _painel(tela, Vector2(380, 560), Vector2(876, 144), C_CARTAO, 12)
		_robo_img(d, Vector2(12, 12), Vector2(70, 92))
		_rotulo(d, Dados.ROBO + " · IA do estúdio", Vector2(96, 10), 760, 15, C_DESTAQUE)
		_rotulo(d, str(retorno_manual["texto"]), Vector2(96, 34), 760, 17)


# ---------------------------------------------------------------- Bastidores (vídeo) e elevador

func _tela_bastidores() -> void:
	_nova_tela("bastidores", "liso")
	_faixa_app("Bastidores", "Time-lapse: o cenário sendo desenhado (150× mais rápido)", "◀ Área de trabalho", func() -> void:
		musica.stream_paused = not musica_ligada
		_tela_computador())
	var mol := _painel(tela, Vector2(140, 76), Vector2(1000, 600), Color("111111"), 18)
	var caminho := "res://assets/video/bastidores.ogv"
	if ResourceLoader.exists(caminho):
		mol.clip_contents = true
		var v := VideoStreamPlayer.new()
		v.expand = true   # antes do tamanho: senão o vídeo fica no tamanho original e vaza da janela
		v.stream = load(caminho)
		v.position = Vector2(14, 26)
		v.size = Vector2(972, 547)   # 16:9
		mol.add_child(v)
		v.finished.connect(func() -> void: musica.stream_paused = not musica_ligada)
		musica.stream_paused = true
		v.play()
		v.size = Vector2(972, 547)
	else:
		_rotulo(mol, "Vídeo de bastidores em breve.", Vector2(0, 280), 1000, 24, C_FRACO, true)


## Projetor: o stop motion completo, em várias taxas, para ver a animação inteira.
func _tela_projecao() -> void:
	_nova_tela("projecao", "liso")
	_faixa_app("Projetor", "Stop motion completo · %d quadros" % quadros.size(), "◀ Área de trabalho", _tela_computador)
	var b := _painel_quadrinho(null)
	var st := {"player": null}
	var info := _rotulo(tela, "", Vector2(24, 540), 820, 20, C_FPS)
	_com_fonte(info, "mono")
	var botoes_taxa := {}
	var tocar := func(fps: int) -> void:
		for t in botoes_taxa.keys():
			_estilizar_botao(botoes_taxa[t], "principal" if t == fps else "normal", t == fps)
		if st["player"] != null:
			tela.remove_child(st["player"])
			st["player"].queue_free()
		st["player"] = _player(tela, Vector2(24, 66), Vector2(820, 461), _sequencia_certa(), fps)
		st["player"].name = "PlayerCompleto"
		info.text = "%d quadros ÷ %d quadros por segundo = %s segundos" % [quadros.size(), fps, ("%.1f" % (quadros.size() / float(fps))).replace(".", ",")]
	for k in range(3):
		var f: int = [24, 12, 8][k]
		botoes_taxa[f] = _botao(tela, "Tocar a %d qps" % f, Vector2(TX, 68 + k * 62), Vector2(TW, 54), func() -> void: tocar.call(f), "normal")
	_botao(tela, "Parar", Vector2(TX, 254), Vector2(TW, 54), func() -> void:
		if st["player"] != null:
			_parar_player(st["player"]))
	_falar(b, "Esta é a animação inteira da equipe, foto por foto. Troque a taxa: com mais quadros por segundo o movimento fica mais suave e a animação dura menos. A conta é a mesma da Calculadora de Quadros 98.")
	tocar.call(24)


## Painel do elevador (arte tela_elevador.png): os círculos são os botões, o nome do andar fica na faixa.
func _tela_elevador() -> void:
	_nova_tela("elevador", "elevador")
	_voltar("◀ Voltar", func() -> void: _transicao(_tela_escritorio), null, 116.0)
	var vis_t := _rotulo(tela, "ANDAR 1 · ANIMAÇÃO", Vector2(130, 650), 1020, 26, C_DESTAQUE, true)
	_com_fonte(vis_t, "visor")
	var vis_m := _rotulo(tela, "Esse elevador leva aos outros setores do estúdio.", Vector2(130, 682), 1020, 20, C_FPS, true)
	_com_fonte(vis_m, "visor")
	_tocar_voz(_voz_do_texto(vis_m.text))
	var pendentes := cartoes.filter(func(c): return c["status"] != "feito").size()
	var ultimo := _ultimo_dia()
	var andares := [
		["3", "Andar 3 — Música e voz", "Trancado: abre no jogo completo", "trancado"],
		["2", "Andar 2 — Vídeo", "Trancado: abre no jogo completo", "trancado"],
		["1", "Andar 1 — Animação", "Você está aqui", "aqui"],
		["T", "Térreo — Saída", ("Avaliação final" if ultimo else "Encerrar o dia") if pendentes == 0 else "Termine as tarefas do quadro antes de sair", "saida"]
	]
	var destino: Callable = _avaliacao_final if ultimo else _tela_fim_dia
	for k in range(andares.size()):
		var a: Array = andares[k]
		var cy := 101.0 + k * 160.0
		var faixa := Control.new()
		faixa.position = Vector2(440, cy - 28)
		faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tela.add_child(faixa)
		_com_fonte(_rotulo(faixa, a[1], Vector2(0, 0), 640, 28, C_TEXTO), "placa")
		_com_fonte(_rotulo(faixa, a[2], Vector2(0, 40), 640, 18, C_FRACO), "placa")
		if a[3] == "trancado":
			faixa.modulate = Color(1, 1, 1, 0.5)
		var ativo: bool = a[3] == "saida" and pendentes == 0
		var cor_aro := C_DESTAQUE if a[3] == "aqui" else (C_OK if ativo else Color(0, 0, 0, 0))
		var aro := _painel(tela, Vector2(251 - 72, cy - 72), Vector2(144, 144), Color(0, 0, 0, 0), 72, cor_aro)
		var sb: StyleBoxFlat = aro.get_theme_stylebox("panel")
		sb.set_border_width_all(5)
		var tipo: String = a[3]
		var bt := _botao_invisivel(tela, Vector2(130, 130), func() -> void:
			if tipo == "trancado":
				_sfx("sfx_erro")
				vis_m.text = "Trancado: esse setor só abre no jogo completo, depois que você for contratado."
			elif tipo == "aqui":
				_sfx("sfx_clique")
				vis_m.text = "Você já está no setor de Animação. Volte para a mesa e continue o treinamento."
			elif pendentes > 0:
				_sfx("sfx_erro")
				vis_m.text = "Ainda há %d tarefa(s) no quadro. Termine antes de sair." % pendentes
			else:
				_sfx("sfx_clique")
				sb.border_color = C_DESTAQUE
				vis_t.text = "DESCENDO..."
				vis_m.text = "Bom trabalho hoje."
				get_tree().create_timer(0.6).timeout.connect(func() -> void: _transicao(destino)))
		bt.position = Vector2(251 - 65, cy - 65)
		bt.name = "Andar" + a[0]


# ---------------------------------------------------------------- avaliação final (quiz)

## A avaliação chega no computador (o Quadrinho avisa).
func _avaliacao_final() -> void:
	_fase = "avaliacao"
	_salvar()
	_nova_tela("pre_avaliacao", "liso")
	_faixa_app("Avaliação", "Avaliação final do gerente")
	_dialogo([Dados.FALAS["avaliacao"]], _quiz_iniciar)


func _quiz_iniciar() -> void:
	var todas := _embaralhar(Dados.QUIZ)
	var escolha: Array = []
	for cat in ["stopmotion", "fps"]:
		for q in todas:
			if q["cat"] == cat and not escolha.has(q):
				escolha.append(q)
				break
	for q in todas:
		if escolha.size() < 10 and not escolha.has(q):
			escolha.append(q)
	quiz = {"lista": _embaralhar(escolha), "i": 0, "acertos": 0, "respostas": []}
	_quiz_pergunta()


func _quiz_pergunta() -> void:
	var lista: Array = quiz["lista"]
	var i: int = quiz["i"]
	var q: Dictionary = lista[i]
	_nova_tela("quiz", "liso")
	_faixa_app("Avaliação", "Avaliação final: pergunta %d de %d" % [i + 1, lista.size()])
	# Barra de lote: uma bolinha por pergunta (certo, errado, atual, pendente).
	var estados_quiz := func() -> Array:
		var e: Array = []
		var resp: Array = quiz["respostas"]
		for k in range(lista.size()):
			if k < resp.size():
				e.append("certo" if resp[k] else "errado")
			elif k == i:
				e.append("atual")
			else:
				e.append("pendente")
		return e
	var largura_lote := lista.size() * 52.0 - 12.0
	var st := {"lote": _barra_lote(tela, Vector2((W - largura_lote) / 2.0, 76), estados_quiz.call())}
	var pq := _painel(tela, Vector2(60, 128), Vector2(1160, 156), C_CARTAO)
	_rotulo(pq, q["p"], Vector2(24, 24), 1112, 28)
	var opcoes := _embaralhar([q["certa"]] + q["erradas"])
	var botoes: Array = []
	for k in range(opcoes.size()):
		var texto: String = opcoes[k]
		var bt := _botao(tela, texto, Vector2(60 + (k % 2) * 590, 300 + (k / 2) * 120), Vector2(570, 100), func() -> void: pass, "normal", 20)
		_com_fonte(bt, "negrito")
		botoes.append(bt)
		bt.pressed.connect(func() -> void:
			if st["respondida"]:
				return
			st["escolha"] = texto
			st["botao"] = bt
			for x in botoes:
				_estilizar_botao(x, "normal", x == bt)
			st["confirmar"].disabled = false)
	# A resposta só vale no "Confirmar resposta" (evita erro por clique sem querer).
	st["respondida"] = false
	st["escolha"] = ""
	st["confirmar"] = _botao(tela, "Confirmar resposta", Vector2(860, 590), Vector2(360, 56), func() -> void:
		if st["respondida"] or st["escolha"] == "":
			return
		st["respondida"] = true
		st["confirmar"].queue_free()
		var texto: String = st["escolha"]
		var bt: Button = st["botao"]
		if true:
			for x in botoes:
				x.disabled = true
				if x.text == q["certa"]:
					_estilizar_botao(x, "certo")
			if texto == q["certa"]:
				quiz["acertos"] = int(quiz["acertos"]) + 1
				quiz["respostas"].append(true)
				_etiqueta_opcao(bt, "✓ sua resposta", C_TINTA)
				_veredito(tela, Vector2(60, 532), 760, true, "", str(q.get("explica", "")))
				_sfx("sfx_acerto")
			else:
				_estilizar_botao(bt, "errado")
				quiz["respostas"].append(false)
				_etiqueta_opcao(bt, "✗ sua resposta", C_TEXTO)
				for x in botoes:
					if x.text == q["certa"]:
						_etiqueta_opcao(x, "✓ certa", C_TINTA)
				_veredito(tela, Vector2(60, 532), 760, false, str(q["certa"]), str(q.get("explica", "")))
				_sfx("sfx_erro")
			st["lote"].queue_free()
			var est: Array = estados_quiz.call()
			est[i] = "certo" if quiz["respostas"][i] else "errado"
			st["lote"] = _barra_lote(tela, Vector2((W - largura_lote) / 2.0, 76), est)
			var ultima := i + 1 >= lista.size()
			_botao(tela, "Ver resultado" if ultima else "Próxima pergunta >", Vector2(860, 590), Vector2(360, 56), func() -> void:
				quiz["i"] = i + 1
				if ultima:
					var ac: int = quiz["acertos"]
					_calcular_resultado(roundi(100.0 * ac / lista.size()), ac, lista.size())
				else:
					_quiz_pergunta(), "principal"), "verde")
	st["confirmar"].disabled = true


# ---------------------------------------------------------------- ranking e finais

## Acerto das tarefas no intensivo (dias encerrados + dia atual), usado no desempate.
func _acerto_tarefas() -> float:
	var dias := historico.duplicate()
	var tem_atual := false
	for h in historico:
		if int(h["dia"]) == dia:
			tem_atual = true
	if not tem_atual:
		dias.append(_resumo_dia(cartoes))
	var total := 0
	var acertos := 0
	for h in dias:
		total += int(h["total"])
		acertos += int(h["acertos"])
	return float(acertos) / total if total > 0 else 0.0


func _calcular_resultado(pct: int, acertos: int, total: int) -> void:
	var desempate_positivo := _acerto_tarefas() >= 0.7
	var lista: Array = []
	for r in Dados.RIVAIS:
		lista.append({"nome": r["nome"], "nota": clampi(int(r["base"]) + randi_range(-5, 5), 0, 100), "jogador": false})
	lista.append({"nome": "Você", "nota": pct, "jogador": true})
	lista.sort_custom(func(a, b) -> bool:
		if a["nota"] != b["nota"]:
			return a["nota"] > b["nota"]
		if a["jogador"]:
			return desempate_positivo
		if b["jogador"]:
			return not desempate_positivo
		return false)
	var posicao := 0
	for k in range(lista.size()):
		if lista[k]["jogador"]:
			posicao = k + 1
	final_info = {"pct": pct, "acertos": acertos, "total": total, "ranking": lista, "posicao": posicao}
	_fase = "final"
	_salvar()
	_tela_ranking()


func _tela_ranking() -> void:
	var f := final_info
	var vagas: int = Dados.VAGAS
	_nova_tela("ranking", "liso")
	_faixa("Resultado da avaliação final")
	var nota := _painel(tela, Vector2(60, 100), Vector2(380, 420), C_CARTAO)
	_rotulo(nota, "Sua nota", Vector2(0, 26), 380, 24, C_FRACO, true)
	var pct := _rotulo(nota, "%d%%" % f["pct"], Vector2(0, 70), 380, 100, C_DESTAQUE, true)
	_com_fonte(pct, "titulo")
	pct.pivot_offset = Vector2(190, 60)
	pct.scale = Vector2(0.3, 0.3)
	pct.create_tween().tween_property(pct, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_rotulo(nota, "%d acertos em %d perguntas" % [f["acertos"], f["total"]], Vector2(0, 210), 380, 22, C_FRACO, true)
	_rotulo(nota, "Tarefas do intensivo: %d%% de acerto (usado no desempate)" % roundi(100.0 * _acerto_tarefas()), Vector2(40, 260), 300, 20, C_TEXTO, true)
	_meta_qualidade(nota, Vector2(30, 340), int(f["pct"]), 320)

	var tab := _painel(tela, Vector2(480, 100), Vector2(740, 420), C_CARTAO)
	_rotulo(tab, "Ranking dos candidatos", Vector2(30, 22), 680, 28)
	var y := 76.0
	var ranking: Array = f["ranking"]
	for k in range(ranking.size()):
		var r: Dictionary = ranking[k]
		if k == vagas:
			var corte := ColorRect.new()
			corte.position = Vector2(30, y + 2)
			corte.size = Vector2(680, 4)
			corte.color = C_ERRO
			tab.add_child(corte)
			_rotulo(tab, "%d vagas" % vagas, Vector2(30, y + 6), 680, 16, Color("ff9a9d")).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			y += 30
		var voce: bool = r["jogador"]
		var linha := _painel(tab, Vector2(30, y), Vector2(680, 64), C_DESTAQUE if voce else C_CARTAO_CLARO, 8)
		var cor_txt := C_TINTA if voce else C_TEXTO
		_rotulo(linha, "%dº" % (k + 1), Vector2(18, 16), 60, 24, (C_OK if k < vagas and not voce else cor_txt))
		_rotulo(linha, r["nome"], Vector2(90, 16), 400, 24, cor_txt)
		var nl := _rotulo(linha, "%d%%" % r["nota"], Vector2(500, 16), 160, 24, cor_txt)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 72
	_sfx("sfx_acerto" if int(f["posicao"]) <= vagas else "sfx_erro")
	_botao(tela, "Ver resultado >", Vector2(860, 580), Vector2(360, 60), _tela_final, "principal")


func _tela_final() -> void:
	var f := final_info
	var G: Dictionary = Dados.FALAS_GERENTE
	var vagas: int = Dados.VAGAS
	var posicao: int = f["posicao"]
	var contratado := posicao <= vagas
	var titulo: String
	var fala: String
	var expr: String
	if contratado:
		titulo = "Contratado!"; fala = G["contratado"]; expr = "sorrindo"
	elif posicao == vagas + 1:
		titulo = "Lista de espera"; fala = G["espera"]; expr = "seria"
	else:
		titulo = "Não foi desta vez"; fala = G["naoFoi"]; expr = "preocupada"
	var chave_g := "contratado" if contratado else ("espera" if posicao == vagas + 1 else "naoFoi")
	_nova_tela("final")
	_faixa("Fim do intensivo")
	_retrato_gerente(tela, expr, Vector2(102, 84))
	var c := _painel(tela, Vector2(440, 110), Vector2(780, 440), C_CARTAO)
	var pos_l := _rotulo(c, "%dº lugar" % posicao, Vector2(0, 30), 780, 100, C_DESTAQUE, true)
	_com_fonte(pos_l, "titulo")
	pos_l.pivot_offset = Vector2(390, 60)
	_rotulo(c, "Nota %d%% (%d de %d) na avaliação final" % [f["pct"], f["acertos"], f["total"]], Vector2(0, 170), 780, 22, C_FRACO, true)
	_com_fonte(_rotulo(c, titulo, Vector2(0, 220), 780, 40, C_TEXTO, true), "titulo")
	_rotulo(c, "“" + fala + "”", Vector2(40, 285), 700, 22, C_TEXTO, true)
	_rotulo(c, Dados.GERENTE + ", gerente", Vector2(0, 330), 780, 18, C_FRACO, true)
	# O Quadrinho só existe no computador: aqui ele aparece como mensagem do Lanterna OS.
	var msg := _painel(tela, Vector2(40, 430), Vector2(380, 150), C_CARTAO, 12)
	_rotulo(msg, "Mensagem do Quadrinho no seu computador:", Vector2(14, 10), 352, 15, C_DESTAQUE)
	var fala_final: Dictionary = Dados.FALAS["contratado"] if contratado else Dados.FALAS["consolo"]
	_robo_img(msg, Vector2(10, 38), Vector2(72, 96), "acerto" if contratado else "confuso")
	_rotulo(msg, fala_final["texto"], Vector2(92, 36), 274, 18)
	# Primeiro o gerente (se gravado), depois o Quadrinho.
	_tocar_em_seguida([_voz_gerente(chave_g), str(fala_final["audio"])])
	if contratado:
		_botao(tela, "Créditos", Vector2(460, 600), Vector2(360, 56), _tela_creditos, "principal")
		_botao(tela, "Jogar de novo", Vector2(840, 600), Vector2(360, 56), _iniciar_jogo)
	else:
		_botao(tela, "Refazer a avaliação final", Vector2(460, 600), Vector2(360, 56), _quiz_iniciar, "principal")
		_botao(tela, "Recomeçar o intensivo", Vector2(840, 600), Vector2(360, 56), _iniciar_jogo)


# ---------------------------------------------------------------- atalho de apresentação (tecla P)

## Preenche os dias anteriores com resultado médio (2 de 3 certas, 1 consulta à IA).
func _preencher_dias_ate(alvo: int) -> void:
	if not iniciado:
		_reiniciar_intensivo()
	while dia < alvo:
		_marcar_dia_medio()
		historico.append(_resumo_dia(cartoes))
		dia += 1
		cartoes = _gerar_cartoes(dia)


func _marcar_dia_medio() -> void:
	for k in range(cartoes.size()):
		cartoes[k]["status"] = "feito"
		cartoes[k]["acertou"] = k != cartoes.size() - 1
	if not cartoes.is_empty():
		cartoes[0]["dicas"] = max(1, int(cartoes[0]["dicas"]))


var _ao_fechar_modal := Callable()


func _fechar_menu() -> void:
	camada_menu.visible = false
	for c in camada_menu.get_children():
		camada_menu.remove_child(c)
		c.queue_free()
	if _ao_fechar_modal.is_valid():
		var f := _ao_fechar_modal
		_ao_fechar_modal = Callable()
		f.call()


func _abrir_menu_apresentacao() -> void:
	if camada_menu.visible:
		_fechar_menu()
		return
	_iniciar_musica()
	camada_menu.visible = true
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.6)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	camada_menu.add_child(veu)
	var caixa := _painel(camada_menu, Vector2(380, 190), Vector2(520, 340), C_CARTAO)
	_rotulo(caixa, "Modo apresentação", Vector2(26, 22), 470, 26, C_DESTAQUE)
	_rotulo(caixa, "Pula etapas para caber nos 15 minutos. Os dias pulados ficam com resultado médio (todas menos uma certas).", Vector2(26, 64), 470, 18, C_FRACO)
	var ir := func(acao: Callable) -> void:
		_fechar_menu()
		for c in camada_dialogo.get_children():
			c.queue_free()
		camada_dialogo.visible = false
		acao.call()
	_botao(caixa, "Ir para o dia %d" % TOTAL_DIAS, Vector2(26, 130), Vector2(468, 52), func() -> void:
		ir.call(func() -> void:
			_reiniciar_intensivo()
			_preencher_dias_ate(TOTAL_DIAS)
			_tela_manha()), "principal")
	_botao(caixa, "Ir para a avaliação final", Vector2(26, 196), Vector2(468, 52), func() -> void:
		ir.call(func() -> void:
			_reiniciar_intensivo()
			_preencher_dias_ate(TOTAL_DIAS)
			_marcar_dia_medio()
			_avaliacao_final()))
	_botao(caixa, "Fechar", Vector2(26, 262), Vector2(468, 52), _fechar_menu)


# ---------------------------------------------------------------- teste automático
# Rodar: Godot --path jogo_godot -- --teste [--capturas=PASTA]
# Joga os 2 dias (escritório → quadro → computador) com todos os tipos de tarefa, confere o tutorial,
# a cobertura do quiz, o elevador, os 3 finais e a tecla P; termina com OK ou FALHAS.

var _falhas: Array = []
var _pasta_capturas := ""
var _teste_erros: RefCounted = null   # teste de erros (scripts/teste_erros.gd), só com -- --teste-erros


func _conferir(ok: bool, msg: String) -> void:
	if not ok:
		_falhas.append(msg)
		push_warning("FALHA: " + msg)


func _achar_botao(texto: String, raiz: Node = null) -> Button:
	if raiz == null:
		var b := _achar_botao(texto, camada_menu)
		if b == null:
			b = _achar_botao(texto, camada_dialogo)
		if b == null:
			b = _achar_botao(texto, tela)
		return b
	for c in raiz.get_children():
		if c is Button and c.text.begins_with(texto) and c.is_visible_in_tree() and not c.disabled and not c.is_queued_for_deletion():
			return c
		var r := _achar_botao(texto, c)
		if r != null:
			return r
	return null


func _achar_meta(chave: String, valor: Variant, raiz: Node) -> Button:
	for c in raiz.get_children():
		if c is Button and c.has_meta(chave) and (valor == null or c.get_meta(chave) == valor) and not c.is_queued_for_deletion():
			return c
		var r := _achar_meta(chave, valor, c)
		if r != null:
			return r
	return null


func _clicar(texto: String, espera: float = 0.25) -> void:
	var b := _achar_botao(texto)
	if b == null:
		_conferir(false, "botão não encontrado: " + texto + " (tela " + tela_atual + ")")
		return
	b.pressed.emit()
	await _esperar(espera)


func _clicar_meta(chave: String, valor: Variant, espera: float = 0.05) -> void:
	var b := _achar_meta(chave, valor, tela)
	if b == null:
		_conferir(false, "botão com %s=%s não encontrado (tela %s)" % [chave, str(valor), tela_atual])
		return
	b.pressed.emit()
	await _esperar(espera)


func _clicar_objeto(nome: String, espera: float = 0.6) -> void:
	var b := tela.find_child(nome, true, false) as Button
	if b == null:
		_conferir(false, "objeto não encontrado: " + nome + " (tela " + tela_atual + ")")
		return
	b.pressed.emit()
	await _esperar(espera)


func _continuar_dialogos() -> void:
	var limite := 10
	while camada_dialogo.visible and limite > 0:
		await _clicar("Continuar >", 0.2)
		limite -= 1


func _captura(nome: String) -> void:
	if _pasta_capturas == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_pasta_capturas.path_join(nome + ".png"))


## Do escritório (ou do quadro), abre o primeiro cartão pendente e espera a tarefa no computador.
func _abrir_primeiro() -> Dictionary:
	if tela_atual != "kanban":
		await _clicar_objeto("ObjKanban")
	var bt := _achar_meta("cartao_id", null, tela)
	if bt == null:
		_conferir(false, "nenhum cartão pendente no quadro")
		return {}
	bt.pressed.emit()
	await _esperar(0.6)
	await _continuar_dialogos()
	var c = cartao_ativo()
	return c if c != null else {}


## Passa pelo tutorial do Quadrinho (se estiver aberto) até o fim.
func _pular_tutorial() -> void:
	var limite := 20
	while limite > 0:
		limite -= 1
		var b := _achar_botao("Próximo ▶")
		if b == null:
			b = _achar_botao("Começar a tarefa")
		if b == null:
			b = _achar_botao("Pular ▶")
		if b == null:
			b = _achar_botao("Entendi")
		if b == null:
			return
		b.pressed.emit()
		await _esperar(0.05)


func _corrigir_sm_pela_interface(c: Dictionary) -> void:
	var st: Dictionary = c["progresso"]
	var certa: Array = c["params"]["trecho"]
	var limite := 40
	while st["seq"] != certa and limite > 0:
		limite -= 1
		var seq: Array = st["seq"]
		var i := 0
		while i < mini(seq.size(), certa.size()) and seq[i] == certa[i]:
			i += 1
		if seq.size() > certa.size():
			await _clicar_meta("slot_idx", i)
			await _clicar("Excluir quadro", 0.05)
		elif seq.size() < certa.size():
			await _clicar_meta("slot_idx", i - 1)
			await _clicar_meta("bib_idx", certa[i])
		else:
			var j := seq.find(certa[i], i)
			await _clicar_meta("slot_idx", j)
			for _k in range(j - i):
				await _clicar("◀ Mover", 0.03)
	_conferir(st["seq"] == certa, "não consegui corrigir a entrega pelas ferramentas")


func _fazer_cartao(c: Dictionary, acertar: bool) -> void:
	await _pular_tutorial()
	var p: Dictionary = c["params"]
	match c["tipo"]:
		"montar_sm":
			var ordem: Array = p["indices"].duplicate()
			if not acertar:
				await _clicar("Limpar", 0.1)
				var tmp = ordem[0]
				ordem[0] = ordem[1]
				ordem[1] = tmp
			for idx in ordem:
				if not c["progresso"]["seq"].has(idx):
					_achar_meta("quadro_idx", idx, tela).pressed.emit()
			await _clicar("Testar animação", 0.3)
			await _clicar("Parar", 0.1)
			_conferir(c["status"] != "feito", "Testar não deveria registrar a resposta (só o Confirmar)")
			await _clicar("Confirmar resposta", 0.4)
			var bconc := _achar_botao("Concluir tarefa")
			_conferir(bconc != null and bconc.is_visible_in_tree(), "depois de Testar, Parar e Confirmar o botão Concluir tarefa não apareceu")
			await _captura("05_stopmotion_certo" if acertar else "05b_stopmotion_erro")
		"ajustar_fps":
			var f: int = p["pedido"] if acertar else (6 if int(p["pedido"]) == 24 else 24)
			await _clicar("%d fps" % f, 0.3)
			await _captura("09_fps")
			if p.get("referencia", false):
				_conferir(tela.find_child("Referencia", true, false) != null, "no nível normal o Ajustar FPS devia mostrar a bola de referência")
			await _clicar("Confirmar resposta", 0.3)
		"revisar_sm":
			await _captura("06_corrigir_sm")
			var slot_lupa := _achar_meta("slot_idx", 3, tela)
			if slot_lupa != null:
				slot_lupa.mouse_entered.emit()
				await _esperar(0.1)
				_conferir(tela.find_child("Lupa", true, false) != null, "a lupa não apareceu ao passar o mouse no quadro")
				await _captura("06c_lupa_papel_vegetal")
				slot_lupa.mouse_exited.emit()
			if acertar:
				await _corrigir_sm_pela_interface(c)
			elif p["certa"] == "aprovado":
				await _clicar_meta("slot_idx", 3)
				await _clicar("Excluir quadro", 0.05)
			await _captura("06b_corrigido_sm")
			await _clicar("APROVAR", 0.5)
			await _captura("07_carimbo")
		"revisar_fps":
			var regra: int = p["regra"]
			var alvo: int = regra if acertar else (6 if regra != 6 else 24)
			if int(c["progresso"]["fps"]) != alvo:
				await _clicar("Reexportar em %d fps" % alvo, 0.3)
			await _captura("07b_corrigir_fps")
			await _clicar("APROVAR", 0.5)
		"orcamento":
			var itens: Array = p["itens"]
			for k in range(itens.size()):
				var it: Dictionary = itens[k]
				var v: String = it["certa"]
				if not acertar:
					v = it["opcoes"].filter(func(o): return o != it["certa"])[0]
				await _clicar_meta("opcao", v)
				if k == 0:
					await _captura("28_orcamento")
				await _clicar("Confirmar", 0.1)
				if k + 1 < itens.size():
					await _clicar("Próximo pedido >", 0.1)
		"celuloide":
			var certas := _camadas_certas()
			var st: Dictionary = c["progresso"]
			await _captura("29_celuloide")
			for r in range(5):
				for campo in ["c", "p"]:
					var precisa: bool = certas[r][campo]
					if not acertar and r == 0 and campo == "p":
						precisa = true
					if st["camadas"][r][campo] != precisa:
						await _clicar_meta("cel", "%d:%s" % [r, campo])
			await _clicar("Testar", 0.2)
			await _clicar("APROVAR", 0.4)
			await _captura("30_celuloide_aprovado")
		"keyframe":
			var pedidos: Array = p["pedidos"]
			for k in range(pedidos.size()):
				var certo: Dictionary = pedidos[k]["certo"]
				for g in ["k1", "k9"]:
					var b := _achar_meta("pose", int(certo[g]), tela)
					for x in tela.find_children("*", "Button", true, false):
						if x.has_meta("grupo") and x.get_meta("grupo") == g and int(x.get_meta("pose")) == int(certo[g]):
							b = x
					b.pressed.emit()
					await _esperar(0.05)
				var curva: String = certo["curva"]
				if not acertar:
					curva = "reta" if curva == "suave" else "suave"
				await _clicar_meta("curva", curva)
				var testar_ligado := false
				for x in tela.find_children("*", "Button", true, false):
					if (x as Button).text == "Testar" and not (x as Button).disabled:
						testar_ligado = true
				_conferir(not testar_ligado and _achar_botao("Testar") == null, "Testar devia ficar desligado antes de gerar os intermediários")
				await _clicar("Gerar intermediários", 0.3)
				if k == 0:
					await _captura("31_quadros_chave")
					await _clicar("Parar", 0.1)
					var cena_k: Node = tela.find_child("Cena", true, false)
					_conferir(cena_k != null and cena_k.timer.is_stopped(), "o botão Parar não parou a animação dos quadros-chave")
				elif int(pedidos[k].get("quadros", 9)) > 9:
					await _esperar(2.6)
					var cena_m: Node = tela.find_child("Cena", true, false)
					_conferir(cena_m != null and cena_m.terminou(), "o morph devia tocar uma vez e parar no quadro final")
					await _captura("31b_morph_fim")
				await _clicar("APROVAR", 0.3)
				if k + 1 < pedidos.size():
					await _clicar("Próximo pedido >", 0.2)
		_:
			var dados: Array = Dados.PEDIDOS[p["lista"]]
			var itens2: Array = p["itens"]
			for k in range(itens2.size()):
				var d: Dictionary = dados[itens2[k]]
				if d.get("tipo", "") == "ordem":
					var etapas: Array = d["etapas"].duplicate()
					if not acertar:
						etapas.reverse()
					# escolher a primeira e tirar de novo (clique duplo desmarca)
					await _clicar_meta("etapa", etapas[0])
					await _clicar_meta("etapa", etapas[0])
					_conferir(c["progresso"]["ordem"].is_empty(), "clicar de novo numa etapa não a tirou da ordem")
					for e in etapas:
						await _clicar_meta("etapa", e)
					await _captura("35_pedidos_ordem")
					await _clicar("Confirmar resposta", 0.2)
					await _captura("35b_pedidos_ordem_resposta")
				else:
					var v2: String = d["certa"]
					if not acertar:
						v2 = d["opcoes"][1]
					if k == 0:
						await _captura("32_pedidos_" + str(p["lista"]))
					await _clicar_meta("carimbo", v2)
					_conferir(c["progresso"]["res"].size() == k, "o carimbo foi enviado sem confirmar")
					await _clicar("Confirmar resposta", 0.2)
					if k == 0:
						await _captura("32b_pedidos_resposta_" + str(p["lista"]))
				if k + 1 < itens2.size():
					await _clicar("Próximo pedido >", 0.1)
	if acertar:
		_conferir(c["acertou"] == true, "cartão %s deveria estar certo" % c["tipo"])
		_conferir(tela.find_child("Selo", true, false) != null, "selo não apareceu ao acertar (%s)" % c["tipo"])
	else:
		_conferir(c["acertou"] == false, "cartão %s deveria estar errado" % c["tipo"])
	await _clicar("Concluir tarefa", 0.3)
	_conferir(camada_dialogo.visible, "o Quadrinho não contou o Você sabia? (%s)" % c["tipo"])
	await _continuar_dialogos()
	await _esperar(0.5)
	_conferir(tela_atual == "escritorio", "concluir não voltou ao escritório (%s)" % c["tipo"])


## Toda pergunta do quiz tem de ser ensinada em algum lugar do jogo (Dados.QUIZ_FONTES).
func _conferir_cobertura() -> void:
	var tipos_nos_dias: Array = []
	for d in Dados.DIAS_GODOT:
		for t in d["cartoes"]:
			if t == "revisao":
				tipos_nos_dias.append_array(["revisar_sm", "revisar_fps"])
			else:
				tipos_nos_dias.append(t)
	_conferir(Dados.QUIZ_FONTES.size() == Dados.QUIZ.size(), "QUIZ_FONTES não tem uma fonte por pergunta")
	for k in range(Dados.QUIZ_FONTES.size()):
		var f: String = Dados.QUIZ_FONTES[k]
		if f.begins_with("fala:"):
			_conferir(Dados.FALAS.has(f.substr(5)), "pergunta %d: fala %s não existe" % [k + 1, f])
		else:
			_conferir(tipos_nos_dias.has(f), "pergunta %d: a tarefa %s não aparece em nenhum dia" % [k + 1, f])
			_conferir(Dados.AJUDA_POR_CARTAO.has(f) and Dados.TUTORIAL.has(f) and Dados.VOCE_SABIA.has(f), "tarefa %s sem manual, tutorial ou Você sabia?" % f)


func _rodar_teste() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas="):
			_pasta_capturas = a.substr(11)
			DirAccess.make_dir_recursive_absolute(_pasta_capturas)
	_conferir_cobertura()
	_apagar_save()
	_tela_titulo()
	await _esperar(0.5)
	await _captura("01_titulo")
	_conferir(_achar_botao("Continuar") == null, "sem save não deveria aparecer Continuar")
	# Seletor de dificuldade: Normal → Difícil → Fácil → Normal.
	var bt_dif := _achar_botao("Dificuldade")
	_conferir(bt_dif != null and bt_dif.text == "Dificuldade: Normal", "a tela inicial devia mostrar Dificuldade: Normal")
	if bt_dif != null:
		bt_dif.pressed.emit()
		_conferir(dificuldade == 1 and bt_dif.text == "Dificuldade: Difícil", "o seletor de dificuldade não passou para Difícil")
		bt_dif.pressed.emit()
		bt_dif.pressed.emit()
		_conferir(dificuldade == 0, "o seletor de dificuldade não voltou para Normal")
	_conferir(_params_pedidos("tecnicas", "facil")["itens"].size() == 3 and _params_orcamento("dificil")["itens"].size() == 5 and _params_keyframe("facil")["pedidos"].size() == 1, "os níveis fácil/difícil não mudaram a quantidade de itens")
	await _clicar("Novo jogo", 0.6)
	await _captura("02_dialogo_gerente")
	await _continuar_dialogos()
	await _esperar(0.3)
	await _captura("03b_escritorio")
	_conferir(tela_atual == "escritorio", "depois da chegada deveria abrir o escritório")
	_conferir(dia == 1 and cartoes.size() == 4, "dia 1 deveria ter 4 cartões")
	var tipos1: Array = cartoes.map(func(c): return c["tipo"])
	_conferir(tipos1 == Dados.DIAS_GODOT[0]["cartoes"], "dia 1 com cartões diferentes da tabela: " + str(tipos1))
	_conferir(tela.find_child("ObjTV", true, false) == null and tela.find_child("ObjElevador", true, false) != null, "escritório deveria ter o elevador clicável e não ter TV")
	var obj_e: Node = tela.find_child("ObjElevador", true, false)
	_conferir(obj_e._has_point(Vector2(200, 300)) and not obj_e._has_point(Vector2(200, 600)), "o elevador deveria ser clicável só acima da mesa")
	var obj_q: Node = tela.find_child("ObjKanban", true, false)
	_conferir(obj_q != null and obj_q._has_point(Vector2(640, 150)) and not obj_q._has_point(Vector2(640, 600)), "o quadro deveria ser clicável só em cima do desenho")
	obj_q.mouse_entered.emit()
	_conferir(obj_q.find_child("Contorno", true, false).visible, "o contorno branco não apareceu ao passar o mouse")
	obj_q.mouse_exited.emit()
	_conferir(tela.find_child("PainelQuadrinho", true, false) == null, "o Quadrinho aparece fora do computador")
	await _clicar_objeto("ObjKanban")
	await _captura("03_mesa")
	var lote_mesa := tela.find_child("BarraLote", true, false)
	_conferir(lote_mesa != null and lote_mesa.get_child_count() == 4, "barra de lote do quadro não tem 4 bolinhas")

	# Primeira tarefa: Quadrinho se apresenta no PC, tutorial pede o Manual e acompanha.
	var c := await _abrir_primeiro()
	_conferir(c.get("tipo", "") == "montar_sm" and c.get("status", "") == "fazendo", "primeiro cartão deveria ser Montar stop motion, em Fazendo")
	_conferir(pc_visto, "o Quadrinho não se apresentou na primeira vez no computador")
	await _esperar(0.2)
	# Primeira vez: modal com o exemplo passo a passo; depois o Quadrinho mostra cada parte da tela.
	_conferir(int(c.get("tut", -1)) == 0 and camada_menu.find_child("ModalExemplo", true, false) != null, "na primeira vez da tarefa devia abrir o modal com o exemplo passo a passo")
	await _captura("04_tutorial_exemplo")
	await _clicar("Próximo ▶", 0.1)
	await _captura("04c_tutorial_exemplo_passo2")
	var lim_modal := 10
	while _achar_botao("Próximo ▶", camada_menu) != null and lim_modal > 0:
		lim_modal -= 1
		await _clicar("Próximo ▶", 0.05)
	await _clicar("Começar a tarefa", 0.3)
	_conferir(not camada_menu.visible and int(c.get("tut", -1)) == 1 and tela.find_child("Destaque", true, false) != null, "o modal do exemplo não fechou ou o tutorial não seguiu")
	await _captura("04b_tutorial_passo")
	await _clicar_objeto("BotaoManual", 0.3)
	await _captura("10_dica_manual")
	_conferir(tela_atual == "manual" and pagina == int(Dados.AJUDA_POR_CARTAO[c["tipo"]]), "manual abriu no tópico errado")
	_conferir(tela.find_children("*", "Label", true, false).any(func(l): return l.text == "PASSO A PASSO DE UM EXEMPLO"), "o Manual não mostra o passo a passo do exemplo")
	await _clicar("◀ Voltar ao programa", 0.4)
	_conferir(int(c.get("tut", -1)) >= 1 and not camada_menu.visible, "voltar do Manual não devia abrir o modal de novo")

	# Sair no meio: o cartão fica em "Fazendo" com o progresso guardado.
	_achar_meta("quadro_idx", c["params"]["indices"][0], tela).pressed.emit()
	await _esperar(0.1)
	var progresso_antes := JSON.stringify(c.get("progresso", {}))
	await _clicar("◀ Área de trabalho", 0.3)
	await _clicar("◀ Sair do computador", 0.6)
	_conferir(tela_atual == "escritorio" and c["status"] == "fazendo", "sair no meio deveria manter o cartão em Fazendo")
	await _clicar_objeto("ObjComputador")
	await _captura("26_computador")
	_conferir(tela_atual == "computador", "computador não abriu")
	await _clicar("▶ ", 0.4)
	_conferir(cartao_ativo() != null and cartao_ativo()["id"] == c["id"], "não retomou a tarefa pelo computador")
	_conferir(JSON.stringify(c.get("progresso", {})) == progresso_antes, "o progresso da tarefa não foi guardado")
	await _fazer_cartao(c, true)
	await _captura("08_escritorio_andamento")

	# Save automático: sair para o menu, ver o modal do Novo jogo, cancelar e continuar de onde parou.
	var antes := JSON.stringify(cartoes.map(func(x): return [x["tipo"], x["status"], x["acertou"]]))
	await _clicar("◀ Menu inicial", 0.3)
	_conferir(_tem_save(), "o jogo não salvou ao voltar para o menu")
	await _clicar("Novo jogo", 0.3)
	await _captura("34_modal_novo_jogo")
	_conferir(camada_menu.find_child("ModalNovoJogo", true, false) != null, "Novo jogo com save não perguntou antes de apagar")
	await _clicar("Cancelar", 0.2)
	_conferir(_tem_save() and not camada_menu.visible, "Cancelar deveria fechar o aviso e manter o save")
	await _clicar("Continuar", 0.6)
	_conferir(tela_atual == "escritorio" and dia == 1, "Continuar não voltou ao escritório do dia 1")
	_conferir(JSON.stringify(cartoes.map(func(x): return [x["tipo"], x["status"], x["acertou"]])) == antes, "Continuar não recuperou os cartões")
	c = await _abrir_primeiro()
	await _fazer_cartao(c, true)
	c = await _abrir_primeiro()
	await _fazer_cartao(c, true)
	c = await _abrir_primeiro()
	_conferir(c.get("tipo", "") == "orcamento", "quarto cartão do dia 1 deveria ser o orçamento")
	await _fazer_cartao(c, false)
	_conferir(cartoes.filter(func(x): return x["acertou"] == true).size() == 3, "dia 1 deveria ter 3 acertos")

	# Seta "Finalizar o dia" → painel do elevador.
	await _clicar_objeto("ObjElevador", 0.6)
	await _captura("27_elevador")
	_conferir(tela_atual == "elevador", "o elevador do escritório não abriu o painel")
	await _clicar_objeto("Andar3", 0.2)
	_conferir(tela_atual == "elevador", "andar trancado não deveria sair do elevador")
	await _clicar_objeto("AndarT", 1.4)
	await _captura("11_fim_do_dia")
	_conferir(tela_atual == "fim_dia", "o térreo não encerrou o dia")
	_conferir(tela.find_child("MetaQualidade", true, false) != null, "barra de meta não apareceu no fim do dia")
	await _clicar("Ir para o dia 2", 1.0)
	await _esperar(1.0)
	await _captura("12_manha_gerente")
	_conferir(historico[0]["tema_mais_errado"] == Dados.CARTOES["orcamento"]["tema"], "tema do retorno da gerente errado: " + str(historico[0]["tema_mais_errado"]))
	_conferir(_falas_manha()[0]["texto"].contains("3 de 4"), "retorno da gerente não diz 3 de 4")
	await _continuar_dialogos()
	_conferir(dia == 2 and historico.size() == 1 and int(historico[0]["acertos"]) == 3, "histórico do dia 1 errado")
	_conferir(cartoes.size() == 4 and ["revisar_sm", "revisar_fps"].has(cartoes[0]["tipo"]), "dia 2 deveria começar com uma revisão")
	await _captura("24_escritorio_dia2")
	# Dia 2: 4 tarefas + Avaliação final = 5 post-its em "A fazer": a coluna rola e não passa da divisória.
	await _clicar_objeto("ObjKanban")
	var col0 := tela.find_child("Coluna0", true, false) as ScrollContainer
	_conferir(col0 != null and col0.size.y <= KANBAN_ALTURA + 0.5, "coluna A fazer sem rolagem no dia 2")
	await _captura("36_quadro_dia2_rolagem")

	for _k in range(4):
		c = await _abrir_primeiro()
		await _fazer_cartao(c, true)
	await _clicar_objeto("ObjKanban")
	_conferir(tela.find_child("CartaoAvaliacao", true, false) != null, "cartão da avaliação final não liberou")
	await _captura("25_mesa_avaliacao")
	await _clicar("◀ Voltar ao escritório", 0.6)
	await _clicar_objeto("ObjElevador", 0.6)
	await _clicar_objeto("AndarT", 1.4)
	await _continuar_dialogos()
	await _captura("12_quiz")
	_conferir(tela_atual == "quiz", "o térreo do último dia não levou à avaliação final")
	var lote_quiz := tela.find_child("BarraLote", true, false)
	_conferir(lote_quiz != null and lote_quiz.get_child_count() == 10, "barra de lote da avaliação não tem 10 bolinhas")
	for i in range(10):
		var q: Dictionary = quiz["lista"][quiz["i"]]
		await _clicar(q["certa"], 0.1)
		await _clicar("Confirmar resposta", 0.15)
		if i == 0:
			await _captura("13_quiz_feedback")
			_conferir(tela.find_child("Explica", true, false) != null, "o quiz não mostrou a explicação depois da resposta")
		var b := _achar_botao("Próxima pergunta >")
		if b == null:
			b = _achar_botao("Ver resultado")
		if b == null:
			_conferir(false, "quiz sem botão de próxima pergunta (pergunta %d)" % (i + 1))
			break
		b.pressed.emit()
		await _esperar(0.15)
	await _esperar(0.5)
	await _captura("14_resultado")
	_conferir(final_info.get("pct", -1) == 100 and final_info.get("posicao", 0) == 1 and final_info["ranking"].size() == 4, "100% deveria dar 1º de 4")
	await _clicar("Ver resultado >", 0.4)
	await _captura("20_final_contratado")
	_conferir(_achar_botao("Jogar de novo") != null, "final contratado sem botões certos")

	for caso in [[75, 2, "Jogar de novo"], [60, 3, "Refazer a avaliação final"], [30, 4, "Refazer a avaliação final"]]:
		_calcular_resultado(caso[0], caso[0] / 10, 10)
		_conferir(final_info["posicao"] == caso[1], "nota %d deveria dar %dº, deu %dº" % [caso[0], caso[1], final_info["posicao"]])
		await _clicar("Ver resultado >", 0.4)
		_conferir(_achar_botao(caso[2]) != null, "final da posição %d sem o botão %s" % [caso[1], caso[2]])
		if caso[1] == 3:
			await _captura("21_final_espera")
		if caso[1] == 4:
			await _captura("22_final_nao_foi")
	await _clicar("Refazer a avaliação final", 0.3)
	_conferir(tela_atual == "quiz", "refazer a avaliação não abriu o quiz")
	# Resposta errada: faixa "Você errou." e a certa marcada em verde.
	var qe: Dictionary = quiz["lista"][quiz["i"]]
	await _clicar(qe["erradas"][0], 0.1)
	await _clicar("Confirmar resposta", 0.15)
	_conferir(tela.find_child("Veredito", true, false) != null, "quiz sem a faixa de resultado")
	await _captura("13b_quiz_erro")

	# Atalho de apresentação (simula a tecla P).
	var ev := InputEventKey.new()
	ev.keycode = KEY_P
	ev.pressed = true
	Input.parse_input_event(ev)
	await _esperar(0.3)
	await _captura("23_menu_apresentacao")
	_conferir(camada_menu.visible, "tecla P não abriu o menu")
	await _clicar("Ir para o dia 2", 1.0)
	_conferir(dia == 2 and historico.size() == 1, "atalho dia 2 não funcionou")
	await _continuar_dialogos()
	_conferir(tela_atual == "escritorio", "depois do atalho não voltou ao escritório")
	_abrir_menu_apresentacao()
	await _clicar("Ir para a avaliação final", 0.6)
	await _continuar_dialogos()
	_conferir(tela_atual == "quiz", "atalho avaliação não abriu o quiz")

	# Manual com exemplos, Bastidores, créditos.
	_tela_escritorio()
	await _esperar(0.2)
	await _clicar_objeto("ObjComputador")
	await _continuar_dialogos()
	await _clicar_objeto("AppManual", 0.3)
	await _continuar_dialogos()
	await _captura("15_manual")
	_conferir(tela_atual == "manual", "manual não abriu pelo computador")
	for k in [5, 6, 7]:
		await _clicar(Dados.AJUDA[k]["titulo"], 0.3)
		await _captura("16_manual_%s" % str(Dados.AJUDA[k]["exemplo"]))
	await _clicar("Ler a teoria", 0.2)
	_conferir(pagina == Dados.AJUDA.size() + 4, "o botão de teoria não abriu a página 5")
	await _clicar("3. Animação", 0.2)
	await _captura("16_manual_p3")
	await _clicar("◀ Área de trabalho", 0.3)
	await _clicar_objeto("AppBastidores", 0.3)
	await _captura("17_bastidores")
	_conferir(tela_atual == "bastidores", "Bastidores não abriu")
	await _clicar("◀ Área de trabalho", 0.3)
	await _clicar_objeto("AppProjetor", 0.3)
	await _clicar("Tocar a 12 qps", 0.5)
	await _captura("33_projetor")
	_conferir(tela_atual == "projecao" and tela.find_child("PlayerCompleto", true, false) != null, "Projetor não abriu o stop motion completo")
	await _clicar("◀ Área de trabalho", 0.3)
	await _clicar("◀ Sair do computador", 0.6)
	await _clicar("◀ Menu inicial", 0.2)
	await _clicar("Créditos", 0.3)
	await _captura("19_creditos")
	_conferir(tela.find_child("Calendario", true, false) == null, "calendário aparecendo nos créditos")

	await _esperar(0.5)
	# Toda fala com áudio no texto precisa ter o arquivo (senão o jogador vê texto sem voz).
	var falas_previstas: Array = VOZ_POR_INICIO.values() + VOZES_RESULTADO
	for k in Dados.FALAS.keys():
		if str(Dados.FALAS[k]["audio"]) != "" and not falas_previstas.has(Dados.FALAS[k]["audio"]):
			falas_previstas.append(Dados.FALAS[k]["audio"])
	var falas_ok: Array = falas_previstas.filter(func(n) -> bool: return _audio(str(n)) != null)
	if not falas_ok.is_empty():
		_conferir(falas_ok.size() == falas_previstas.size(), "falas sem arquivo de áudio: " + str(falas_previstas.filter(func(n) -> bool: return _audio(str(n)) == null)))
	print("MIDIAS: quadros=%s robo=%s gerente=%s logo=%s musica=%s efeitos=%s falas=%d de %d video=%s" % [
		"provisorios" if quadros_provisorios else "reais (%d)" % quadros.size(),
		"provisorio" if _e_provisorio("res://assets/img/robo") else "real",
		"provisorio" if _e_provisorio("res://assets/img/gerente") else "real",
		"texto" if _e_provisorio("res://assets/img/logo") else "real",
		"tocando" if musica.playing else "sem trilha",
		"%d de 5" % ["sfx_carimbo", "sfx_clique", "sfx_acerto", "sfx_erro", "sfx_digitando"].filter(func(n: String) -> bool: return _audio(n) != null).size(),
		falas_ok.size(), falas_previstas.size(),
		"sim" if ResourceLoader.exists("res://assets/video/bastidores.ogv") else "nao"])
	print("FALHAS: ", JSON.stringify(_falhas))
	if _falhas.is_empty():
		print("OK: jogo Godot testado de ponta a ponta")
	get_tree().quit(0 if _falhas.is_empty() else 1)
