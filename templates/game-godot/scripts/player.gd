extends CharacterBody3D

@export var speed := 6.0
@export var jump_velocity := 5.0
@export var acceleration := 30.0

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	# move_toward com delta: a aceleração não muda com a taxa de física.
	velocity.x = move_toward(velocity.x, input.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, input.y * speed, acceleration * delta)
	move_and_slide()
