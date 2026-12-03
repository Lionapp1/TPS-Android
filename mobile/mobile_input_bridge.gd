extends Node
class_name MobileInputBridge
## Connect this node to the full-screen MobileControls Control.
## Assign the local PlayerInputSynchronizer in the Inspector.
## Touch joystick drives the same Input actions read by the original player script.

@export var controls: Control
@export var player_input: PlayerInputSynchronizer

const MOVE_ACTIONS := [&"move_left", &"move_right", &"move_forward", &"move_back"]

func _ready() -> void:
	if controls == null or player_input == null:
		push_warning("Mobil kontrol bağlantısı eksik: controls ve player_input atanmalı.")
		return
	controls.movement_changed.connect(_on_movement_changed)
	controls.camera_dragged.connect(_on_camera_dragged)
	controls.action_pressed.connect(_on_action_pressed)
	controls.action_released.connect(_on_action_released)

func _on_movement_changed(value: Vector2) -> void:
	_set_action_strength(&"move_left", maxf(-value.x, 0.0))
	_set_action_strength(&"move_right", maxf(value.x, 0.0))
	_set_action_strength(&"move_forward", maxf(-value.y, 0.0))
	_set_action_strength(&"move_back", maxf(value.y, 0.0))

func _set_action_strength(action: StringName, strength: float) -> void:
	if strength > 0.001:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _on_camera_dragged(delta: Vector2) -> void:
	if is_instance_valid(player_input):
		player_input.rotate_camera(delta)

func _on_action_pressed(action: StringName) -> void:
	if not is_instance_valid(player_input):
		return
	match action:
		&"shoot":
			Input.action_press(&"shoot")
		&"aim":
			Input.action_press(&"aim")
		&"jump":
			player_input.jump.rpc()
		&"reload":
			Input.action_press(&"reload")

func _on_action_released(action: StringName) -> void:
	match action:
		&"shoot":
			Input.action_release(&"shoot")
		&"aim":
			Input.action_release(&"aim")
		&"reload":
			Input.action_release(&"reload")

func _exit_tree() -> void:
	for action in MOVE_ACTIONS:
		Input.action_release(action)
	Input.action_release(&"shoot")
	Input.action_release(&"aim")
	Input.action_release(&"reload")
