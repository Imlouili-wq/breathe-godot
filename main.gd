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
func monstera(p: Vector3) -> void:
	var root := Node3D.new()
	add_child(root)
	root.position = p
	plants.append(root)
	var model := preload("res://assets/monstera.glb").instantiate() as Node3D
	root.add_child(model)
	model.position.y = 0.2

func _ready() -> void:
	var wood := material(Color("b78b68"))
	var gold := material(Color("d4b68b"),0.65)
	box(Vector3(0,-0.1,0),Vector3(6,0.2,6),material(Color("b6a49b")),self)
	box(Vector3(0,0.3,-3),Vector3(6,0.6,0.12),material(Color("8d778e")),self)
	greenhouse(gold,wood)
	for h in [0.85,1.75,2.65]:
		box(Vector3(0,h,-2.5),Vector3(5.8,0.1,0.85),wood,self)
		for side in [-1,1]:
			box(Vector3(side*2.5,h,-1.0),Vector3(0.8,0.1,3.9),wood,self)
	for x in [-2.9,2.9]:
		for z in [-2.9,2.9]:
			box(Vector3(x,1.8,z),Vector3(0.07,3.6,0.07),gold,self)
	for i in range(3):
		plant(Vector3(-1.5+i*1.5,0.9,-2.5),Color("477d50").lightened(i*0.08))
	monstera(Vector3(0,0,0))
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
	cam.position.y = 3.0
	camera_update()
	var ui := CanvasLayer.new()
	add_child(ui)
	var panel := VBoxContainer.new()
	ui.add_child(panel)
	panel.position = Vector2(12,12)
	label = Label.new()
	panel.add_child(label)
	for item in ["День / ночь","Следующее растение","На пол","На верхнюю полку","На левую полку","На правую полку","Режим расстановки"]:
		var b := Button.new()
		b.text = item
		panel.add_child(b)
		b.pressed.connect(action.bind(item))
	lighting()
func lighting() -> void:
	scenery_mat.albedo_texture = night_tex if night else day_tex
	for l in lamps:
		l.light_energy = 0.65 if night else 0.0
	for m in strips:
		m.emission_energy_multiplier = 1.2 if night else 0.0
	env.background_color = Color("242a50") if night else Color("e4a5a2")
	env.ambient_light_color = Color("8a9cdb") if night else Color("ffe2bc")
	env.ambient_light_energy = 0.5 if night else 0.8
	sun.light_color = Color("9baeff") if night else Color("ffd49a")
	sun.light_energy = 0.35 if night else 1.2
func action(item: String) -> void:
	match item:
		"Режим расстановки":
			edit = not edit
			target_height = 4.3 if edit else 3.0
		"День / ночь":
			night = not night
			lighting()
		"Следующее растение": selected = (selected+1)%plants.size()
		"На пол": plants[selected].position = Vector3(0,0,0)
		"На верхнюю полку": plants[selected].position = Vector3(0,2.7,-2.5)
		"На левую полку": plants[selected].position = Vector3(-2.5,1.8,-0.8)
		"На правую полку": plants[selected].position = Vector3(2.5,1.8,-0.8)
