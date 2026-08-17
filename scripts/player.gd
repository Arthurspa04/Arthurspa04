extends CharacterBody2D

## Movimento lateral + pulo para mobile (Godot 4).
## Lê o eixo horizontal do joystick virtual (ou das ações "move_left"/"move_right")
## e o pulo do botão touch (ação "jump").

@export var speed := 220.0
@export var acceleration := 1600.0
@export var friction := 2000.0
@export var jump_height := 72.0
@export var jump_time_to_peak := 0.38
@export var jump_time_to_descent := 0.30
## Tempo (s) em que o pulo ainda é aceito após sair da plataforma.
@export var coyote_time := 0.12
## Tempo (s) em que um toque no pulo fica guardado antes de tocar o chão.
@export var jump_buffer_time := 0.12
## Multiplicador da velocidade vertical ao soltar o botão durante a subida.
@export_range(0.0, 1.0) var jump_cut := 0.45

@export var joystick: Node = null
@export var sprite: Node2D = null

var _coyote_timer := 0.0
var _jump_buffer_timer := 0.0
var _was_on_floor := false

var _jump_velocity: float:
	get: return -2.0 * jump_height / jump_time_to_peak

var _jump_gravity: float:
	get: return 2.0 * jump_height / (jump_time_to_peak * jump_time_to_peak)

var _fall_gravity: float:
	get: return 2.0 * jump_height / (jump_time_to_descent * jump_time_to_descent)


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_apply_gravity(delta)
	_apply_horizontal(get_input_direction(), delta)
	_try_jump()
	_apply_jump_cut()

	_was_on_floor = is_on_floor()
	move_and_slide()
	_update_sprite()


## Direção horizontal em [-1, 1]. Prioriza o joystick virtual, se houver.
func get_input_direction() -> float:
	if joystick != null and joystick.has_method("get_direction"):
		var dir: Vector2 = joystick.get_direction()
		if absf(dir.x) > 0.001:
			return clampf(dir.x, -1.0, 1.0)
	return Input.get_axis("move_left", "move_right")


func _update_timers(delta: float) -> void:
	if is_on_floor():
		_coyote_timer = coyote_time
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = jump_buffer_time
	else:
		_jump_buffer_timer = maxf(_jump_buffer_timer - delta, 0.0)


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		return
	var gravity := _jump_gravity if velocity.y < 0.0 else _fall_gravity
	velocity.y += gravity * delta


func _apply_horizontal(direction: float, delta: float) -> void:
	if is_zero_approx(direction):
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	else:
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)


func _try_jump() -> void:
	if _jump_buffer_timer <= 0.0 or _coyote_timer <= 0.0:
		return
	velocity.y = _jump_velocity
	_jump_buffer_timer = 0.0
	_coyote_timer = 0.0


## Solta o botão no meio da subida = pulo mais curto.
func _apply_jump_cut() -> void:
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut


func _update_sprite() -> void:
	if sprite == null:
		return
	if not is_zero_approx(velocity.x):
		sprite.scale.x = absf(sprite.scale.x) * signf(velocity.x)
