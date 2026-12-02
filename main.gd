extends Node3D
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var label: Label
var night := false
var yaw := 0.0
var dragging := false
var plants: Array[Node3D] = []
var selected := 0
func material(c: Color, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = metal
	m.roughness = 0.55
	return m
func box(p: Vector3, s: Vector3, m: Material, parent: Node3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = s
	return shape(mesh,p,m,parent)
func shape(mesh: Mesh,p: Vector3,m: Material,parent: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	parent.add_child(n)
	n.position = p
	return n
func plant(p: Vector3, color: Color) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = p
	plants.append(root)
	var pot := CylinderMesh.new()
	pot.top_radius = 0.25
	pot.bottom_radius = 0.18
	pot.height = 0.36
	shape(pot,Vector3(0,0.18,0),material(Color("b99560"),0.45),root)
	var stemmat := material(Color("476a39"))
	var leafmat := material(color)
	for i in range(9):
		var a := i*2.399
		var h := 0.5 + (i%4)*0.13
		var tip := Vector3(cos(a)*0.28,h,sin(a)*0.28)
		var start := Vector3(0,0.32,0)
		var stem := CylinderMesh.new()
		stem.top_radius = 0.012
		stem.bottom_radius = 0.018
		stem.height = start.distance_to(tip)
		var n := shape(stem,(start+tip)/2,stemmat,root)
		n.quaternion = Quaternion(Vector3.UP,(tip-start).normalized())
		var leaf := SphereMesh.new()
		leaf.radius = 0.25
		leaf.height = 0.5
		leaf.radial_segments = 20
		leaf.rings = 10
		var l := shape(leaf,tip,leafmat,root)
		l.scale = Vector3(0.7,0.09,1.25)
		l.rotation = Vector3(0.35,a,0.3)
func _ready() -> void:
	var wood := material(Color("b78b68"))
	var gold := material(Color("d4b68b"),0.65)
	box(Vector3(0,-0.1,0),Vector3(6,0.2,6),material(Color("b6a49b")),self)
	box(Vector3(0,1.8,-3),Vector3(6,3.6,0.12),material(Color("8d778e")),self)
	for h in [0.85,1.75,2.65]:
		box(Vector3(0,h,-2.5),Vector3(5.8,0.1,0.85),wood,self)
		for side in [-1,1]:
			box(Vector3(side*2.5,h,-0.85),Vector3(0.8,0.1,2.5),wood,self)
	for x in [-2.9,2.9]:
		for z in [-2.9,2.9]:
			box(Vector3(x,1.8,z),Vector3(0.07,3.6,0.07),gold,self)
	for i in range(3):
		plant(Vector3(-1.5+i*1.5,0.9,-2.5),Color("477d50").lightened(i*0.08))
	plant(Vector3(0,0,0),Color("326b48"))
	var world := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment = env
	add_child(world)
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.shadow_enabled = true
	cam = Camera3D.new()
	add_child(cam)
	cam.fov = 55
	camera_update()
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := VBoxContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(12,12)
	label = Label.new()
	panel.add_child(label)
	for item in ["День / ночь","Следующее растение","На пол","На верхнюю полку","На левую полку","На правую полку"]:
		var b := Button.new()
		b.text = item
		panel.add_child(b)
		b.pressed.connect(action.bind(item))
	lighting()
func lighting() -> void:
	env.background_color = Color("242a50") if night else Color("e4a5a2")
	env.ambient_light_color = Color("8a9cdb") if night else Color("ffe2bc")
	env.ambient_light_energy = 0.5 if night else 0.8
	sun.light_color = Color("9baeff") if night else Color("ffd49a")
	sun.light_energy = 0.35 if night else 1.2
func action(item: String) -> void:
	match item:
		"День / ночь":
			night = not night
			lighting()
		"Следующее растение": selected = (selected+1)%plants.size()
		"На пол": plants[selected].position = Vector3(0,0,0)
		"На верхнюю полку": plants[selected].position = Vector3(0,2.7,-2.5)
		"На левую полку": plants[selected].position = Vector3(-2.5,1.8,-0.8)
		"На правую полку": plants[selected].position = Vector3(2.5,1.8,-0.8)
func camera_update() -> void:
	cam.position = Vector3(sin(yaw)*2.5,3.0,7.8)
	cam.look_at(Vector3(sin(yaw)*1.5,1.6,-0.8))
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		yaw = clampf(yaw-event.relative.x*0.004,-0.8,0.8)
		camera_update()
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		yaw = clampf(yaw-event.relative.x*0.004,-0.8,0.8)
		camera_update()
func _process(_delta: float) -> void:
	label.text = "FPS: %d | plant %d/4" % [Engine.get_frames_per_second(),selected+1]
