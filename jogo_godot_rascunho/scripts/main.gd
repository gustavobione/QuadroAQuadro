extends Control
## Quadro a Quadro: demo educativa sobre Animação para Sistemas Multimídia.
## Todas as telas são montadas por código. As mídias ficam em res://assets
## e, enquanto não existirem, o jogo mostra versões provisórias.

const Dados = preload("res://scripts/dados.gd")
const MidiSynth = preload("res://scripts/midi_synth.gd")

const W := 1280.0
const H := 720.0
const IMG := "res://assets/img/"
const COR_FUNDO := Color("1e2433")
const COR_CARTAO := Color("2d3650")
const COR_CARTAO_CLARO := Color("3a4566")
const COR_DESTAQUE := Color("ff8a3d")
const COR_OK := Color("2fbf71")
const COR_ERRO := Color("e5484d")
const COR_TEXTO := Color("f4f4f4")
const COR_TEXTO_FRACO := Color("aab3cc")

var fundo_cor: ColorRect
var fundo: TextureRect
var tela: Control
var camada_dialogo: Control
var musica: AudioStreamPlayer
var voz: AudioStreamPlayer
var sfx: AudioStreamPlayer
var _thread_midi: Thread = null
var musica_ligada := true

var quadros: Array = []
var feito := {"stopmotion": false, "fps": false}
var avaliacao_anunciada := false
var manual_visto := false
var pagina_manual := 0

var quiz_lista: Array = []
var quiz_i := 0
var quiz_acertos := 0


func _ready() -> void:
	randomize()
	fundo_cor = ColorRect.new()
	fundo_cor.color = COR_FUNDO
	fundo_cor.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo_cor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo_cor)

	fundo = TextureRect.new()
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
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

	musica = AudioStreamPlayer.new()
	musica.volume_db = -8.0
	add_child(musica)
	voz = AudioStreamPlayer.new()
	add_child(voz)
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -2.0
	add_child(sfx)

	_carregar_quadros()
	_iniciar_musica()
	_tela_titulo()


func _process(_delta: float) -> void:
	if _thread_midi != null and _thread_midi.is_started() and not _thread_midi.is_alive():
		var dados_audio: PackedByteArray = _thread_midi.wait_to_finish()
		_thread_midi = null
		_tocar_musica(dados_audio)


func _exit_tree() -> void:
	if _thread_midi != null and _thread_midi.is_started():
		_thread_midi.wait_to_finish()


# ---------------------------------------------------------------- mídias

