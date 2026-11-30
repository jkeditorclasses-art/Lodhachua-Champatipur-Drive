extends Node3D

const ROAD_LENGTH := 900.0
var car: Node3D
var speed := 0.0
var distance := 0.0
var hud_label: Label
var status_label: Label
var left_btn: Button
var right_btn: Button
var gas_btn: Button
var brake_btn: Button
var steer_touch := 0.0
var gas_touch := false
var brake_touch := false

func _ready():
    _build_world()
    _build_car()
    _build_ui()

func _build_world():
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.sky.sky_material = ProceduralSkyMaterial.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.72, 0.76, 0.80)
    e.ambient_light_energy = 0.7
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -25, 0)
    sun.light_energy = 1.15
    add_child(sun)

    # Rural paved road, based on the supplied Lodhachua-Champatipur references.
    _box(self, Vector3(0,-0.18,-ROAD_LENGTH/2), Vector3(9,0.35,ROAD_LENGTH), Color(0.25,0.26,0.25))
    _box(self, Vector3(0,-0.36,-ROAD_LENGTH/2), Vector3(90,0.25,ROAD_LENGTH), Color(0.48,0.43,0.31))
    for z in range(0, -901, -18):
        _box(self, Vector3(0,0.006,z-9), Vector3(0.13,0.018,7), Color(0.88,0.86,0.72))
    for side in [-1,1]:
        _box(self, Vector3(side*4.55,-0.02,-ROAD_LENGTH/2), Vector3(0.12,0.06,ROAD_LENGTH), Color(0.82,0.80,0.68))
    # Trees, shrubs, utility poles and village buildings
    var rng := RandomNumberGenerator.new()
    rng.seed = 1407
    for z in range(-8,-890,-17):
        for side in [-1,1]:
            var x = side * rng.randf_range(7.5,15.0)
            if rng.randf() < 0.78:
                _tree(Vector3(x,0,z+rng.randf_range(-5,5)), rng.randf_range(0.8,1.35))
            if z % 68 == 0:
                _pole(Vector3(side*6.7,0,z-4))
            if z % 119 == 0 and rng.randf() < 0.8:
                _house(Vector3(side*rng.randf_range(12,19),0,z-10),rng)
    # Starting village sign
    _sign(Vector3(-6,0,-14),"LODHACHUA")
    # Mid-route marker
    _sign(Vector3(6,0,-ROAD_LENGTH*0.52),"CHAMPATIPUR")
    # Finish arch
    _finish_gate(Vector3(0,0,-ROAD_LENGTH+22))

func _box(parent: Node, pos: Vector3, size: Vector3, color: Color):
    var body := StaticBody3D.new()
    body.position = pos
    parent.add_child(body)
    var mesh := MeshInstance3D.new()
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 1.0
    mesh.material_override = mat
    body.add_child(mesh)
    var col := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    col.shape = shape
    body.add_child(col)
    return body

func _tree(pos: Vector3, scale_v: float):
    var root := Node3D.new()
    root.position = pos
    root.scale = Vector3.ONE*scale_v
    add_child(root)
    _cylinder(root,Vector3(0,1.5,0),0.22,3.0,Color(0.28,0.16,0.09))
    var crown := MeshInstance3D.new()
    var m := SphereMesh.new()
    m.radius = 1.65
    m.height = 3.1
    crown.mesh = m
    crown.position = Vector3(0,3.8,0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12,0.30,0.12)
    mat.roughness = 1
    crown.material_override = mat
    root.add_child(crown)

func _cylinder(parent: Node, pos: Vector3, radius: float, height: float, color: Color):
    var mesh := MeshInstance3D.new()
    var cm := CylinderMesh.new()
    cm.top_radius = radius
    cm.bottom_radius = radius
    cm.height = height
    mesh.mesh = cm
    mesh.position = pos
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mesh.material_override = mat
    parent.add_child(mesh)

func _pole(pos: Vector3):
    var p := Node3D.new()
    p.position = pos
    add_child(p)
    _cylinder(p,Vector3(0,3.4,0),0.10,6.8,Color(0.25,0.22,0.18))
    _box(p,Vector3(0,6.5,0),Vector3(2.2,0.09,0.09),Color(0.17,0.16,0.14))

func _house(pos: Vector3, rng: RandomNumberGenerator):
    var w=rng.randf_range(4.0,7.0)
    var h=rng.randf_range(2.8,4.0)
    var d=rng.randf_range(4.0,7.0)
    var wall=[Color(0.72,0.57,0.40),Color(0.70,0.68,0.55),Color(0.48,0.63,0.58)][rng.randi_range(0,2)]
    _box(self,pos+Vector3(0,h/2,0),Vector3(w,h,d),wall)
    _box(self,pos+Vector3(0,h+0.22,0),Vector3(w+0.5,0.4,d+0.5),Color(0.27,0.22,0.18))
    _box(self,pos+Vector3(0,1.0,d/2+0.025),Vector3(0.8,2.0,0.06),Color(0.22,0.16,0.11))

func _sign(pos: Vector3, words: String):
    var post := Node3D.new()
    post.position = pos
    add_child(post)
    _cylinder(post,Vector3(0,1.2,0),0.08,2.4,Color(0.25,0.22,0.17))
    var board := _box(post,Vector3(0,2.55,0),Vector3(3.4,0.85,0.18),Color(0.05,0.30,0.18))
    var label := Label3D.new()
    label.text = words
    label.font_size = 46
    label.position = Vector3(0,2.55,0.11)
    label.pixel_size = 0.006
    label.modulate = Color.WHITE
    post.add_child(label)

