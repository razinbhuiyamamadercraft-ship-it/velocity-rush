extends Node3D
const CAR = preload("res://scripts/car.gd")
var player
var rivals=[]
var cars=[
 {"name":"AURORA X1","paint":Color("#11bdf2"),"power":1.0,"top":245,"class":"HYPER"},
 {"name":"VANTA GT","paint":Color("#ed4b67"),"power":1.12,"top":268,"class":"SUPER"},
 {"name":"SOLARIS R","paint":Color("#f5a623"),"power":0.94,"top":232,"class":"TRACK"}
]
var selected=0
var controls={"left":false,"right":false,"gas":false,"brake":false,"nitro":false}
var speed_label
var garage
var race=false

func _ready():
    build_world()
    build_ui()
    show_garage()

func box(pos,size,color):
    var n=MeshInstance3D.new()
    var m=BoxMesh.new()
    m.size=size
    n.mesh=m
    var mat=StandardMaterial3D.new()
    mat.albedo_color=color
    mat.roughness=0.38
    mat.metallic=0.22
    n.material_override=mat
    n.position=pos
    add_child(n)
    return n

func build_world():
    var envnode=WorldEnvironment.new()
    var env=Environment.new()
    env.background_mode=Environment.BG_SKY
    var sky=Sky.new()
    var sm=ProceduralSkyMaterial.new()
    sm.sky_top_color=Color("#102b55")
    sm.sky_horizon_color=Color("#f18b70")
    sky.sky_material=sm
    env.sky=sky
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("#9fc9ff")
    env.ambient_light_energy=0.7
    env.glow_enabled=true
    envnode.environment=env
    add_child(envnode)
    var sun=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-48,-28,0)
    sun.shadow_enabled=true
    add_child(sun)
    box(Vector3(0,-.35,-130),Vector3(22,.5,340),Color("#202a3a"))
    box(Vector3(-13,-.2,-130),Vector3(5,.2,340),Color("#244d42"))
    box(Vector3(13,-.2,-130),Vector3(5,.2,340),Color("#244d42"))
    for z in range(10,-330,-12):
        box(Vector3(0,-.07,z),Vector3(.22,.04,5),Color("#e8f5ff"))
    for side in [-1,1]:
        box(Vector3(side*10.9,.2,-130),Vector3(.18,.55,340),Color("#13bdf5"))
        for z in range(0,-320,-28):
            box(Vector3(side*16,2,z),Vector3(1,4,1),Color("#176c5b"))
    for i in range(18):
        var z=-i*18.0
        box(Vector3(-19,4,z),Vector3(8,8+(i%4)*3,9),Color("#263a57"))
        box(Vector3(19,5,z-7),Vector3(9,10+(i%5)*2,10),Color("#34415d"))

func label(txt,size):
    var l=Label.new()
    l.text=txt
    l.add_theme_font_size_override("font_size",size)
    l.add_theme_color_override("font_color",Color.WHITE)
    return l

func build_ui():
    var layer=CanvasLayer.new()
    add_child(layer)
    var top=HBoxContainer.new()
    top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
    top.offset_left=20
    top.offset_top=16
    top.offset_right=-20
    layer.add_child(top)
    top.add_child(label("VELOCITY RUSH",25))
    var spacer=Control.new()
    spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
    top.add_child(spacer)
    speed_label=label("GARAGE",23)
    top.add_child(speed_label)
    var bottom=HBoxContainer.new()
    bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_left=18
    bottom.offset_right=-18
    bottom.offset_top=-105
    bottom.offset_bottom=-15
    bottom.alignment=BoxContainer.ALIGNMENT_CENTER
    bottom.add_theme_constant_override("separation",10)
    layer.add_child(bottom)
    for pair in [["◀","left"],["▶","right"],["NITRO","nitro"],["BRAKE","brake"],["ACCEL","gas"]]:
        var b=Button.new()
        b.text=pair[0]
        b.custom_minimum_size=Vector2(75,68)
        b.button_down.connect(func(): controls[pair[1]]=true)
        b.button_up.connect(func(): controls[pair[1]]=false)
        bottom.add_child(b)
    garage=PanelContainer.new()
    garage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    garage.custom_minimum_size=Vector2(540,300)
    garage.position=Vector2(-270,-150)
    var style=StyleBoxFlat.new()
    style.bg_color=Color(0.025,0.05,0.1,.97)
    style.border_color=Color("#16c8f5")
    style.set_border_width_all(2)
    style.set_corner_radius_all(18)
    garage.add_theme_stylebox_override("panel",style)
    layer.add_child(garage)

func show_garage():
    for child in garage.get_children(): child.queue_free()
    var col=VBoxContainer.new()
    col.add_theme_constant_override("separation",12)
    garage.add_child(col)
    var title=label("SELECT YOUR MACHINE",25)
    title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(title)
    var name=label(cars[selected].name,32)
    name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(name)
    var stats=label("%s CLASS  •  TOP SPEED %s KM/H" % [cars[selected].class,cars[selected].top],16)
    stats.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(stats)
    var row=HBoxContainer.new()
    row.alignment=BoxContainer.ALIGNMENT_CENTER
    col.add_child(row)
    var prev=Button.new()
    prev.text="‹ PREVIOUS"
    prev.pressed.connect(func(): selected=(selected+cars.size()-1)%cars.size(); show_garage())
    row.add_child(prev)
    var next=Button.new()
    next.text="NEXT ›"
    next.pressed.connect(func(): selected=(selected+1)%cars.size(); show_garage())
    row.add_child(next)
    var start=Button.new()
    start.text="START OFFLINE RACE"
    start.custom_minimum_size=Vector2(0,52)
    start.pressed.connect(start_race)
    col.add_child(start)
    var note=label("Online multiplayer is planned for a later server milestone.",12)
    note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    col.add_child(note)

func start_race():
    garage.hide()
    player=CAR.new()
    player.setup(cars[selected],true)
    add_child(player)
    player.position=Vector3(0,0,4)
    var cam=Camera3D.new()
    cam.current=true
    cam.position=Vector3(0,5.5,12)
    cam.rotation_degrees=Vector3(-15,0,0)
    player.add_child(cam)
    for i in range(3):
        var r=CAR.new()
        r.setup(cars[(i+1)%cars.size()],false)
        add_child(r)
        r.position=Vector3((i-1)*4.2,0,-22-i*23)
        r.ai_speed=38.0+i*3.0
        rivals.append(r)
    race=true

func _process(delta):
    if race and is_instance_valid(player):
        player.throttle=float(controls.gas or Input.is_action_pressed("ui_up"))-float(controls.brake or Input.is_action_pressed("ui_down"))
        player.steer=float(controls.right or Input.is_action_pressed("ui_right"))-float(controls.left or Input.is_action_pressed("ui_left"))
        player.boost=controls.nitro
        for r in rivals: r.ai_tick(delta)
        speed_label.text="%03d KM/H" % int(player.speed*3.6)
        player.position.x=clampf(player.position.x,-8,8)
