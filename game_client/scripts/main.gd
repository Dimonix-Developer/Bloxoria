extends Node3D

@export var server_url := "ws://127.0.0.1:3000/ws?room=lobby&name=Player"
@export var move_speed := 5.5
var socket := WebSocketPeer.new()
var local_id := ""
var local_body: CharacterBody3D
var remote_players := {}
var yaw := 0.0
var network_timer := 0.0
var camera_pivot: Node3D
var status_label: Label

func _ready() -> void:
	_build_world()
	_build_local_player()
	_build_camera()
	_build_hud()
	var err := socket.connect_to_url(server_url)
	if err != OK:
		_set_status("Не удалось подключиться к серверу")
	else:
		_set_status("Подключаемся к Bloxoria...")

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.86)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var floor := StaticBody3D.new()
	var floor_mesh := MeshInstance3D.new()
	var plane := BoxMesh.new()
	plane.size = Vector3(100, 1, 100)
	floor_mesh.mesh = plane
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.36, 0.68, 0.39)
	floor_mesh.material_override = grass
	floor_mesh.position.y = -0.5
	floor.add_child(floor_mesh)
	var floor_shape := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(100, 1, 100)
	floor_shape.shape = shape
	floor_shape.position.y = -0.5
	floor.add_child(floor_shape)
	add_child(floor)
	for i in range(18):
		var block := StaticBody3D.new()
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		var h := 0.8 + float(i % 4) * 0.35
		box.size = Vector3(1.7, h, 1.7)
		mesh.mesh = box
		var mat := StandardMaterial3D.new()
		var colors := [Color("#f2bd45"), Color("#55a7e8"), Color("#e87979")]
		mat.albedo_color = colors[i % 3]
		mesh.material_override = mat
		var px := float(i % 6 - 3) * 3.1
		var pz := float(int(i / 6) - 1) * 3.5
		mesh.position.y = h / 2.0
		block.position = Vector3(px, 0, pz)
		block.add_child(mesh)
		var collision := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = box.size
		collision.shape = box_shape
		collision.position.y = h / 2.0
		block.add_child(collision)
		add_child(block)

func _make_avatar() -> Node3D:
	var root := Node3D.new()
	_add_box(root, Vector3(0, 2.35, 0), Vector3(0.8, 0.8, 0.8), Color("#f0c49b"))
	_add_box(root, Vector3(0, 1.4, 0), Vector3(0.95, 1.1, 0.48), Color("#159bd7"))
	_add_box(root, Vector3(-0.65, 1.42, 0), Vector3(0.3, 1.0, 0.34), Color("#f0c49b"))
	_add_box(root, Vector3(0.65, 1.42, 0), Vector3(0.3, 1.0, 0.34), Color("#f0c49b"))
	_add_box(root, Vector3(-0.24, 0.48, 0), Vector3(0.4, 0.85, 0.4), Color("#333333"))
	_add_box(root, Vector3(0.24, 0.48, 0), Vector3(0.4, 0.85, 0.4), Color("#333333"))
	return root

func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	mesh.position = pos
	parent.add_child(mesh)

func _build_local_player() -> void:
	local_body = CharacterBody3D.new()
	local_body.position = Vector3(0, 0.1, 6)
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.9
	collider.shape = capsule
	collider.position.y = 0.95
	local_body.add_child(collider)
	local_body.add_child(_make_avatar())
	add_child(local_body)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 2.8, 0)
	local_body.add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.5, 7)
	camera.current = true
	camera_pivot.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	var label := Label.new()
	label.text = "Bloxoria Classic · WASD / SPACE"
	panel.add_child(label)
	layer.add_child(panel)
	status_label = Label.new()
	status_label.position = Vector2(16, 55)
	layer.add_child(status_label)
	add_child(layer)

func _set_status(value: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = value

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.003
		camera_pivot.rotation.y = yaw
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	direction.x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	direction.z = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	direction = direction.rotated(Vector3.UP, yaw).normalized()
	local_body.velocity.x = direction.x * move_speed
	local_body.velocity.z = direction.z * move_speed
	if not local_body.is_on_floor():
		local_body.velocity.y -= 18.0 * delta
	elif Input.is_action_just_pressed("jump"):
		local_body.velocity.y = 7.0
	local_body.move_and_slide()
	network_timer += delta
	if network_timer >= 0.05 and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		network_timer = 0.0
		socket.send_text(JSON.stringify({"type":"input","x":direction.x,"z":direction.z,"yaw":yaw,"jump":Input.is_action_just_pressed("jump")}))

func _process(_delta: float) -> void:
	socket.poll()
	var state := socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN:
		while socket.get_available_packet_count() > 0:
			var parsed = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if parsed is Dictionary:
				_handle_packet(parsed)
	elif state == WebSocketPeer.STATE_CLOSED:
		_set_status("Сервер отключён · переподключение при перезапуске клиента")

func _handle_packet(packet: Dictionary) -> void:
	match packet.get("type", ""):
		"welcome":
			local_id = str(packet.get("id", ""))
			for player in packet.get("players", []):
				if player.id != local_id:
					_add_remote(player)
			_set_status("Онлайн · комната lobby")
		"player_joined":
			var player: Dictionary = packet.get("player", {})
			if player.get("id", "") != local_id:
				_add_remote(player)
		"player_left":
			var id := str(packet.get("id", ""))
			if remote_players.has(id):
				remote_players[id].queue_free()
				remote_players.erase(id)
		"state":
			for player in packet.get("players", []):
				var id := str(player.get("id", ""))
				if id == local_id:
					continue
				if not remote_players.has(id):
					_add_remote(player)
				var avatar: Node3D = remote_players[id]
				avatar.position = Vector3(float(player.x), float(player.y), float(player.z))
				avatar.rotation.y = float(player.yaw)

func _add_remote(data: Dictionary) -> void:
	var id := str(data.get("id", ""))
	if id.is_empty() or remote_players.has(id):
		return
	var avatar := _make_avatar()
	avatar.position = Vector3(float(data.get("x", 0)), float(data.get("y", 0)), float(data.get("z", 0)))
	add_child(avatar)
	remote_players[id] = avatar