func _tex(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		return load(caminho) as Texture2D
	return null


func _audio(nome: String) -> AudioStream:
	for ext in [".wav", ".ogg", ".mp3"]:
		var caminho: String = "res://assets/audio/" + nome + ext
		if ResourceLoader.exists(caminho):
			return load(caminho) as AudioStream
	return null


func _tocar_voz(nome: String) -> void:
	voz.stop()
	if nome == "":
		return
	var s: AudioStream = _audio(nome)
	if s != null:
		voz.stream = s
		voz.play()


func _sfx(nome: String) -> void:
	var s: AudioStream = _audio(nome)
	if s != null:
		sfx.stream = s
		sfx.play()


func _iniciar_musica() -> void:
	var caminho := "res://assets/music/trilha.mid"
	if not FileAccess.file_exists(caminho):
		return
	_thread_midi = Thread.new()
	_thread_midi.start(_renderizar_musica.bind(caminho))


func _renderizar_musica(caminho: String) -> PackedByteArray:
	return MidiSynth.renderizar_arquivo(caminho)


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
	for n in range(1, 13):
		var base: String = "res://assets/stopmotion/quadro_%02d" % n
		var t: Texture2D = null
		for ext in [".jpg", ".png", ".jpeg"]:
			var caminho: String = base + ext
			if ResourceLoader.exists(caminho):
				t = load(caminho) as Texture2D
				break
		if t == null:
			break
		quadros.append(t)
	if quadros.size() < 4:
		quadros = _quadros_provisorios(12)


func _quadros_provisorios(qtd: int) -> Array:
	var lista: Array = []
	for k in range(qtd):
		var img := Image.create_empty(320, 180, false, Image.FORMAT_RGBA8)
		img.fill(Color("2b3a55"))
		img.fill_rect(Rect2i(0, 150, 320, 30), Color("4a5a7a"))
		var x: int = 10 + int(280.0 * k / float(qtd - 1))
		var y: int = 120 - int(90.0 * sin(PI * k / float(qtd - 1)))
		img.fill_rect(Rect2i(x, y, 28, 28), COR_DESTAQUE)
		lista.append(ImageTexture.create_from_image(img))
	return lista


# ---------------------------------------------------------------- blocos de interface

func _estilo(cor: Color, raio: int = 16, borda: Color = Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor
	sb.set_corner_radius_all(raio)
	if borda.a > 0.0:
		sb.border_color = borda
		sb.set_border_width_all(3)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _painel(pos: Vector2, tam: Vector2, cor: Color, raio: int = 16) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = tam
	p.add_theme_stylebox_override("panel", _estilo(cor, raio))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _rotulo(texto: String, fonte: int, cor: Color = COR_TEXTO) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", fonte)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _rotulo_em(pai: Control, texto: String, pos: Vector2, largura: float, fonte: int, cor: Color = COR_TEXTO, centro: bool = false) -> Label:
	var l := _rotulo(texto, fonte, cor)
	l.position = pos
	l.size = Vector2(largura, 0)
	l.custom_minimum_size = Vector2(largura, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if centro:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pai.add_child(l)
	return l


func _botao(texto: String, pos: Vector2, tam: Vector2, acao: Callable, cor: Color = COR_CARTAO_CLARO) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = pos
	b.size = tam
	b.pivot_offset = tam / 2.0
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", COR_TEXTO)
	b.add_theme_color_override("font_hover_color", COR_TEXTO)
	b.add_theme_color_override("font_disabled_color", COR_TEXTO)
	b.add_theme_stylebox_override("normal", _estilo(cor, 12))
	b.add_theme_stylebox_override("hover", _estilo(cor.lightened(0.15), 12, COR_DESTAQUE))
	b.add_theme_stylebox_override("pressed", _estilo(cor.darkened(0.15), 12))
	b.add_theme_stylebox_override("disabled", _estilo(cor.darkened(0.3), 12))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func() -> void: _sfx("sfx_clique"))
	b.pressed.connect(acao)
	b.mouse_entered.connect(func() -> void: _crescer(b, 1.05))
	b.mouse_exited.connect(func() -> void: _crescer(b, 1.0))
	return b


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


## Mostra a imagem se ela existir; senão, um quadro provisório com o nome.
func _imagem(caminho: String, tam: Vector2, legenda: String) -> Control:
	var t: Texture2D = _tex(caminho)
	if t != null:
		var tr := TextureRect.new()
		tr.texture = t
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.size = tam
		tr.pivot_offset = tam / 2.0
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return tr
	var p := _painel(Vector2.ZERO, tam, COR_CARTAO_CLARO)
	p.pivot_offset = tam / 2.0
	var l := _rotulo("[" + legenda + "]", 18, COR_TEXTO_FRACO)
	l.size = tam
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p.add_child(l)
	return p


func _nova_tela() -> void:
	for c in tela.get_children():
		c.queue_free()
	voz.stop()


func _usar_fundo(com_imagem: bool = true) -> void:
	var t: Texture2D = _tex(IMG + "fundo_mesa.png") if com_imagem else null
	fundo.texture = t
	fundo.visible = t != null


func _titulo_tela(texto: String) -> void:
	var faixa := _painel(Vector2(0, 0), Vector2(W, 64), Color(0, 0, 0, 0.55), 0)
	tela.add_child(faixa)
	_rotulo_em(faixa, texto, Vector2(24, 14), W - 48, 28, COR_TEXTO)


func _botao_voltar_mesa(pos: Vector2 = Vector2(W - 250, H - 70)) -> void:
	tela.add_child(_botao("Voltar à mesa", pos, Vector2(220, 50), _tela_mesa))


func _botao_musica(pos: Vector2) -> void:
	var b := _botao("Música: " + ("ligada" if musica_ligada else "desligada"), pos, Vector2(220, 44), func() -> void: pass)
	var alternar := func() -> void:
		musica_ligada = not musica_ligada
		musica.stream_paused = not musica_ligada
		b.text = "Música: " + ("ligada" if musica_ligada else "desligada")
	b.pressed.connect(alternar)
	tela.add_child(b)


# ---------------------------------------------------------------- diálogos

func _fala(chave: String) -> Dictionary:
	return Dados.FALAS[chave]


func _dizer(falas: Array, ao_fim: Callable) -> void:
	_dizer_passo(falas, 0, ao_fim)


func _dizer_passo(falas: Array, i: int, ao_fim: Callable) -> void:
	for c in camada_dialogo.get_children():
		c.queue_free()
	if i >= falas.size():
		camada_dialogo.visible = false
		voz.stop()
		if ao_fim.is_valid():
			ao_fim.call()
		return
	camada_dialogo.visible = true
	var f: Dictionary = falas[i]
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.5)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_STOP
	camada_dialogo.add_child(veu)

	var quem: String = f["quem"]
	var retrato := _imagem(IMG + str(f["retrato"]) + ".png", Vector2(300, 400), quem)
	retrato.position = Vector2(60, H - 480)
	camada_dialogo.add_child(retrato)
	_flutuar(retrato)

	var caixa := _painel(Vector2(380, H - 260), Vector2(860, 220), COR_CARTAO)
	camada_dialogo.add_child(caixa)
	_rotulo_em(caixa, quem, Vector2(24, 14), 600, 24, COR_DESTAQUE)
	var texto: String = f["texto"]
	var lbl := _rotulo_em(caixa, texto, Vector2(24, 54), 812, 22, COR_TEXTO)
	lbl.visible_ratio = 0.0
	var tw := lbl.create_tween()
	tw.tween_property(lbl, "visible_ratio", 1.0, clampf(texto.length() * 0.03, 0.4, 3.0))
	var prox := i + 1
	var continuar := func() -> void: _dizer_passo(falas, prox, ao_fim)
	caixa.add_child(_botao("Continuar >", Vector2(640, 160), Vector2(200, 44), continuar, COR_DESTAQUE.darkened(0.2)))
	_tocar_voz(str(f.get("audio", "")))


## Balão do robô dentro de uma tela (não bloqueia o jogo).
func _balao_robo(pai: Control, pos: Vector2, largura: float) -> Dictionary:
	var caixa := _painel(pos, Vector2(largura, 150), COR_CARTAO)
	pai.add_child(caixa)
	var foto := Control.new()
	foto.position = Vector2(8, 8)
	foto.size = Vector2(100, 134)
	caixa.add_child(foto)
	_rotulo_em(caixa, Dados.ROBO, Vector2(120, 8), largura - 132, 18, COR_DESTAQUE)
	var lbl := _rotulo_em(caixa, "", Vector2(120, 36), largura - 132, 18, COR_TEXTO)
	var balao := {"foto": foto, "texto": lbl}
	_robo_falar(balao, "Estou de olho. Quer dizer, de sensor.", "robo_normal", "")
	return balao


func _robo_falar(balao: Dictionary, texto: String, expressao: String, audio: String) -> void:
	var foto: Control = balao["foto"]
	for c in foto.get_children():
		c.queue_free()
	foto.add_child(_imagem(IMG + expressao + ".png", Vector2(100, 134), "robô"))
	var lbl: Label = balao["texto"]
	lbl.text = texto
	lbl.visible_ratio = 0.0
	var tw := lbl.create_tween()
	tw.tween_property(lbl, "visible_ratio", 1.0, clampf(texto.length() * 0.025, 0.3, 2.0))
	_tocar_voz(audio)


# ---------------------------------------------------------------- tela de título

func _tela_titulo() -> void:
	_nova_tela()
	_usar_fundo()
	var veu := ColorRect.new()
	veu.color = Color(0, 0, 0, 0.35)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.add_child(veu)

	var logo := _imagem(IMG + "logo.png", Vector2(900, 300), "QUADRO A QUADRO")
	if logo is Panel:
		logo.queue_free()
		var l := _rotulo_em(tela, "QUADRO A QUADRO", Vector2(0, 130), W, 84, COR_DESTAQUE, true)
		l.pivot_offset = Vector2(W / 2.0, 50)
		_pulsar(l)
	else:
		logo.position = Vector2((W - 900) / 2.0, 40)
		tela.add_child(logo)
		_pulsar(logo)
	_rotulo_em(tela, "Semana de treinamento: uma demo sobre animação", Vector2(0, 345), W, 26, COR_TEXTO, true)

	# Flipbook no canto: o stop motion tocando sem parar.
	var flip := _player_quadros(Vector2(W - 330, H - 220), Vector2(300, 180), range(quadros.size()), 8.0)
	tela.add_child(flip)

	tela.add_child(_botao("Começar", Vector2(W / 2.0 - 130, 420), Vector2(260, 60), _iniciar_jogo, COR_DESTAQUE.darkened(0.2)))
	tela.add_child(_botao("Créditos", Vector2(W / 2.0 - 130, 495), Vector2(260, 50), _tela_creditos))
	tela.add_child(_botao("Sair", Vector2(W / 2.0 - 130, 560), Vector2(260, 50), func() -> void: get_tree().quit()))
	_botao_musica(Vector2(24, H - 64))


func _pulsar(n: Control) -> void:
	var tw := n.create_tween().set_loops()
	tw.tween_property(n, "scale", Vector2(1.04, 1.04), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(n, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _iniciar_jogo() -> void:
	_nova_tela()
	_usar_fundo()
	_dizer([_fala("abertura_gerente"), _fala("abertura_robo")], _tela_mesa)


func _tela_creditos() -> void:
	_nova_tela()
	_usar_fundo(false)
	_titulo_tela("Créditos")
	var texto := "Quadro a Quadro\nDemo educativa sobre Animação como recurso para Sistemas Multimídia\n\n" \
		+ "Criação, desenhos, fotos, sons, música e vídeo: Gustavo Teixeira Bione\n" \
		+ "Desenvolvido no Godot Engine 4\n" \
		+ "Apoio na programação: Claude (assistente de IA)\n\n" \
		+ "Sistemas Multimídia, 2026"
	_rotulo_em(tela, texto, Vector2(140, 140), W - 280, 26, COR_TEXTO, true)
	tela.add_child(_botao("Voltar", Vector2(W / 2.0 - 110, H - 110), Vector2(220, 50), _tela_titulo))


# ---------------------------------------------------------------- mesa (tela central)

func _tela_mesa() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Sua mesa: escolha uma tarefa, em qualquer ordem")
	_botao_musica(Vector2(W - 244, 10))

	var itens := [
		{"titulo": "Tarefa: Stop Motion", "icone": "icone_stopmotion", "acao": _stopmotion_inicio, "chave": "stopmotion"},
		{"titulo": "Tarefa: FPS", "icone": "icone_fps", "acao": _fps_inicio, "chave": "fps"},
		{"titulo": "Manual do Estagiário", "icone": "icone_manual", "acao": _manual_inicio, "chave": ""},
		{"titulo": "TV: bastidores", "icone": "icone_tv", "acao": _tela_tv, "chave": ""},
		{"titulo": "Elevador", "icone": "icone_elevador", "acao": _tela_elevador, "chave": ""},
	]
	var larg := 200.0
	var gap := 30.0
	var x0 := (W - (larg * 5 + gap * 4)) / 2.0
	for k in range(itens.size()):
		var it: Dictionary = itens[k]
		var chave: String = it["chave"]
		_cartao(Vector2(x0 + k * (larg + gap), 130), Vector2(larg, 250), it["titulo"], it["icone"], it["acao"], chave != "" and bool(feito[chave]))

	var balao := _balao_robo(tela, Vector2(40, 420), 700)
	var feitas := int(feito["stopmotion"]) + int(feito["fps"])
	if feitas == 2:
		_robo_falar(balao, "Tarefas concluídas! A gerente quer falar com você.", "robo_feliz", "")
		tela.add_child(_botao("Fazer a avaliação", Vector2(800, 470), Vector2(400, 64), _quiz_iniciar, COR_DESTAQUE.darkened(0.2)))
	else:
		_robo_falar(balao, "Tarefas concluídas: %d de 2. Dá para refazer e consultar o manual quando quiser." % feitas, "robo_normal", "")
		var aviso := _painel(Vector2(800, 460), Vector2(400, 84), Color(0, 0, 0, 0.45))
		tela.add_child(aviso)
		_rotulo_em(aviso, "A avaliação surpresa aparece depois das 2 tarefas.", Vector2(14, 12), 372, 19, COR_TEXTO_FRACO, true)
	tela.add_child(_botao("Menu inicial", Vector2(800, 600), Vector2(400, 50), _tela_titulo))

	if feitas == 2 and not avaliacao_anunciada:
		avaliacao_anunciada = true
		_dizer([_fala("avaliacao")], _quiz_iniciar)


func _cartao(pos: Vector2, tam: Vector2, titulo: String, icone: String, acao: Callable, concluido: bool) -> void:
	var raiz := Control.new()
	raiz.position = pos
	raiz.size = tam
	raiz.pivot_offset = tam / 2.0
	tela.add_child(raiz)
	var p := _painel(Vector2.ZERO, tam, COR_CARTAO)
	raiz.add_child(p)
	var img := _imagem(IMG + icone + ".png", Vector2(170, 150), titulo)
	img.position = Vector2(15, 15)
	raiz.add_child(img)
	_rotulo_em(raiz, titulo, Vector2(10, 172), tam.x - 20, 20, COR_TEXTO, true)
	if concluido:
		var selo := _painel(Vector2(tam.x - 110, -12), Vector2(120, 34), COR_OK, 17)
		raiz.add_child(selo)
		_rotulo_em(selo, "Concluída", Vector2(0, 4), 120, 17, COR_TEXTO, true)
	var bt := Button.new()
	bt.flat = true
	bt.size = tam
	bt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	bt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bt.pressed.connect(func() -> void: _sfx("sfx_clique"))
	bt.pressed.connect(acao)
	bt.mouse_entered.connect(func() -> void: _crescer(raiz, 1.06))
	bt.mouse_exited.connect(func() -> void: _crescer(raiz, 1.0))
	raiz.add_child(bt)


# ---------------------------------------------------------------- reprodutores de animação

## Toca uma sequência de quadros (índices de `quadros`) em loop.
func _player_quadros(pos: Vector2, tam: Vector2, sequencia: Array, fps: float) -> Control:
	var caixa := _painel(pos, tam, Color.BLACK, 10)
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = Vector2(6, 6)
	tr.size = tam - Vector2(12, 12)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_child(tr)
	if sequencia.is_empty():
		return caixa
	tr.texture = quadros[int(sequencia[0])]
	var estado := {"i": 0}
	var timer := Timer.new()
	timer.wait_time = 1.0 / fps
	timer.autostart = true
	caixa.add_child(timer)
	var passo := func() -> void:
		estado["i"] = (int(estado["i"]) + 1) % sequencia.size()
		tr.texture = quadros[int(sequencia[int(estado["i"])])]
	timer.timeout.connect(passo)
	return caixa


## Bola que atravessa a caixa em 1 segundo, mostrada em `fps` quadros.
func _demo_fps(pai: Control, pos: Vector2, tam: Vector2, fps: int) -> Dictionary:
	var caixa := _painel(pos, tam, Color("141a26"), 12)
	pai.add_child(caixa)
	var chao := _painel(Vector2(0, tam.y - 24), Vector2(tam.x, 24), Color("2b3a55"), 0)
	caixa.add_child(chao)
	var bola := _painel(Vector2(20, tam.y - 84), Vector2(60, 60), COR_DESTAQUE, 30)
	caixa.add_child(bola)
	var contador := _rotulo_em(caixa, "", Vector2(16, 10), 400, 18, COR_TEXTO_FRACO)
	var estado := {"k": 0, "fps": fps}
	var timer := Timer.new()
	timer.wait_time = 1.0 / fps
	timer.autostart = true
	caixa.add_child(timer)
	var passo := func() -> void:
		var f: int = int(estado["fps"])
		estado["k"] = int(estado["k"]) + 1
		var q: int = int(estado["k"]) % f
		bola.position.x = 20.0 + (tam.x - 100.0) * float(q) / float(f - 1)
		contador.text = "%d fps  |  quadro %d de %d" % [f, q + 1, f]
	timer.timeout.connect(passo)
	return {"timer": timer, "estado": estado}


func _demo_trocar(demo: Dictionary, fps: int) -> void:
	var timer: Timer = demo["timer"]
	var estado: Dictionary = demo["estado"]
	estado["fps"] = fps
	estado["k"] = 0
	timer.wait_time = 1.0 / fps
	timer.start()


# ---------------------------------------------------------------- carimbo

func _carimbo(pai: Control, tipo: String, pos: Vector2) -> void:
	var img := _imagem(IMG + "carimbo_" + tipo + ".png", Vector2(300, 140), tipo.to_upper())
	if img is Panel:
		var cor := COR_OK if tipo == "aprovado" else COR_ERRO
		img.add_theme_stylebox_override("panel", _estilo(Color(0, 0, 0, 0.6), 12, cor))
		for c in img.get_children():
			if c is Label:
				c.text = tipo.to_upper()
				c.add_theme_font_size_override("font_size", 40)
				c.add_theme_color_override("font_color", cor)
	img.position = pos
	img.rotation = -0.2
	img.scale = Vector2(2.2, 2.2)
	img.modulate.a = 0.0
	pai.add_child(img)
	var tw := img.create_tween().set_parallel(true)
	tw.tween_property(img, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(img, "modulate:a", 1.0, 0.15)
	_sfx("sfx_carimbo")


## Revisão de entregas: o jogador carimba APROVADO ou DEVOLVIDO.
## Cada entrega: {titulo, certa, motivo, seq (quadros) ou fps}.
func _inspecao(regra: String, entregas: Array, i: int, ao_fim: Callable) -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Mesa de revisão: carimbe a entrega")
	var e: Dictionary = entregas[i]
	_rotulo_em(tela, regra, Vector2(60, 84), 1160, 22, COR_DESTAQUE)
	_rotulo_em(tela, str(e["titulo"]), Vector2(60, 120), 700, 22, COR_TEXTO)
	if e.has("seq"):
		tela.add_child(_player_quadros(Vector2(60, 160), Vector2(640, 360), e["seq"], 8.0))
	else:
		_demo_fps(tela, Vector2(60, 160), Vector2(700, 240), int(e["fps"]))
	var balao := _balao_robo(tela, Vector2(760, 160), 470)
	_robo_falar(balao, "Assista com atenção e carimbe. Aprovado ou devolvido?", "robo_normal", "")
	var botoes: Array = []
	var escolher := func(resposta: String) -> void:
		for b in botoes:
			b.disabled = true
		_carimbo(tela, resposta, Vector2(830, 330))
		var certo: bool = resposta == str(e["certa"])
		if certo:
			_sfx("sfx_acerto")
			_robo_falar(balao, "Isso! " + str(e["motivo"]), "robo_feliz", "")
		else:
			_sfx("sfx_erro")
			_robo_falar(balao, "Hmm, não. " + str(e["motivo"]), "robo_confuso", "")
		var ultimo: bool = i + 1 >= entregas.size()
		var rotulo := "Concluir tarefa" if ultimo else "Próxima entrega >"
		var seguir := func() -> void:
			if ultimo:
				ao_fim.call()
			else:
				_inspecao(regra, entregas, i + 1, ao_fim)
		tela.add_child(_botao(rotulo, Vector2(820, 600), Vector2(400, 56), seguir, COR_DESTAQUE.darkened(0.2)))
	var aprovar := func() -> void: escolher.call("aprovado")
	var devolver := func() -> void: escolher.call("devolvido")
	var ba := _botao("APROVADO", Vector2(60, 560), Vector2(300, 64), aprovar, COR_OK.darkened(0.25))
	var bd := _botao("DEVOLVIDO", Vector2(400, 560), Vector2(300, 64), devolver, COR_ERRO.darkened(0.25))
	botoes.append(ba)
	botoes.append(bd)
	tela.add_child(ba)
	tela.add_child(bd)


func _tarefa_concluida(chave: String, nome: String) -> void:
	feito[chave] = true
	_nova_tela()
	_usar_fundo()
	var f := {"quem": Dados.ROBO, "retrato": "robo_feliz", "audio": "",
		"texto": "Tarefa \"" + nome + "\" concluída! Volte para a mesa e escolha a próxima."}
	_dizer([f], _tela_mesa)


# ---------------------------------------------------------------- minigame: Stop Motion

func _stopmotion_inicio() -> void:
	_nova_tela()
	_usar_fundo()
	_dizer([_fala("stopmotion")], _stopmotion_montar)


func _stopmotion_montar() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Tarefa: Stop Motion")
	var n := quadros.size()
	var ordem: Array = range(n)
	var embaralhado: Array = ordem.duplicate()
	while embaralhado == ordem:
		embaralhado.shuffle()
	var seq: Array = []
	_rotulo_em(tela, "Clique nas fotos na ordem em que o movimento acontece. Depois teste a animação.", Vector2(40, 76), 1200, 20, COR_TEXTO)

	# Linha do tempo (quadros escolhidos).
	var linha := Control.new()
	linha.position = Vector2(40, 112)
	linha.size = Vector2(1200, 70)
	tela.add_child(linha)

	var area := _painel(Vector2(30, 196), Vector2(780, 384), Color(0, 0, 0, 0.45))
	tela.add_child(area)
	tela.add_child(_painel(Vector2(830, 196), Vector2(420, 236), Color.BLACK, 10))
	var preview := Control.new()
	preview.position = Vector2(830, 196)
	preview.size = Vector2(420, 236)
	tela.add_child(preview)
	var balao := _balao_robo(tela, Vector2(830, 444), 420)
	_robo_falar(balao, "As fotos estão embaralhadas. Monte a sequência na linha de cima.", "robo_normal", "")

	var miniaturas := {}
	var desenhar_linha := func() -> void:
		for c in linha.get_children():
			c.queue_free()
		var larg: float = minf(92.0, (1200.0 - 6.0 * (n - 1)) / float(n))
		for k in range(n):
			var slot := _painel(Vector2(k * (larg + 6.0), 0), Vector2(larg, 62), COR_CARTAO_CLARO, 8)
			linha.add_child(slot)
			if k < seq.size():
				var tr := TextureRect.new()
				tr.texture = quadros[int(seq[k])]
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.position = Vector2(3, 3)
				tr.size = Vector2(larg - 6.0, 56)
				slot.add_child(tr)
			else:
				var num := _rotulo(str(k + 1), 16, COR_TEXTO_FRACO)
				num.position = Vector2(6, 4)
				slot.add_child(num)

	var cols := 4
	var larg_m := 180.0
	var th := 101.0
	for k in range(n):
		var idx: int = embaralhado[k]
		var pos := Vector2(18 + (k % cols) * (larg_m + 12.0), 14 + int(k / cols) * (th + 12.0))
		var cel := Control.new()
		cel.position = pos
		cel.size = Vector2(larg_m, th)
		cel.pivot_offset = Vector2(larg_m, th) / 2.0
		area.add_child(cel)
		var fundo_cel := _painel(Vector2.ZERO, Vector2(larg_m, th), Color.BLACK, 8)
		cel.add_child(fundo_cel)
		var tr := TextureRect.new()
		tr.texture = quadros[idx]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(3, 3)
		tr.size = Vector2(larg_m - 6.0, th - 6.0)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cel.add_child(tr)
		var bt := Button.new()
		bt.flat = true
		bt.size = Vector2(larg_m, th)
		bt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		bt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		cel.add_child(bt)
		miniaturas[idx] = {"cel": cel, "bt": bt}
		var escolher := func() -> void:
			if seq.size() >= n:
				return
			seq.append(idx)
			cel.modulate.a = 0.25
			bt.disabled = true
			_sfx("sfx_clique")
			desenhar_linha.call()
		bt.pressed.connect(escolher)
		bt.mouse_entered.connect(func() -> void: _crescer(cel, 1.05))
		bt.mouse_exited.connect(func() -> void: _crescer(cel, 1.0))

	var desfazer := func() -> void:
		if seq.is_empty():
			return
		var ultimo: int = seq.pop_back()
		var m: Dictionary = miniaturas[ultimo]
		var cel_m: Control = m["cel"]
		var bt_m: Button = m["bt"]
		cel_m.modulate.a = 1.0
		bt_m.disabled = false
		desenhar_linha.call()

	var limpar := func() -> void:
		while not seq.is_empty():
			desfazer.call()

	var testar := func() -> void:
		for c in preview.get_children():
			c.queue_free()
		if seq.size() < n:
			_robo_falar(balao, "Ainda faltam %d quadros na linha do tempo." % (n - seq.size()), "robo_confuso", "")
			return
		preview.add_child(_player_quadros(Vector2.ZERO, Vector2(420, 236), seq.duplicate(), 8.0))
		if seq == ordem:
			_sfx("sfx_acerto")
			_robo_falar(balao, "Sequência perfeita! Agora revise as entregas da equipe.", "robo_feliz", "fala_05")
			tela.add_child(_botao("Revisar entregas >", Vector2(830, 610), Vector2(420, 56), _stopmotion_inspecao, COR_DESTAQUE.darkened(0.2)))
		else:
			var errado := 0
			while errado < n and int(seq[errado]) == errado:
				errado += 1
			_sfx("sfx_erro")
			_robo_falar(balao, "Veja a animação: ela dá um pulo. O quadro da posição %d está fora de ordem." % (errado + 1), "robo_confuso", "fala_06")

	desenhar_linha.call()
	tela.add_child(_botao("Desfazer", Vector2(30, 600), Vector2(170, 52), desfazer))
	tela.add_child(_botao("Limpar", Vector2(214, 600), Vector2(150, 52), limpar))
	tela.add_child(_botao("Testar animação", Vector2(378, 600), Vector2(230, 52), testar, COR_DESTAQUE.darkened(0.2)))
	tela.add_child(_botao("Voltar à mesa", Vector2(622, 600), Vector2(188, 52), _tela_mesa))


func _stopmotion_inspecao() -> void:
	var n := quadros.size()
	var certa: Array = range(n)
	var trocada: Array = certa.duplicate()
	var a := int(n / 3.0)
	var b := int(2.0 * n / 3.0)
	var tmp: int = trocada[a]
	trocada[a] = trocada[b]
	trocada[b] = tmp
	var entregas := [
		{"titulo": "Entrega 1 de 2: animador Beto", "seq": trocada, "certa": "devolvido",
			"motivo": "Dois quadros estão trocados, por isso o movimento dá um pulo."},
		{"titulo": "Entrega 2 de 2: animadora Ana", "seq": certa, "certa": "aprovado",
			"motivo": "Todos os quadros estão na ordem certa: o movimento é contínuo."},
	]
	_inspecao("Regra do estúdio: os quadros precisam estar na ordem certa.", entregas, 0,
		func() -> void: _tarefa_concluida("stopmotion", "Stop Motion"))


# ---------------------------------------------------------------- minigame: FPS

func _fps_inicio() -> void:
	_nova_tela()
	_usar_fundo()
	_dizer([_fala("fps")], _fps_aprender)


func _fps_aprender() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Tarefa: FPS (quadros por segundo)")
	_rotulo_em(tela, "A bola atravessa a tela em 1 segundo. Troque o FPS: o tempo é o mesmo, mas com mais quadros por segundo o movimento fica mais suave.", Vector2(60, 80), 1160, 21, COR_TEXTO)
	var demo := _demo_fps(tela, Vector2(60, 150), Vector2(1160, 230), 6)
	var info := _rotulo_em(tela, "", Vector2(60, 395), 700, 21, COR_DESTAQUE)
	var balao := _balao_robo(tela, Vector2(760, 400), 460)
	_robo_falar(balao, "Teste os três valores. Qual deixa a bola mais suave?", "robo_normal", "")
	var testados := {}
	var proximo := _botao("Revisar entregas >", Vector2(760, 600), Vector2(460, 56), _fps_inspecao, COR_DESTAQUE.darkened(0.2))
	proximo.visible = false
	tela.add_child(proximo)
	var definir := func(f: int) -> void:
		_demo_trocar(demo, f)
		testados[f] = true
		var seg: String = ("%.2f" % (1.0 / f)).replace(".", ",")
		info.text = "%d fps: cada quadro fica %s s na tela; em 1 segundo são %d quadros." % [f, seg, f]
		if testados.size() >= 3:
			proximo.visible = true
			_robo_falar(balao, "Viu? 24 fps é bem mais suave que 6. Agora revise as entregas.", "robo_feliz", "fala_05")
	info.text = "6 fps: cada quadro fica 0,17 s na tela; em 1 segundo são 6 quadros."
	testados[6] = true
	var x := 60.0
	for f in [6, 12, 24]:
		var valor: int = f
		tela.add_child(_botao("%d fps" % valor, Vector2(x, 480), Vector2(200, 64), func() -> void: definir.call(valor)))
		x += 220.0
	_botao_voltar_mesa(Vector2(60, 600))


func _fps_inspecao() -> void:
	var entregas := [
		{"titulo": "Entrega 1 de 2: animadora Carla", "fps": 6, "certa": "devolvido",
			"motivo": "Está em 6 fps: o movimento fica travado e o cliente pediu 24."},
		{"titulo": "Entrega 2 de 2: animador Davi", "fps": 24, "certa": "aprovado",
			"motivo": "Está em 24 fps, como o cliente pediu: o movimento é suave."},
	]
	entregas.shuffle()
	entregas[0]["titulo"] = str(entregas[0]["titulo"]).replace("2 de 2", "1 de 2")
	entregas[1]["titulo"] = str(entregas[1]["titulo"]).replace("1 de 2", "2 de 2")
	_inspecao("Regra do cliente: a animação deve estar em 24 fps.", entregas, 0,
		func() -> void: _tarefa_concluida("fps", "FPS"))


# ---------------------------------------------------------------- manual

func _manual_inicio() -> void:
	if manual_visto:
		_tela_manual()
		return
	manual_visto = true
	_nova_tela()
	_usar_fundo()
	_dizer([_fala("manual")], _tela_manual)


func _tela_manual() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Manual do Estagiário")
	var paginas: Array = Dados.MANUAL
	for k in range(paginas.size()):
		var pg: Dictionary = paginas[k]
		var alvo: int = k
		var cor := COR_DESTAQUE.darkened(0.2) if k == pagina_manual else COR_CARTAO_CLARO
		var abrir := func() -> void:
			pagina_manual = alvo
			_tela_manual()
		var b := _botao(str(pg["titulo"]), Vector2(30, 84 + k * 70), Vector2(330, 60), abrir, cor)
		b.add_theme_font_size_override("font_size", 17)
		b.clip_text = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tela.add_child(b)

	var atual: Dictionary = paginas[pagina_manual]
	var folha := _painel(Vector2(380, 84), Vector2(870, 520), Color("f3ead8"), 14)
	tela.add_child(folha)
	_rotulo_em(folha, str(atual["titulo"]), Vector2(30, 20), 810, 30, Color("2a2a2a"))
	var largura_texto := 810.0
	if str(atual.get("imagem", "")) == "quadro" and quadros.size() > 0:
		largura_texto = 500.0
		folha.add_child(_player_quadros(Vector2(550, 80), Vector2(290, 163), range(quadros.size()), 8.0))
	_rotulo_em(folha, str(atual["texto"]), Vector2(30, 76), largura_texto, 19, Color("2a2a2a"))

	var anterior := func() -> void:
		pagina_manual = maxi(0, pagina_manual - 1)
		_tela_manual()
	var proxima := func() -> void:
		pagina_manual = mini(paginas.size() - 1, pagina_manual + 1)
		_tela_manual()
	tela.add_child(_botao("< Anterior", Vector2(380, 620), Vector2(200, 50), anterior))
	tela.add_child(_botao("Próxima >", Vector2(600, 620), Vector2(200, 50), proxima))
	_botao_voltar_mesa(Vector2(1030, 620))


# ---------------------------------------------------------------- TV e elevador

func _tela_tv() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("TV da mesa: bastidores da produção")
	var moldura := _painel(Vector2(190, 84), Vector2(900, 520), Color("111111"), 18)
	tela.add_child(moldura)
	var caminho := "res://assets/video/bastidores.ogv"
	if ResourceLoader.exists(caminho):
		var vp := VideoStreamPlayer.new()
		vp.stream = load(caminho) as VideoStream
		vp.expand = true
		vp.position = Vector2(14, 14)
		vp.size = Vector2(872, 492)
		moldura.add_child(vp)
		vp.play()
		musica.stream_paused = true
		vp.finished.connect(func() -> void: musica.stream_paused = not musica_ligada)
		var pausar := _botao("Pausar", Vector2(190, 620), Vector2(200, 50), func() -> void: pass)
		var alternar := func() -> void:
			vp.paused = not vp.paused
			pausar.text = "Continuar" if vp.paused else "Pausar"
		pausar.pressed.connect(alternar)
		tela.add_child(pausar)
		var recomecar := func() -> void:
			vp.stop()
			vp.play()
		tela.add_child(_botao("Recomeçar", Vector2(410, 620), Vector2(200, 50), recomecar))
	else:
		_rotulo_em(moldura, "Vídeo de bastidores em breve.\n(coloque o arquivo em assets/video/bastidores.ogv)", Vector2(0, 220), 900, 24, COR_TEXTO_FRACO, true)
	var sair := func() -> void:
		musica.stream_paused = not musica_ligada
		_tela_mesa()
	tela.add_child(_botao("Voltar à mesa", Vector2(W - 410, 620), Vector2(220, 50), sair))


func _tela_elevador() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Elevador do estúdio")
	var painel := _painel(Vector2(120, 100), Vector2(520, 520), Color("3b3f4a"), 20)
	tela.add_child(painel)
	var balao := _balao_robo(tela, Vector2(680, 140), 520)
	_robo_falar(balao, "Este elevador leva aos outros setores do estúdio.", "robo_normal", "")
	var andares := [
		["3º andar: Música e voz", false],
		["2º andar: Vídeo", false],
		["1º andar: Áudio", false],
		["Térreo: Animação (você está aqui)", true],
	]
	for k in range(andares.size()):
		var nome_andar: String = andares[k][0]
		var aberto: bool = andares[k][1]
		var rotulo := nome_andar if aberto else nome_andar + "  (trancado)"
		var cor := COR_OK.darkened(0.3) if aberto else Color("555a66")
		var acao := func() -> void:
			if aberto:
				_robo_falar(balao, "Você já está no setor de Animação. Volte para a mesa e continue o treinamento.", "robo_feliz", "")
			else:
				_sfx("sfx_erro")
				_robo_falar(balao, "Trancado! Esse setor só abre no jogo completo, e depois que você for contratado.", "robo_confuso", "")
		tela.add_child(_botao(rotulo, Vector2(150, 130 + k * 115), Vector2(460, 90), acao, cor))
	_botao_voltar_mesa()


# ---------------------------------------------------------------- quiz

func _quiz_iniciar() -> void:
	var todas: Array = Dados.QUIZ.duplicate()
	todas.shuffle()
	var escolha: Array = []
	for cat in ["stopmotion", "fps"]:
		for q in todas:
			if str(q["cat"]) == cat and not escolha.has(q):
				escolha.append(q)
				break
	for q in todas:
		if escolha.size() >= 10:
			break
		if not escolha.has(q):
			escolha.append(q)
	escolha.shuffle()
	quiz_lista = escolha
	quiz_i = 0
	quiz_acertos = 0
	_quiz_pergunta()


func _quiz_pergunta() -> void:
	_nova_tela()
	_usar_fundo()
	_titulo_tela("Avaliação surpresa: pergunta %d de %d" % [quiz_i + 1, quiz_lista.size()])
	var barra := ProgressBar.new()
	barra.position = Vector2(60, 84)
	barra.size = Vector2(1160, 14)
	barra.max_value = quiz_lista.size()
	barra.value = quiz_i
	barra.show_percentage = false
	tela.add_child(barra)
	var q: Dictionary = quiz_lista[quiz_i]
	var cartao := _painel(Vector2(60, 120), Vector2(1160, 150), COR_CARTAO)
	tela.add_child(cartao)
	_rotulo_em(cartao, str(q["p"]), Vector2(24, 24), 1112, 28, COR_TEXTO)

	var opcoes: Array = [q["certa"]]
	for e in q["erradas"]:
		opcoes.append(e)
	opcoes.shuffle()
	var botoes: Array = []
	var feedback := _rotulo_em(tela, "", Vector2(60, 560), 760, 22, COR_TEXTO)
	var responder := func(escolhida: String, botao: Button) -> void:
		for b in botoes:
			b.disabled = true
		var certa: String = q["certa"]
		if escolhida == certa:
			quiz_acertos += 1
			botao.add_theme_stylebox_override("disabled", _estilo(COR_OK, 12))
			feedback.text = "Correto!"
			feedback.add_theme_color_override("font_color", COR_OK)
			_sfx("sfx_acerto")
		else:
			botao.add_theme_stylebox_override("disabled", _estilo(COR_ERRO, 12))
			for b in botoes:
				if b.text == certa:
					b.add_theme_stylebox_override("disabled", _estilo(COR_OK, 12))
			feedback.text = "Resposta certa: " + certa
			feedback.add_theme_color_override("font_color", COR_ERRO.lightened(0.3))
			_sfx("sfx_erro")
		var ultima: bool = quiz_i + 1 >= quiz_lista.size()
		var proxima := func() -> void:
			quiz_i += 1
			if quiz_i >= quiz_lista.size():
				_quiz_resultado()
			else:
				_quiz_pergunta()
		tela.add_child(_botao("Ver resultado" if ultima else "Próxima pergunta >", Vector2(860, 590), Vector2(360, 56), proxima, COR_DESTAQUE.darkened(0.2)))
	for k in range(opcoes.size()):
		var texto: String = opcoes[k]
		var pos := Vector2(60 + (k % 2) * 590, 300 + int(k / 2) * 120)
		var b := _botao(texto, pos, Vector2(570, 100), func() -> void: pass)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.pressed.connect(func() -> void: responder.call(texto, b))
		botoes.append(b)
		tela.add_child(b)


func _quiz_resultado() -> void:
	_nova_tela()
	_usar_fundo()
	var pct := int(round(100.0 * quiz_acertos / float(quiz_lista.size())))
	_titulo_tela("Resultado da avaliação")
	var titulo := ""
	var detalhe := ""
	var retrato := ""
	var audio := ""
	if pct >= 70:
		titulo = "Contratado!"
		detalhe = "A gerente gostou do que viu. Bem-vindo à equipe de animação. (Fim da demo)"
		retrato = "gerente_feliz"
		audio = "fala_09"
	elif pct >= 50:
		titulo = "Mais uma semana de treinamento"
		detalhe = "Quase lá! Revise o manual e refaça as tarefas antes de tentar de novo."
		retrato = "gerente_normal"
	else:
		titulo = "O robô ficou com a vaga"
		detalhe = "O Quadrinho foi contratado no seu lugar. Revise o manual e tente de novo."
		retrato = "robo_feliz"
		audio = "fala_10"
	var foto := _imagem(IMG + retrato + ".png", Vector2(320, 430), retrato)
	foto.position = Vector2(80, 120)
	tela.add_child(foto)
	_flutuar(foto)
	var cartao := _painel(Vector2(440, 120), Vector2(780, 430), COR_CARTAO)
	tela.add_child(cartao)
	var num := _rotulo_em(cartao, "%d%%" % pct, Vector2(0, 30), 780, 110, COR_DESTAQUE, true)
	num.pivot_offset = Vector2(390, 70)
	num.scale = Vector2(0.3, 0.3)
	var tw := num.create_tween()
	tw.tween_property(num, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_rotulo_em(cartao, "%d acertos em %d perguntas" % [quiz_acertos, quiz_lista.size()], Vector2(0, 175), 780, 24, COR_TEXTO_FRACO, true)
	_rotulo_em(cartao, titulo, Vector2(0, 230), 780, 40, COR_TEXTO, true)
	_rotulo_em(cartao, detalhe, Vector2(40, 300), 700, 22, COR_TEXTO, true)
	_sfx("sfx_acerto" if pct >= 70 else "sfx_erro")
	_tocar_voz(audio)
	tela.add_child(_botao("Refazer (novo sorteio)", Vector2(80, 600), Vector2(360, 56), _quiz_iniciar, COR_DESTAQUE.darkened(0.2)))
	tela.add_child(_botao("Voltar à mesa", Vector2(460, 600), Vector2(300, 56), _tela_mesa))
	tela.add_child(_botao("Créditos", Vector2(780, 600), Vector2(220, 56), _tela_creditos))
