class_name FreeLookCamera
extends Camera3D

@export_group("Movimento")
@export var move_speed : float = 12.0
@export var sprint_multiplier : float = 2.8
@export var move_smooth : float = 10.0

@export_group("Visuale Tastiera")
@export var look_speed : float = 1.85
@export var look_smooth : float = 14.0
@export var max_pitch_deg : float = 85.0

var _yaw : float = 0.0
var _pitch : float = 0.0
var _target_yaw : float = 0.0
var _target_pitch : float = 0.0
var _velocity : Vector3 = Vector3.ZERO

func _ready() -> void:
	_yaw = rotation.y
	_pitch = rotation.x
	_target_yaw = _yaw
	_target_pitch = _pitch

func _unhandled_input(event : InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE: get_tree().quit()
		elif event.keycode == KEY_R: _target_pitch = 0.0

func _process(delta: float) -> void:
	_handle_look(delta)
	_handle_movement(delta)

func _handle_look(delta : float) -> void:
	var look_x := 0.0
	var look_y := 0.0

	if Input.is_physical_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_J): look_x += 1.0
	if Input.is_physical_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_L): look_x -= 1.0
	if Input.is_physical_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_I): look_y += 1.0
	if Input.is_physical_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_K): look_y -= 1.0

	var limit := deg_to_rad(max_pitch_deg)
	_target_yaw += look_x * look_speed * delta
	_target_pitch = clampf(_target_pitch + look_y * look_speed * delta, -limit, limit)

	var weight := clampf(look_smooth * delta, 0.0, 1.0)
	_yaw = lerpf(_yaw, _target_yaw, weight)
	_pitch = lerpf(_pitch, _target_pitch, weight)
	rotation = Vector3(_pitch, _yaw, 0.0)

func _handle_movement(delta : float) -> void:
	var input_dir := Vector3.ZERO

	if Input.is_physical_key_pressed(KEY_W): input_dir -= transform.basis.z
	if Input.is_physical_key_pressed(KEY_S): input_dir += transform.basis.z
	if Input.is_physical_key_pressed(KEY_A): input_dir -= transform.basis.x
	if Input.is_physical_key_pressed(KEY_D): input_dir += transform.basis.x
	if Input.is_physical_key_pressed(KEY_E): input_dir += Vector3.UP
	if Input.is_physical_key_pressed(KEY_Q): input_dir -= Vector3.UP

	var speed := move_speed
	if Input.is_physical_key_pressed(KEY_SHIFT): speed *= sprint_multiplier

	var target_vel := Vector3.ZERO
	if input_dir.length_squared() > 0.0: target_vel = input_dir.normalized() * speed

	_velocity = _velocity.lerp(target_vel, clampf(move_smooth * delta, 0.0, 1.0))
	global_position += _velocity * delta
