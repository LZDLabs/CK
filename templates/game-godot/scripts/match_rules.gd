class_name MatchRules
extends RefCounted
## Regras puras da partida: sem nós, física ou rede. Por isso rodam em teste headless
## e podem ser as mesmas no servidor dedicado.

## Quantos passam em cada rodada de um torneio que corta pela metade, até sobrar um.
static func rounds(players: int) -> Array[int]:
	assert(players > 1)
	var out: Array[int] = []
	var left := players
	while left > 1:
		left = maxi(1, left / 2)
		out.append(left)
	return out


## Ordena por chegada; quem não chegou (tempo < 0) vai para o fim, pela distância que falta.
static func ranking(results: Array[Dictionary]) -> Array[int]:
	var sorted := results.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var a_done: bool = a.time >= 0.0
		var b_done: bool = b.time >= 0.0
		if a_done != b_done:
			return a_done
		if a_done and a.time != b.time:
			return a.time < b.time
		if not a_done and a.left != b.left:
			return a.left < b.left
		return a.id < b.id) # desempate fixo: mesmo resultado em qualquer máquina
	var ids: Array[int] = []
	for r in sorted:
		ids.append(r.id)
	return ids
