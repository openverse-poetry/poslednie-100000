extends Node3D
var hp=100
var food=50
var water=60
var ammo=12
var wood=0
var day=1
var zombies=[]
var player: CharacterBody3D
var camera_pivot: Node3D
var hud: Label
var yaw=0.0
var pitch=-0.2
func _ready():
    _world()
    _player()
    _ui()
    for i in range(7):
        _zombie(Vector3(randf_range(-18,18),1,randf_range(-18,18)))
    Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func _world():
    var env=WorldEnvironment.new()
    var e=Environment.new()
    e.background_mode=Environment.BG_SKY
    e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color=Color(0.5,0.55,0.52)
    env.environment=e
    add_child(env)
    var sun=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-50,-30,0)
    add_child(sun)
    _box(Vector3(0,-0.5,0),Vector3(100,1,100),Color(0.16,0.22,0.16))
    for i in range(40):
        var p=Vector3(randf_range(-45,45),0,randf_range(-45,45))
        if Vector2(p.x,p.z).length()<8: continue
        _box(p+Vector3(0,1.3,0),Vector3(0.7,2.6,0.7),Color(0.25,0.16,0.1))
        _box(p+Vector3(0,3.2,0),Vector3(3.2,3.5,3.2),Color(0.12,0.24,0.15))
    for i in range(9):
        _box(Vector3(randf_range(-30,30),1,randf_range(-30,30)),Vector3(4,2,4),Color(0.3,0.32,0.3))
func _box(p,size,color):
    var b=StaticBody3D.new()
    b.position=p
    var m=MeshInstance3D.new()
    var mesh=BoxMesh.new()
    mesh.size=size
    m.mesh=mesh
    var mat=StandardMaterial3D.new()
    mat.albedo_color=color
    m.material_override=mat
    b.add_child(m)
    var c=CollisionShape3D.new()
    var s=BoxShape3D.new()
    s.size=size
    c.shape=s
    b.add_child(c)
    add_child(b)
func _player():
    player=CharacterBody3D.new()
    player.position=Vector3(0,1,0)
    var m=MeshInstance3D.new()
    m.mesh=CapsuleMesh.new()
    player.add_child(m)
    var c=CollisionShape3D.new()
    c.shape=CapsuleShape3D.new()
    player.add_child(c)
    add_child(player)
    camera_pivot=Node3D.new()
    camera_pivot.position.y=0.6
    player.add_child(camera_pivot)
    var cam=Camera3D.new()
    cam.position=Vector3(0,2.2,5)
    cam.rotation_degrees.x=-12
    cam.current=true
    camera_pivot.add_child(cam)
func _zombie(p):
    var z=CharacterBody3D.new()
    z.position=p
    var m=MeshInstance3D.new()
    m.mesh=CapsuleMesh.new()
    var mat=StandardMaterial3D.new()
    mat.albedo_color=Color(0.35,0.48,0.24)
    m.material_override=mat
    z.add_child(m)
    var c=CollisionShape3D.new()
    c.shape=CapsuleShape3D.new()
    z.add_child(c)
    add_child(z)
    zombies.append(z)
func _ui():
    var layer=CanvasLayer.new()
    add_child(layer)
    var panel=PanelContainer.new()
    panel.position=Vector2(18,18)
    layer.add_child(panel)
    hud=Label.new()
    panel.add_child(hud)
    var help=Label.new()
    help.text="WASD движение | Shift бег | ЛКМ атака | E ресурсы | F час | Tab курсор | 1 еда | 2 вода"
    help.position=Vector2(18,860)
    layer.add_child(help)
    _refresh()
func _refresh():
    hud.text="ПОСЛЕДНИЕ 100 000 — 2089\nДень %d | Здоровье %d | Еда %d | Вода %d\nПатроны %d | Дерево %d | Заражённые %d" % [day,hp,food,water,ammo,wood,zombies.size()]
func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
        yaw-=event.relative.x*0.0025
        pitch=clamp(pitch-event.relative.y*0.0025,-0.8,0.3)
        player.rotation.y=yaw
        camera_pivot.rotation.x=pitch
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_TAB:
            Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if Input.mouse_mode==Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
        elif event.keycode==KEY_E:
            wood+=randi_range(1,4)
        elif event.keycode==KEY_F:
            day+=1
            food=maxi(0,food-2)
            water=maxi(0,water-2)
            if food==0 or water==0: hp=maxi(0,hp-8)
        elif event.keycode==KEY_1 and food>0:
            food-=1
            hp=mini(100,hp+12)
        elif event.keycode==KEY_2 and water>0:
            water-=1
    if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
        _attack()
    _refresh()
func _attack():
    if ammo<=0: return
    ammo-=1
    var nearest=3.5
    var target=null
    for z in zombies:
        if not is_instance_valid(z): continue
        var d=player.global_position.distance_to(z.global_position)
        if d<nearest:
            nearest=d
            target=z
    if target:
        zombies.erase(target)
        target.queue_free()
func _physics_process(delta):
    var v=Vector2(Input.get_action_strength("move_right")-Input.get_action_strength("move_left"),Input.get_action_strength("move_back")-Input.get_action_strength("move_forward")).normalized()
    var dir=(player.transform.basis*Vector3(v.x,0,v.y)).normalized()
    var speed=9.0 if Input.is_key_pressed(KEY_SHIFT) else 5.5
    player.velocity.x=dir.x*speed
    player.velocity.z=dir.z*speed
    player.velocity.y-=20*delta
    player.move_and_slide()
    for z in zombies:
        if not is_instance_valid(z): continue
        var offset=player.global_position-z.global_position
        if offset.length()<22 and offset.length()>1.4:
            z.velocity=offset.normalized()*1.5
            z.move_and_slide()
        elif offset.length()<=1.4:
            hp=maxi(0,hp-1)
    _refresh()
func _enter_tree():
    for pair in [["move_forward",KEY_W],["move_back",KEY_S],["move_left",KEY_A],["move_right",KEY_D]]:
        if not InputMap.has_action(pair[0]): InputMap.add_action(pair[0])
        var key=InputEventKey.new()
        key.physical_keycode=pair[1]
        InputMap.action_add_event(pair[0],key)