func _finish_gate(pos: Vector3):
    var g := Node3D.new()
    g.position = pos
    add_child(g)
    for x in [-4.2,4.2]:
        _box(g,Vector3(x,2.0,0),Vector3(0.65,4.0,0.7),Color(0.78,0.72,0.58))
    _box(g,Vector3(0,4.1,0),Vector3(9.1,0.8,0.8),Color(0.48,0.16,0.12))
    var l := Label3D.new()
    l.text = "CHAMPATIPUR"
    l.font_size = 64
    l.position = Vector3(0,4.15,0.48)
    l.pixel_size = 0.009
    l.modulate = Color.WHITE
    g.add_child(l)

func _build_car():
    car = Node3D.new()
    car.position = Vector3(0,0.25,-5)
    add_child(car)
    _box(car,Vector3(0,0.65,0),Vector3(1.9,0.65,3.4),Color(0.08,0.30,0.78))
    _box(car,Vector3(0,1.2,-0.15),Vector3(1.45,0.75,1.65),Color(0.12,0.18,0.24))
    _box(car,Vector3(0,1.23,0.72),Vector3(1.35,0.55,0.06),Color(0.65,0.82,0.90))
    for x in [-1,1]:
        for z in [-1.05,1.05]:
            var wheel := MeshInstance3D.new()
            var c := CylinderMesh.new()
            c.top_radius=0.38
            c.bottom_radius=0.38
            c.height=0.22
            wheel.mesh=c
            wheel.rotation.z=PI/2
            wheel.position=Vector3(x*0.98,0.42,z)
            var mat := StandardMaterial3D.new()
            mat.albedo_color=Color(0.04,0.04,0.04)
            wheel.material_override=mat
            car.add_child(wheel)
    var cam := Camera3D.new()
    cam.position=Vector3(0,5.2,10.5)
    cam.rotation_degrees=Vector3(-18,0,0)
    cam.current=true
    car.add_child(cam)

func _build_ui():
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := ColorRect.new()
    panel.color=Color(0.02,0.03,0.04,0.65)
    panel.position=Vector2(12,12)
    panel.size=Vector2(340,84)
    layer.add_child(panel)
    hud_label=Label.new()
    hud_label.position=Vector2(28,20)
    hud_label.add_theme_font_size_override("font_size",24)
    hud_label.text="LODHACHUA  →  CHAMPATIPUR"
    panel.add_child(hud_label)
    status_label=Label.new()
    status_label.position=Vector2(28,55)
    status_label.add_theme_font_size_override("font_size",19)
    status_label.text="Speed: 0 km/h"
    panel.add_child(status_label)
    left_btn=_button(layer,"◀",Vector2(24,-115),Vector2(100,90))
    right_btn=_button(layer,"▶",Vector2(140,-115),Vector2(100,90))
    gas_btn=_button(layer,"ACCEL",Vector2(-130,-115),Vector2(115,90),true)
    brake_btn=_button(layer,"BRAKE",Vector2(-260,-115),Vector2(115,90),true)
    left_btn.button_down.connect(func(): steer_touch=-1.0)
    left_btn.button_up.connect(func(): if steer_touch<0: steer_touch=0.0)
    right_btn.button_down.connect(func(): steer_touch=1.0)
    right_btn.button_up.connect(func(): if steer_touch>0: steer_touch=0.0)
    gas_btn.button_down.connect(func(): gas_touch=true)
    gas_btn.button_up.connect(func(): gas_touch=false)
    brake_btn.button_down.connect(func(): brake_touch=true)
    brake_btn.button_up.connect(func(): brake_touch=false)

func _button(layer: CanvasLayer, words: String, offset: Vector2, sz: Vector2, right_side:=false) -> Button:
    var b := Button.new()
    b.text=words
    b.size=sz
    b.anchor_left=1.0 if right_side else 0.0
    b.anchor_right=1.0 if right_side else 0.0
    b.anchor_top=1.0
    b.anchor_bottom=1.0
    b.position=offset
    b.add_theme_font_size_override("font_size",23)
    layer.add_child(b)
    return b

func _process(delta):
    var steer = steer_touch
    if Input.is_action_pressed("steer_left"): steer -= 1.0
    if Input.is_action_pressed("steer_right"): steer += 1.0
    var accel = Input.is_action_pressed("accelerate") or gas_touch
    var braking = Input.is_action_pressed("brake") or brake_touch
    if accel: speed=min(speed+24.0*delta,105.0)
    else: speed=max(speed-8.0*delta,0.0)
    if braking: speed=max(speed-42.0*delta,0.0)
    car.position.x=clamp(car.position.x+steer*5.0*delta,-3.1,3.1)
    car.position.z=-5.0
    distance += speed*delta*0.30
    # Roadside scenery moves toward the player to create forward-driving motion.
    for node in get_children():
        if node is Node3D and node != car and node != $WorldEnvironment:
            if node.position.z < 0 and node.position.z > -ROAD_LENGTH:
                node.position.z += speed*delta*0.30
    status_label.text="Speed: %d km/h   Distance: %d m" % [int(speed),int(distance)]
    if distance > ROAD_LENGTH*0.75:
        hud_label.text="APPROACHING CHAMPATIPUR"
    if distance > ROAD_LENGTH:
        speed=0
        hud_label.text="WELCOME TO CHAMPATIPUR!"
