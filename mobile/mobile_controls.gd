extends Control
## Lightweight touch-input bridge for the TPS Android port.
## Add as a full-screen Control above the game HUD, then connect the signals
## to PlayerInputSynchronizer. Left half = movement; right half = camera drag.

signal movement_changed(value: Vector2)
signal camera_dragged(delta: Vector2)
signal action_pressed(action: StringName)
signal action_released(action: StringName)

@export_range(0.1, 0.5, 0.01) var movement_zone_width := 0.42
@export_range(40.0, 240.0, 1.0) var joystick_radius := 110.0
@export_range(0.0001, 0.01, 0.0001) var camera_sensitivity := 0.0022

var _move_touch := -1
var _look_touch := -1
var _move_origin := Vector2.ZERO
var _move_value := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_unhandled_input(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if _move_touch == -1 and event.position.x <= size.x * movement_zone_width:
				_move_touch = event.index
				_move_origin = event.position
				_update_movement(event.position)
			elif _look_touch == -1 and event.position.x > size.x * movement_zone_width:
				_look_touch = event.index
		else:
			if event.index == _move_touch:
				_move_touch = -1
				_move_value = Vector2.ZERO
				movement_changed.emit(_move_value)
			elif event.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == _move_touch:
			_update_movement(event.position)
		elif event.index == _look_touch:
			camera_dragged.emit(event.relative * camera_sensitivity)

func _update_movement(position: Vector2) -> void:
	var offset := (position - _move_origin) / maxf(joystick_radius, 1.0)
	_move_value = offset.limit_length(1.0)
	movement_changed.emit(_move_value)

## Hook these to the HUD's pressed/released signals for fire, aim, jump, reload.
func press_action(action: StringName) -> void:
	action_pressed.emit(action)

func release_action(action: StringName) -> void:
	action_released.emit(action)