func camera_update() -> void:
	cam.position = Vector3(sin(yaw)*2.5,cam.position.y,8.5)
	cam.look_at(Vector3(sin(yaw)*1.5,1.6,-0.8))
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_start(event.position)
		else:
			held = null
	elif event is InputEventScreenDrag:
		touch_move(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			touch_start(event.position)
		else:
			held = null
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		touch_move(event.position)
func _process(delta: float) -> void:
	if not is_instance_valid(held):
		cam.position.y = lerpf(cam.position.y,target_height,minf(delta*3.0,1.0))
		camera_update()
	label.text = "Monstera test | FPS: %d | plant %d/4" % [Engine.get_frames_per_second(),selected+1]

var scenery: MeshInstance3D
var scenery_mat: StandardMaterial3D
var day_tex = preload("res://assets/sunset_landscape.jpg")
var night_tex = preload("res://assets/night_landscape.jpg")
var lamps: Array[OmniLight3D] = []
var strips: Array[StandardMaterial3D] = []
var held: Node3D
var last_touch := Vector2.ZERO
var edit := false
var target_height := 3.0
var rug: MeshInstance3D
func beam(a: Vector3,b: Vector3,r: float,m: Material,parent: Node3D) -> void:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = a.distance_to(b)
	c.radial_segments = 8
	var n := shape(c,(a+b)*0.5,m,parent)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
func greenhouse(gold: Material, wood: Material) -> void:
	scenery_mat = material(Color.WHITE)
	scenery_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	scenery_mat.albedo_texture = day_tex
	var q := QuadMesh.new()
	q.size = Vector2(30,20)
	scenery = shape(q,Vector3(0,5,-12),scenery_mat,self)
	scenery.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var frame := Node3D.new()
	add_child(frame)
	for z in [-2.9,-1.7,-0.5,0.7,1.9,3.1]:
		for i in range(24):
			var a := PI*i/24.0
			var b := PI*(i+1)/24.0
			beam(Vector3(cos(a)*2.9,3.5+sin(a)*2.0,z),Vector3(cos(b)*2.9,3.5+sin(b)*2.0,z),0.035,gold,frame)
		for x in [-2.9,2.9]:
			beam(Vector3(x,0,z),Vector3(x,3.5,z),0.035,gold,frame)
	for i in range(9):
		var a := PI*i/8.0
		beam(Vector3(cos(a)*2.9,3.5+sin(a)*2.0,-2.9),Vector3(cos(a)*2.9,3.5+sin(a)*2.0,3.1),0.028,gold,frame)
	for x in range(-2,3):
		beam(Vector3(x,0,-2.9),Vector3(x,3.5,-2.9),0.025,gold,frame)
	for y in [0.65,1.6,2.5,3.5]:
		beam(Vector3(-2.9,y,-2.9),Vector3(2.9,y,-2.9),0.025,gold,frame)
	# Merge the stationary frame into one mesh to reduce draw calls.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for n in frame.get_children():
		st.append_from(n.mesh,0,n.transform)
	var merged := st.commit()
	shape(merged,Vector3.ZERO,gold,self)
	frame.queue_free()
	var carpet := CylinderMesh.new()
	carpet.top_radius = 1.45
	carpet.bottom_radius = 1.45
	carpet.height = 0.035
	carpet.radial_segments = 64
	rug = shape(carpet,Vector3(0,0.02,0.6),material(Color("d9a8bd")),self)
	rug.scale.z = 0.67
	for h in [0.85,1.75,2.65]:
		var glow := material(Color("ffe0a6"))
		glow.emission_enabled = true
		glow.emission = Color("ffd19a")
		strips.append(glow)
		box(Vector3(0,h-0.065,-2.13),Vector3(5.65,0.025,0.035),glow,self)
		for side in [-1,1]:
			box(Vector3(side*2.15,h-0.065,-0.85),Vector3(0.035,0.025,2.5),glow,self)
		for x in [-1.4,1.4]:
			var l := OmniLight3D.new()
			add_child(l)
			l.position = Vector3(x,h-0.13,-2.05)
			l.omni_range = 2.8
			l.light_color = Color("ffd5a1")
			l.shadow_enabled = false
			lamps.append(l)
func surface_at(pos: Vector2) -> Vector3:
	var o := cam.project_ray_origin(pos)
	var d := cam.project_ray_normal(pos)
	if absf(d.y)<0.0001:
		return plants[selected].position
	for h in [2.7,1.8,0.9,0.0]:
		var t: float = (h-o.y)/d.y
		if t<0.0:
			continue
		var p := o+d*t
		if h==0.0:
			return Vector3(clampf(p.x,-2.55,2.55),0,clampf(p.z,-2.55,2.55))
		if (absf(p.x)<=2.65 and p.z>=-2.85 and p.z<=-2.1) or (absf(p.x)>=2.1 and absf(p.x)<=2.85 and p.z>=-2.85 and p.z<=0.4):
			return Vector3(clampf(p.x,-2.65,2.65),h,clampf(p.z,-2.65,0.35))
	return plants[selected].position
func touch_start(p: Vector2) -> void:
	last_touch = p
	var best := 55.0
	for i in range(plants.size()):
		var root := plants[i]
		var dist := cam.unproject_position(root.position+Vector3(0,0.55,0)).distance_to(p)
		if dist<best:
			best = dist
			selected = i
			held = root
func touch_move(p: Vector2) -> void:
	if is_instance_valid(held):
		held.position = surface_at(p+Vector2(0,30))
	else:
		yaw = clampf(yaw-(p.x-last_touch.x)*0.004,-0.8,0.8)
		camera_update()
	last_touch = p
