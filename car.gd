extends CharacterBody3D
var spec={}
var is_player=false
var throttle=0.0
var steer=0.0
var boost=false
var speed=0.0
var ai_speed=40.0
var wheels=[]
func setup(data,is_human):
    spec=data
    is_player=is_human
    build_car()
func build_car():
    var collider=CollisionShape3D.new()
    var body_shape=BoxShape3D.new()
    body_shape.size=Vector3(1.9,1.0,4.0)
    collider.shape=body_shape
    collider.position=Vector3(0,0.9,0)
    add_child(collider)
    var paint=StandardMaterial3D.new()
    paint.albedo_color=spec.paint
    paint.metallic=.72
    paint.roughness=.22
    paint.clearcoat_enabled=true
    paint.clearcoat=0.8
    var glass=StandardMaterial3D.new()
    glass.albedo_color=Color("#102b43")
    glass.metallic=.45
    glass.roughness=.12
    var rubber=StandardMaterial3D.new()
    rubber.albedo_color=Color("#090d14")
    var lamp=StandardMaterial3D.new()
    lamp.albedo_color=Color("#b9f5ff")
    lamp.emission_enabled=true
    lamp.emission=Color("#5deaff")
    lamp.emission_energy_multiplier=2.0
    part(Vector3(0,.72,0),Vector3(1.95,.48,4.1),paint)
    part(Vector3(0,1,-1.25),Vector3(1.82,.26,1.35),paint)
    part(Vector3(0,1.34,.25),Vector3(1.48,.68,1.72),glass)
    part(Vector3(0,1.72,.32),Vector3(1.35,.12,1.25),paint)
    part(Vector3(0,.48,-2.12),Vector3(2.15,.12,.36),rubber)
    part(Vector3(0,1.55,1.78),Vector3(2,.1,.34),paint)
    for side in [-1,1]:
        part(Vector3(side*.68,.91,-1.96),Vector3(.46,.12,.08),lamp)
        part(Vector3(side*.68,.91,2.07),Vector3(.42,.12,.08),lamp)
        part(Vector3(side*.98,.53,.1),Vector3(.12,.18,2.6),rubber)
        for z in [-1.35,1.35]:
            var w=MeshInstance3D.new()
            var wm=CylinderMesh.new()
            wm.top_radius=.43
            wm.bottom_radius=.43
            wm.height=.28
            w.mesh=wm
            w.material_override=rubber
            w.rotation_degrees.z=90
            w.position=Vector3(side*1.02,.48,z)
            add_child(w)
            wheels.append(w)
            var hub=MeshInstance3D.new()
            var hm=CylinderMesh.new()
            hm.top_radius=.22
            hm.bottom_radius=.22
            hm.height=.3
            hub.mesh=hm
            var hmat=StandardMaterial3D.new()
            hmat.albedo_color=Color("#a8d9ec")
            hmat.metallic=.85
            hub.material_override=hmat
            hub.rotation_degrees.z=90
            hub.position=w.position
            add_child(hub)
func part(pos,size,material):
    var p=MeshInstance3D.new()
    var mesh=BoxMesh.new()
    mesh.size=size
    p.mesh=mesh
    p.material_override=material
    p.position=pos
    add_child(p)
func _physics_process(delta):
    if not is_player: return
    var target=throttle*float(spec.top)/3.6*float(spec.power)
    if boost and throttle>0: target*=1.3
    speed=move_toward(speed,target,22.0*delta)
    if abs(throttle)<.05: speed=move_toward(speed,0.0,7.0*delta)
    rotation.y+=steer*1.6*clampf(abs(speed)/16.0,.18,1.0)*delta*(1.0 if speed>=0 else -1.0)
    var fwd=-global_transform.basis.z
    velocity.x=fwd.x*speed
    velocity.z=fwd.z*speed
    velocity.y-=24.0*delta
    move_and_slide()
    for w in wheels: w.rotate_x(-speed*delta*1.6)
func ai_tick(delta):
    speed=move_toward(speed,ai_speed,12*delta)
    position.z-=speed*delta*.6
    position.x=lerpf(position.x,sin(Time.get_ticks_msec()*.0004+position.z)*2.5,delta*.8)
    if position.z>18: position.z=-125
