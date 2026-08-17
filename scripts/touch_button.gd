extends Control

## Botão touch que dispara uma ação do Input Map (padrão: "jump").
## Assim o player.gd continua usando Input.is_action_just_pressed("jump")
## e o mesmo código funciona no teclado e no mobile.

@export var action := "jump"
## Repete a ação enquanto o dedo está pressionado (útil para tiro, não para pulo).
@export var auto_repeat := false

var _touch_index := -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_press()
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_release()
			accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# Permite testar no editor com o mouse.
		if event.pressed:
			_press()
		else:
			_release()
		accept_event()


func _process(_delta: float) -> void:
	if auto_repeat and _touch_index != -1:
		_press()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_release()


func _press() -> void:
	Input.action_press(action)


func _release() -> void:
	if Input.is_action_pressed(action):
		Input.action_release(action)
