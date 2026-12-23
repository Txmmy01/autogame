extends CharacterBody3D

@export var acceleration := 34.0
@export var max_speed := 62.0
@export var reverse_speed := 16.0
@export var steering_power := 1.8
@export var drag := 8.0
@export var grip := 7.0

var speed := 0.0
var heading := 0.0

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("reset_car"):
		global_position = Vector3(0, 1.0, 0)
		rotation = Vector3.ZERO
		speed = 0.0
		velocity = Vector3.ZERO

	var throttle := Input.get_action_strength("accelerate")
	var braking := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_left") - Input.get_action_strength("steer_right")
	var handbrake := Input.is_action_pressed("handbrake")

	if throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * throttle * delta)
	elif braking > 0.0:
		if speed > 1.0:
			speed = move_toward(speed, 0.0, acceleration * 1.7 * braking * delta)
		else:
			speed = move_toward(speed, -reverse_speed, acceleration * braking * delta)
	else:
		speed = move_toward(speed, 0.0, drag * delta)

	var steer_factor := clampf(absf(speed) / 12.0, 0.0, 1.0)
	var grip_factor := 0.42 if handbrake else 1.0
	heading += steer * steering_power * steer_factor * grip_factor * signf(speed if absf(speed) > 0.1 else 1.0) * delta
	rotation.y = heading

	var forward := -global_transform.basis.z
	var target_velocity := forward * speed
	velocity.x = move_toward(velocity.x, target_velocity.x, grip * grip_factor * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, grip * grip_factor * delta)
	velocity.y -= 24.0 * delta
	move_and_slide()

func get_speed_kmh() -> int:
	return int(absf(speed) * 3.6)
