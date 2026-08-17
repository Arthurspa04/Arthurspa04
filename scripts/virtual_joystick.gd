extends Control

## Joystick virtual analógico para mobile.
## Estrutura esperada de nós:
##   VirtualJoystick (Control, este script)
##     Base   (TextureRect / Sprite2D)
##     Knob   (TextureRect / Sprite2D)
##
## Use `get_direction()` de outro script (ex.: player.gd) para ler o eixo.

signal direction_changed(direction: Vector2)

## Raio máximo (px) que o knob pode se afastar do centro.
@export var max_radius := 80.0
## Abaixo disso a entrada é ignorada (evita drift do dedo).
@export_range(0.0, 1.0) var dead_zone := 0.2
## Se true, o joystick reaparece onde o dedo tocou dentro desta Control.
@export var follow_touch := true

@export var base: CanvasItem = null
@export var knob: CanvasItem = null

var _direction := Vector2.ZERO
var _touch_index := -1
var _origin := Vector2.ZERO


func _ready() -> void:
	_origin = size * 0.5
	_reset()


func get_direction() -> Vector2:
	return _direction


func is_pressed() -> bool:
	return _touch_index != -1


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			if follow_touch:
				_origin = event.position
			_update(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_reset()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update(event.position)
		accept_event()


func _update(touch_position: Vector2) -> void:
	var offset := touch_position - _origin
	var clamped := offset.limit_length(max_radius)

	var raw := clamped / max_radius
	_direction = Vector2.ZERO if raw.length() < dead_zone else raw

	if base != null:
		base.position = _origin - _half_size(base)
		base.visible = true
	if knob != null:
		knob.position = _origin + clamped - _half_size(knob)
		knob.visible = true

	direction_changed.emit(_direction)


func _reset() -> void:
	_touch_index = -1
	_direction = Vector2.ZERO
	if follow_touch:
		_origin = size * 0.5
	if base != null:
		base.position = _origin - _half_size(base)
	if knob != null:
		knob.position = _origin - _half_size(knob)
	direction_changed.emit(_direction)


func _half_size(node: CanvasItem) -> Vector2:
	if node is Control:
		return (node as Control).size * 0.5
	if node is Sprite2D:
		var sprite := node as Sprite2D
		if sprite.texture != null and not sprite.centered:
			return sprite.texture.get_size() * 0.5
	return Vector2.ZERO
