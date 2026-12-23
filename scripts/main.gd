extends Node3D

const CarController = preload("res://scripts/car_controller.gd")
const TRACK_POINTS := [
	Vector3(0, 0, 0), Vector3(0, 0, -55), Vector3(22, 0, -92),
	Vector3(72, 0, -105), Vector3(112, 0, -78), Vector3(120, 0, -28),
	Vector3(98, 0, 18), Vector3(52, 0, 38), Vector3(8, 0, 26),
	Vector3(-28, 0, -4), Vector3(-38, 0, -48), Vector3(-22, 0, -82),
	Vector3(0, 0, -55)
]

var car: CharacterBody3D
var speed_label: Label
var timer_label: Label
var elapsed := 0.0

func _ready() -> void:
	_build_environment()
	_build_track()
	_build_car()
	_build_camera()
	_build_hud()

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(car):
		speed_label.text = "%03d  KM/H" % car.get_speed_kmh()
		timer_label.text = _format_time(elapsed)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.56, 0.7)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.15
	env.glow_enabled = true
	env.glow_intensity = 0.35
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(700, 700)
	ground.mesh = plane
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.12, 0.22, 0.16)
	grass.roughness = 1.0
	ground.material_override = grass
	ground.position.y = -0.22
	add_child(ground)
	var ground_body := StaticBody3D.new()
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(700, 0.4, 700)
	ground_collision.shape = ground_shape
	ground_body.add_child(ground_collision)
	ground_body.position.y = -0.42
	add_child(ground_body)

func _build_track() -> void:
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.075, 0.085, 0.105)
	road_mat.roughness = 0.92
	var edge_mat := StandardMaterial3D.new()
	edge_mat.albedo_color = Color(0.9, 0.16, 0.07)
	var line_mat := StandardMaterial3D.new()
	line_mat.albedo_color = Color(0.88, 0.9, 0.88)

	for i in range(TRACK_POINTS.size() - 1):
		var a: Vector3 = TRACK_POINTS[i]
		var b: Vector3 = TRACK_POINTS[i + 1]
		var mid := (a + b) * 0.5
		var length := a.distance_to(b)
		var angle := atan2(b.x - a.x, b.z - a.z)
		_add_box("Road", Vector3(17.0, 0.22, length + 2.0), mid + Vector3(0, -0.1, 0), angle, road_mat)
		_add_box("Left kerb", Vector3(0.65, 0.28, length), mid + Vector3(-9.0, 0.02, 0), angle, edge_mat)
		_add_box("Right kerb", Vector3(0.65, 0.28, length), mid + Vector3(9.0, 0.02, 0), angle, edge_mat)
		if i % 2 == 0:
			_add_box("Centre dash", Vector3(0.22, 0.035, minf(length * 0.45, 5.0)), mid + Vector3(0, 0.025, 0), angle, line_mat)

	var marker_mat := StandardMaterial3D.new()
	marker_mat.albedo_color = Color(0.08, 0.19, 0.13)
	for i in range(32):
		var p: Vector3 = TRACK_POINTS[i % (TRACK_POINTS.size() - 1)]
		var side := -1.0 if i % 2 == 0 else 1.0
		_add_box("Trackside marker", Vector3(0.7, 2.8, 0.7), p + Vector3(side * 19.0, 1.3, 0), 0.0, marker_mat)

func _add_box(label: String, dimensions: Vector3, pos: Vector3, yaw: float, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.material_override = material
	mesh_instance.position = pos
	mesh_instance.rotation.y = yaw
	mesh_instance.name = label
	add_child(mesh_instance)

func _build_car() -> void:
	car = CarController.new()
	car.name = "PlayerCar"
	car.position = Vector3(0, 1.1, -4)
	var car_collision := CollisionShape3D.new()
	var car_shape := BoxShape3D.new()
	car_shape.size = Vector3(1.9, 1.0, 3.8)
	car_collision.shape = car_shape
	car.add_child(car_collision)
	add_child(car)

	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.82, 0.035, 0.045)
	body_mat.metallic = 0.72
	body_mat.roughness = 0.24
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.025, 0.07, 0.11)
	glass_mat.metallic = 0.45
	glass_mat.roughness = 0.12
	_add_car_box(car, Vector3(2.0, 0.62, 4.0), Vector3(0, 0.25, 0), body_mat)
	_add_car_box(car, Vector3(1.55, 0.72, 1.75), Vector3(0, 0.85, -0.25), glass_mat)
	_add_car_box(car, Vector3(1.9, 0.12, 0.5), Vector3(0, 0.72, 1.65), body_mat)

	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color(0.012, 0.014, 0.018)
	for x in [-1.0, 1.0]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.42
			cylinder.bottom_radius = 0.42
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.material_override = wheel_mat
			wheel.position = Vector3(x, -0.12, z)
			wheel.rotation.z = PI / 2
			car.add_child(wheel)

func _add_car_box(parent: Node3D, size: Vector3, pos: Vector3, material: Material) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = material
	part.position = pos
	parent.add_child(part)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "ChaseCamera"
	camera.position = Vector3(0, 5.0, 10.0)
	camera.rotation = Vector3(deg_to_rad(-17), 0, 0)
	camera.current = true
	camera.fov = 78.0
	car.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(32, 28)
	panel.custom_minimum_size = Vector2(300, 112)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	speed_label = Label.new()
	speed_label.text = "000  KM/H"
	speed_label.add_theme_font_size_override("font_size", 32)
	column.add_child(speed_label)
	var lap_label := Label.new()
	lap_label.text = "TIME TRIAL"
	lap_label.add_theme_font_size_override("font_size", 18)
	column.add_child(lap_label)
	timer_label = Label.new()
	timer_label.text = "00:00.000"
	timer_label.add_theme_font_size_override("font_size", 18)
	column.add_child(timer_label)
	var controls := Label.new()
	controls.text = "WASD / ARROWS  DRIVE     SPACE  HANDBRAKE     R  RESET"
	controls.position = Vector2(32, 860)
	controls.add_theme_font_size_override("font_size", 16)
	layer.add_child(controls)

func _format_time(value: float) -> String:
	var minutes := int(value / 60.0)
	var seconds := int(value) % 60
	var millis := int((value - floorf(value)) * 1000.0)
	return "%02d:%02d.%03d" % [minutes, seconds, millis]
