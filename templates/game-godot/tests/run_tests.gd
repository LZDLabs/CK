extends SceneTree
## godot --headless --path . --script res://tests/run_tests.gd

const Rules := preload("res://scripts/match_rules.gd")
var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	_check("40 jogadores", Rules.rounds(40), [20, 10, 5, 2, 1])
	_check("2 jogadores", Rules.rounds(2), [1])
	_check("ranking", Rules.ranking([
		{"id": 1, "time": -1.0, "left": 5.0},
		{"id": 2, "time": 12.0, "left": 0.0},
		{"id": 3, "time": -1.0, "left": 2.0},
		{"id": 4, "time": 9.5, "left": 0.0},
		{"id": 5, "time": 12.0, "left": 0.0},
	]), [4, 2, 5, 3, 1])

	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 120:
		await physics_frame
	var player: CharacterBody3D = main.get_node("Player")
	_check("o jogador cai e para no chão", player.is_on_floor(), true)
	_check("altura no chão", snappedf(player.position.y, 0.1), 1.0)
	main.free()
	print("%d falha(s)" % _failures)
	quit(1 if _failures else 0)


func _check(what: String, got: Variant, want: Variant) -> void:
	var ok := str(got) == str(want)
	print("%s %s" % ["ok   " if ok else "FALHA", what + ("" if ok else ": %s, esperado %s" % [got, want])])
	if not ok:
		_failures += 1
