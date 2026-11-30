extends RefCounted
## Lê um arquivo MIDI (.mid) e sintetiza a música com osciladores simples.
## O Godot não toca MIDI sozinho: aqui as notas do arquivo viram ondas
## (quadrada, triangular ou dente de serra, conforme o instrumento) e ruído
## para a percussão (canal 10).

const RATE := 22050
const MAX_SECONDS := 90.0
const RELEASE := 0.08


static func _u32(d: PackedByteArray, i: int) -> int:
	return (int(d[i]) << 24) | (int(d[i + 1]) << 16) | (int(d[i + 2]) << 8) | int(d[i + 3])


static func _u16(d: PackedByteArray, i: int) -> int:
	return (int(d[i]) << 8) | int(d[i + 1])


## Lê um número de tamanho variável (VLQ). Devolve [valor, nova_posição].
static func _vlq(d: PackedByteArray, i: int) -> Array:
	var v: int = 0
	var pos: int = i
	while pos < d.size():
		var b: int = d[pos]
		pos += 1
		v = (v << 7) | (b & 0x7F)
		if b < 0x80:
			break
	return [v, pos]


static func _tick_para_segundos(tick: int, tempos: Array, div: int) -> float:
	var s: float = 0.0
	var last_t: int = 0
	var last_us: int = 500000
	for tp in tempos:
		var tp_tick: int = tp[0]
		var tp_us: int = tp[1]
		if tp_tick > tick:
			break
		s += float(tp_tick - last_t) * float(last_us) / 1000000.0 / float(div)
		last_t = tp_tick
		last_us = tp_us
	return s + float(tick - last_t) * float(last_us) / 1000000.0 / float(div)


## Devolve uma lista de notas: [canal, tecla, velocidade, início_s, fim_s, programa].
static func ler_notas(d: PackedByteArray) -> Array:
	var notas: Array = []
	if d.size() < 14 or d.slice(0, 4).get_string_from_ascii() != "MThd":
		return notas
	var hlen: int = _u32(d, 4)
	var ntrk: int = _u16(d, 10)
	var div: int = _u16(d, 12)
	if div == 0 or div >= 0x8000:
		return notas
	var pos: int = 8 + hlen
	var tempos: Array = []
	var cruas: Array = []
	for _t in range(ntrk):
		if pos + 8 > d.size():
			break
		if d.slice(pos, pos + 4).get_string_from_ascii() != "MTrk":
			break
		var tlen: int = _u32(d, pos + 4)
		var i: int = pos + 8
		var fim: int = mini(i + tlen, d.size())
		pos = i + tlen
		var tick: int = 0
		var status: int = 0
		var programa := PackedInt32Array()
		programa.resize(16)
		var ativas := {}
		while i < fim:
			var r: Array = _vlq(d, i)
			tick += int(r[0])
			i = int(r[1])
			if i >= fim:
				break
			var b: int = d[i]
			if b >= 0x80:
				status = b
				i += 1
			if status == 0xFF:
				var tipo: int = d[i]
				i += 1
				var r2: Array = _vlq(d, i)
				var tam: int = int(r2[0])
				i = int(r2[1])
				if tipo == 0x51 and tam == 3:
					tempos.append([tick, (int(d[i]) << 16) | (int(d[i + 1]) << 8) | int(d[i + 2])])
				i += tam
				if tipo == 0x2F:
					break
				continue
			if status == 0xF0 or status == 0xF7:
				var r3: Array = _vlq(d, i)
				i = int(r3[1]) + int(r3[0])
				continue
			var tipo_msg: int = status & 0xF0
			var canal: int = status & 0x0F
			if tipo_msg == 0x80 or tipo_msg == 0x90:
				var tecla: int = d[i]
				var vel: int = d[i + 1]
				i += 2
				var chave: int = canal * 128 + tecla
				if tipo_msg == 0x90 and vel > 0:
					if not ativas.has(chave):
						ativas[chave] = []
					ativas[chave].append([tick, vel, programa[canal]])
				elif ativas.has(chave) and ativas[chave].size() > 0:
					var ini: Array = ativas[chave].pop_front()
					cruas.append([canal, tecla, ini[1], ini[0], tick, ini[2]])
			elif tipo_msg == 0xA0 or tipo_msg == 0xB0 or tipo_msg == 0xE0:
				i += 2
			elif tipo_msg == 0xC0:
				programa[canal] = d[i]
				i += 1
			elif tipo_msg == 0xD0:
				i += 1
			else:
				break
	tempos.sort_custom(func(a, b): return a[0] < b[0])
	if tempos.is_empty() or int(tempos[0][0]) != 0:
		tempos.push_front([0, 500000])
	for n in cruas:
		notas.append([n[0], n[1], n[2], _tick_para_segundos(n[3], tempos, div), _tick_para_segundos(n[4], tempos, div), n[5]])
	return notas


## Sintetiza as notas em áudio PCM de 16 bits, mono, a 22050 Hz.
static func sintetizar(notas: Array) -> PackedByteArray:
	var saida := PackedByteArray()
	if notas.is_empty():
		return saida
	var total: float = 0.0
	for n in notas:
		total = maxf(total, float(n[4]))
	total = minf(MAX_SECONDS, total + 0.3)
	var amostras: int = int(total * RATE)
	var buf := PackedFloat32Array()
	buf.resize(amostras)
	var ruido: int = 12345
	for n in notas:
		var canal: int = n[0]
		var tecla: int = n[1]
		var vel: int = n[2]
		var ini: float = n[3]
		var fim: float = n[4]
		var familia: int = int(n[5]) >> 3
		if ini >= total:
			continue
		var s0: int = int(ini * RATE)
		var s1: int = mini(amostras, int((fim + RELEASE) * RATE))
		var freq: float = 440.0 * pow(2.0, float(tecla - 69) / 12.0)
		var amp: float = float(vel) / 127.0 * 0.16
		var dur: float = fim - ini
		for s in range(s0, s1):
			var t: float = float(s - s0) / RATE
			var env: float = 0.7
			if t < 0.01:
				env = t / 0.01
			elif t < 0.11:
				env = 1.0 - 0.3 * (t - 0.01) / 0.1
			if t > dur:
				env *= maxf(0.0, 1.0 - (t - dur) / RELEASE)
			var w: float = 0.0
			if canal == 9:
				ruido = (ruido * 1103515245 + 12345) & 0x7FFFFFFF
				w = float(ruido) / float(0x7FFFFFFF) * 2.0 - 1.0
				env = maxf(0.0, 1.0 - t / 0.15)
			else:
				var fase: float = fmod(t * freq, 1.0)
				if familia == 4 or familia == 7 or familia == 10 or familia == 11:
					w = 4.0 * absf(fase - 0.5) - 1.0
				elif familia == 5 or familia == 6:
					w = 2.0 * fase - 1.0
				else:
					w = 1.0 if fase < 0.5 else -1.0
			buf[s] += w * env * amp
	saida.resize(amostras * 2)
	for s in range(amostras):
		saida.encode_s16(s * 2, int(clampf(buf[s], -1.0, 1.0) * 32767.0))
	return saida


## Lê o arquivo e devolve o áudio pronto (vazio se não houver arquivo).
static func renderizar_arquivo(caminho: String) -> PackedByteArray:
	if not FileAccess.file_exists(caminho):
		return PackedByteArray()
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(caminho)
	return sintetizar(ler_notas(bytes))
