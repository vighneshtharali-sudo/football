extends CharacterBody3D

@export var move_speed: float = 6.0
@export var jump_velocity: float = 11.0
@export var max_hp: int = 100
@export var opponent: CharacterBody3D

var current_hp: int
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_attacking: bool = false
var is_blocking: bool = false
var facing_right: bool = true

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var visual_pivot: Node3D = $HitBoxPivot

func _ready() -> void:
	current_hp = max_hp

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if opponent and is_on_floor() and not is_attacking:
		facing_right = opponent.global_position.x > global_position.x
		visual_pivot.scale.x = 1.0 if facing_right else -1.0

	if not is_attacking:
		var input_dir := Input.get_axis("move_left", "move_right")
		is_blocking = (facing_right and input_dir < 0) or (not facing_right and input_dir > 0)

		if is_on_floor():
			velocity.x = input_dir * move_speed
			if Input.is_action_just_pressed("jump"):
				velocity.y = jump_velocity

		handle_animations(input_dir)
		handle_attacks()
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * delta * 5.0)

	global_position.z = 0.0
	move_and_slide()

func handle_attacks() -> void:
	if Input.is_action_just_pressed("light_kick"):
		perform_attack("punch")
	elif Input.is_action_just_pressed("heavy_kick"):
		perform_attack("kick")
	elif Input.is_action_just_pressed("tackle"):
		perform_attack("kick")

func perform_attack(anim_name: String) -> void:
	if not anim_player.has_animation(anim_name):
		push_warning("Missing animation in AnimationPlayer: " + anim_name)
		return

	is_attacking = true
	anim_player.play(anim_name)
	await anim_player.animation_finished
	is_attacking = false

func _play_anim(anim_name: String) -> void:
	if anim_player.has_animation(anim_name) and anim_player.current_animation != anim_name:
		anim_player.play(anim_name)

func handle_animations(input_dir: float) -> void:
	if not is_on_floor():
		_play_anim("idle")
	elif abs(input_dir) > 0.01:
		_play_anim("idle")
	else:
		_play_anim("idle")

func take_damage(amount: int, launch_force: Vector2) -> void:
	if is_blocking:
		current_hp -= int(amount * 0.2)
		velocity.x = (-1 if facing_right else 1) * (launch_force.x * 0.5)
	else:
		current_hp -= amount
		velocity.x = (-1 if facing_right else 1) * launch_force.x
		velocity.y = launch_force.y
		_play_anim("idle")
