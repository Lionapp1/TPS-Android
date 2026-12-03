extends Control
## Full-screen touch overlay: left side movement, right side camera, action buttons.
## Add above the game HUD and connect its signals through MobileInputBridge.

signal movement_changed(value: Vector2)
signal camera_dragged(delta: Vector2)
signal action_pressed(action: StringName)
signal action_released(action: StringName)

@export_range(0.1, 0.5, 0.01) var movement_zone_width := 0.42
@export_range(40.0, 240.0, 1.0) var joystick_radius := 110.0
@export_range(0.0001, 0.01, 0.0001) var camera_sensitivity := 0.0022
@export_range(36.0, 100.0, 1.0) var action_button_radius := 54.0

const ACTION_BUTTONS := {
	&"shoot": Vector2(0.87, 0.73),
	&"aim": Vector2(0.70, 0.84),
	&"jump": Vector2(0.91, 0.53),
	&"reload": Vector2(0.70, 0.63),
}
const ACTION_LABELS := {&"shoot": "ATEŞ", &"aim": "NİŞAN", &"jump": "ZIPLA", &"reload": "DOLDUR"}

var _move_touch := -1
var _look_touch := -1
var _action_touches: Dictionary = {}
var _move_origin := Vector2.ZERO
var _move_value := Vector2.ZERO

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	for action in ACTION_BUTTONS:
		var center: Vector2 = ACTION_BUTTONS[action] * size
		var pressed := _action_touches.values().has(action)
		draw_circle(center, action_button_radius, Color(0.08, 0.08, 0.08, 0.62 if pressed else 0.38))
		draw_arc(center, action_button_radius, 0.0, TAU, 48, Color(1.0, 0.78, 0.12, 0.9), 2.5, true)
		var label: String = ACTION_LABELS[action]
		var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, 15)
		draw_string(font, center - Vector2(text_size.x * 0.5, -5.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	if _move_touch != -1:
		draw_circle(_move_origin, joystick_radius, Color(0.1, 0.1, 0.1, 0.22))
		draw_circle(_move_origin + _move_value * joystick_radius, 34.0, Color(1.0, 0.78, 0.12, 0.62))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var action := _action_at(event.position)
			if action != &"":
				_action_touches[event.index] = action
				action_pressed.emit(action)
				queue_redraw()
			elif _move_touch == -1 and event.position.x <= size.x * movement_zone_width:
				_move_touch = event.index
				_move_origin = event.position
				_update_movement(event.position)
				queue_redraw()
			elif _look_touch == -1 and event.position.x > size.x * movement_zone_width:
				_look_touch = event.index
		else:
			if _action_touches.has(event.index):
				var released: StringName = _action_touches[event.index]
				_action_touches.erase(event.index)
				action_released.emit(released)
				queue_redraw()
			elif event.index == _move_touch:
				_move_touch = -1
				_move_value = Vector2.ZERO
				movement_changed.emit(_move_value)
				queue_redraw()
			elif event.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		if _action_touches.has(event.index):
			return
		if event.index == _move_touch:
			_update_movement(event.position)
			queue_redraw()
		elif event.index == _look_touch:
			camera_dragged.emit(event.relative * camera_sensitivity)

func _action_at(position: Vector2) -> StringName:
	for action in ACTION_BUTTONS:
		if position.distance_to(ACTION_BUTTONS[action] * size) <= action_button_radius:
			return action
	return &""

func _update_movement(position: Vector2) -> void:
	var offset := (position - _move_origin) / maxf(joystick_radius, 1.0)
	_move_value = offset.limit_length(1.0)
	movement_changed.emit(_move_value)

## Optional API for custom HUD controls.
func press_action(action: StringName) -> void:
	action_pressed.emit(action)

func release_action(action: StringName) -> void:
	action_released.emit(action)
