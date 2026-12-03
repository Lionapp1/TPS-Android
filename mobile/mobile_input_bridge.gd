extends Node
class_name MobileInputBridge
## Connect this node to the full-screen MobileControls Control.
## Assign the local PlayerInputSynchronizer in the Inspector.
## This adapter translates touch signals to the existing TPS player input API.

@export var controls: Control
@export var player_input: PlayerInputSynchronizer

func _ready() -> void:
	if controls == null or player_input == null:
		push_warning("Mobil kontrol bağlantısı eksik: controls ve player_input atanmalı.")
		return
	controls.movement_changed.connect(_on_movement_changed)
	controls.camera_dragged.connect(_on_camera_dragged)
	controls.action_pressed.connect(_on_action_pressed)
	controls.action_released.connect(_on_action_released)

func _on_movement_changed(value: Vector2) -> void:
	if is_instance_valid(player_input):
		player_input.motion = value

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
	Input.action_release(&"shoot")
	Input.action_release(&"aim")
	Input.action_release(&"reload")
