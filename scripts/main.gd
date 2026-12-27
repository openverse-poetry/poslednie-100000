extends Node3D

# ПОСЛЕДНИЕ 100 000 — playable prototype systems.
const SAVE_PATH := "user://last100000_save.json"
const InventorySystemScript = preload("res://scripts/systems/inventory_system.gd")
const WORLD_LIMIT := 48.0
var hp := 100
var food := 75
var water := 75
var ammo := 12
var reserve_ammo := 36
var medkits := 1
var infection := 0
var bandages := 2
var clean_water := 0
var seeds := 3
var crops := 0
var traps := 0
var experience := 0
var player_level := 1
var wood := 0
var stamina := 100.0
var day := 1
var state_name := "Новый союз"
var name_input: LineEdit
var zombies: Array[CharacterBody3D] = []
var survivors: Array[CharacterBody3D] = []
var population := 1
var morale := 70
var reputation := 0
var quests_completed := 0
var quest_active := true
var inventory = InventorySystemScript.new(24)
var inventory_open := false
var inventory_panel: Label
var player: CharacterBody3D
var camera_pivot: Node3D
var hud: Label
var notice: Label
var yaw := 0.0
var pitch := -0.2
var elapsed := 0.0
var notice_time := 0.0
var bite_cooldown := 0.0
var infection_damage_timer := 0.0
var world_clock := 8.0
var weather_state := "Ясно"
var weather_timer := 0.0
var noise_timer := 0.0
var dodge_cooldown := 0.0
var crouching := false
var storage_wood := 0
var storage_food := 0
var storage_water := 0
var dead := false
var buildings: Array[Node3D] = []
var resource_nodes: Array[Node3D] = []
var farm_plots: Array[Node3D] = []
var trap_nodes: Array[Node3D] = []
var survivor_names := ["Анна", "Марк", "Ирина", "Данила", "София", "Лев", "Мира", "Тимур", "Ева", "Роман"]
var survivor_roles := ["Медик", "Строитель", "Разведчик", "Фермер", "Механик"]

func _enter_tree() -> void:
    _bind_key("move_forward", KEY_W)
    _bind_key("move_back", KEY_S)
    _bind_key("move_left", KEY_A)
    _bind_key("move_right", KEY_D)

func _bind_key(action: String, keycode: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    InputMap.action_add_event(action, event)

func _ready() -> void:
    randomize()
    _world()
    _player()
    inventory.add_item("bandage", 2)
    inventory.add_item("canned_food", 2)
    inventory.add_item("water", 2)
    inventory.add_item("ammo", 12)
    _ui()
    for i in range(9):
        _zombie(Vector3(randf_range(-24, 24), 1, randf_range(-24, 24)))
    for i in range(10):
        _survivor(Vector3(randf_range(-30, 30), 1, randf_range(-30, 30)))
    for i in range(18):
        var p := Vector3(randf_range(-42, 42), 0, randf_range(-42, 42))
        if Vector2(p.x, p.z).length() > 9:
            _resource(p)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _message("2089 год. Найдите припасы и продержитесь до рассвета.")

func _world() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.42, 0.48, 0.46)
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.shadow_enabled = true
    add_child(sun)
    _box(Vector3(0, -0.5, 0), Vector3(100, 1, 100), Color(0.16, 0.22, 0.16))
    for i in range(48):
        var p := Vector3(randf_range(-45, 45), 0, randf_range(-45, 45))
        if Vector2(p.x, p.z).length() < 8:
            continue
        _box(p + Vector3(0, 1.2, 0), Vector3(0.65, 2.4, 0.65), Color(0.24, 0.15, 0.1))
        _box(p + Vector3(0, 3.0, 0), Vector3(3.0, 3.2, 3.0), Color(0.1, 0.22, 0.13))
    for i in range(10):
        _box(Vector3(randf_range(-34, 34), 1, randf_range(-34, 34)), Vector3(4, 2, 4), Color(0.29, 0.31, 0.3))

func _box(p: Vector3, size: Vector3, color: Color) -> StaticBody3D:
    var body := StaticBody3D.new()
    body.position = p
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh_instance.material_override = material
    body.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    add_child(body)
    return body

func _player() -> void:
    player = CharacterBody3D.new()
    player.name = "Survivor"
    player.position = Vector3(0, 1, 0)
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.mesh = CapsuleMesh.new()
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.22, 0.34, 0.42)
    mesh_instance.material_override = material
    player.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.height = 1.8
    shape.radius = 0.42
    collision.shape = shape
    player.add_child(collision)
    add_child(player)
    camera_pivot = Node3D.new()
    camera_pivot.position.y = 0.65
    player.add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 2.1, 5.2)
    camera.rotation_degrees.x = -14
    camera.current = true
    camera_pivot.add_child(camera)

func _zombie(p: Vector3) -> void:
    var z := CharacterBody3D.new()
    z.position = p
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.mesh = CapsuleMesh.new()
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.35, 0.48, 0.24)
    mesh_instance.material_override = material
    z.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.height = 1.9
    shape.radius = 0.45
    collision.shape = shape
    z.add_child(collision)
    add_child(z)
    zombies.append(z)

func _survivor(p: Vector3) -> void:
    var npc := CharacterBody3D.new()
    npc.name = "SurvivorNPC"
    npc.position = p
    var mesh_instance := MeshInstance3D.new()
    mesh_instance.mesh = CapsuleMesh.new()
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.25, 0.48, 0.68)
    mesh_instance.material_override = material
    npc.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.height = 1.8
    shape.radius = 0.4
    collision.shape = shape
    npc.add_child(collision)
    add_child(npc)
    npc.set_meta("npc_name", survivor_names[randi() % survivor_names.size()])
    npc.set_meta("role", survivor_roles[randi() % survivor_roles.size()])
    npc.set_meta("wander_target", p)
    survivors.append(npc)

func _resource(p: Vector3) -> void:
    var node := _box(p + Vector3(0, 0.55, 0), Vector3(0.9, 1.1, 0.9), Color(0.42, 0.27, 0.13))
    node.name = "SupplyCrate"
    resource_nodes.append(node)

func _ui() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    layer.add_child(panel)
    hud = Label.new()
    hud.add_theme_font_size_override("font_size", 18)
    panel.add_child(hud)
    name_input = LineEdit.new()
    name_input.position = Vector2(18, 155)
    name_input.size = Vector2(360, 42)
    name_input.placeholder_text = "Введите название государства и нажмите Enter"
    name_input.visible = false
    name_input.text_submitted.connect(_set_state_name)
    layer.add_child(name_input)
    inventory_panel = Label.new()
    inventory_panel.position = Vector2(18, 210)
    inventory_panel.add_theme_font_size_override("font_size", 16)
    inventory_panel.visible = false
    layer.add_child(inventory_panel)
    notice = Label.new()
    notice.position = Vector2(18, 110)
    notice.add_theme_font_size_override("font_size", 18)
    layer.add_child(notice)
    var help := Label.new()
    help.text = "WASD движение | Shift бег | Мышь обзор | ЛКМ атака | E обыск | I инвентарь | 3 бинт | 4 еда | 5 вода | 6 аптечка | L склад | R рекрут | B строить | H ремонт | F5/F9 сохранение"
    help.position = Vector2(18, 850)
    layer.add_child(help)
    _refresh()

func _refresh() -> void:
    if inventory_panel:
        inventory_panel.visible = inventory_open
        inventory_panel.text = "ИНВЕНТАРЬ (I)\n" + inventory.describe() if inventory_open else ""
    if hud:
        hud.text = "ПОСЛЕДНИЕ 100 000 — 2089\nГосударство: %s\nДень %d | HP %d | Энергия %d | Еда %d | Вода %d\nЖители %d | Мораль %d | Репутация %d\nПатроны %d/%d | Аптечки %d | Инфекция %d%% | Дерево %d | Заражённые %d | Укрытия %d" % [state_name, day, hp, int(stamina), food, water, population, morale, reputation, ammo, reserve_ammo, medkits, infection, wood, zombies.size(), buildings.size()]

func _message(value: String) -> void:
    if notice:
        notice.text = value
        notice_time = 3.0

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not dead:
        yaw -= event.relative.x * 0.0025
        pitch = clamp(pitch - event.relative.y * 0.0025, -0.8, 0.3)
        player.rotation.y = yaw
        camera_pivot.rotation.x = pitch
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_G:
                name_input.visible = not name_input.visible
                if name_input.visible:
                    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
                    name_input.text = state_name
                    name_input.grab_focus()
                else:
                    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
            KEY_TAB:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
            KEY_E:
                _loot()
            KEY_R:
                _recruit_survivor()
            KEY_B:
                _build()
            KEY_F:
                _advance_day()
            KEY_1:
                if food > 0 and hp > 0:
                    food -= 1
                    hp = mini(100, hp + 15)
            KEY_2:
                if clean_water > 0:
                    clean_water -= 1
                    water = mini(100, water + 15)
                    _message("Вы выпили очищенную воду.")
                elif water > 0:
                    water -= 1
                    hp = mini(100, hp + 3)
                    _message("Вы выпили сырую воду.")
            KEY_Q:
                _reload()
            KEY_C:
                _craft_medkit()
            KEY_3:
                _use_inventory_supply("bandage")
            KEY_4:
                _use_inventory_supply("canned_food")
            KEY_5:
                _use_inventory_supply("water")
            KEY_6:
                _use_inventory_supply("medkit")
            KEY_H:
                _repair_nearest()
            KEY_V:
                _use_bandage()
            KEY_P:
                _purify_water()
            KEY_O:
                _cook_food()
            KEY_N:
                _plant_crop()
            KEY_M:
                _harvest_crop()
            KEY_X:
                _place_trap()
            KEY_T:
                _sleep()
            KEY_J:
                _trade()
            KEY_K:
                _daily_quest()
            KEY_SPACE:
                _dodge()
            KEY_Z:
                _melee_attack()
            KEY_U:
                _toggle_crouch()
            KEY_I:
                inventory_open = not inventory_open
                _message("Инвентарь открыт." if inventory_open else "Инвентарь закрыт.")
            KEY_L:
                _use_storage()
            KEY_Y:
                _whistle()
            KEY_F5:
                _save_game()
            KEY_F9:
                _load_game()
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not dead:
        _attack()
    _refresh()

func _set_state_name(value: String) -> void:
    var cleaned := value.strip_edges()
    if cleaned.is_empty():
        _message("Название не может быть пустым.")
        return
    state_name = cleaned.left(32)
    name_input.visible = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _message("Новое название государства: %s" % state_name)
    _refresh()

func _recruit_survivor() -> void:
    var nearest: CharacterBody3D = null
    var best := 3.5
    for npc in survivors:
        if not is_instance_valid(npc):
            continue
        var distance := player.global_position.distance_to(npc.global_position)
        if distance < best:
            best = distance
            nearest = npc
    if nearest == null:
        _message("Рядом нет выживших. Ищите людей в синей одежде.")
        return
    survivors.erase(nearest)
    nearest.queue_free()
    population += 1
    morale = mini(100, morale + 5)
    reputation += 2
    _message("%s (%s) вступил в общину. Население: %d" % [str(nearest.get_meta("npc_name", "Выживший")), str(nearest.get_meta("role", "Житель")), population])
    _refresh()

func _loot() -> void:
    var nearest: Node3D = null
    var best := 3.0
    for node in resource_nodes:
        if not is_instance_valid(node):
            continue
        var distance := player.global_position.distance_to(node.global_position)
        if distance < best:
            best = distance
            nearest = node
    if nearest:
        resource_nodes.erase(nearest)
        nearest.queue_free()
        var found_wood := randi_range(2, 5)
        var found_food := randi_range(1, 3)
        var found_ammo := randi_range(3, 8)
        wood += found_wood
        food += found_food
        reserve_ammo += found_ammo
        inventory.add_item("wood", found_wood)
        inventory.add_item("canned_food", found_food)
        inventory.add_item("ammo", found_ammo)
        inventory.add_item("scrap", randi_range(1, 3))
        _message("Ящик обыскан: ресурсы найдены.")
    else:
        _message("Рядом нет ящиков. Ищите коричневые контейнеры.")

func _build() -> void:
    if wood < 5:
        _message("Для баррикады нужно 5 дерева.")
        return
    var forward := -player.global_transform.basis.z
    var place := player.global_position + forward * 2.5
    place.y = 0.9
    var wall := _box(place, Vector3(2.8, 1.8, 0.35), Color(0.34, 0.22, 0.12))
    wall.name = "PlayerBarricade"
    wall.set_meta("durability", 60)
    buildings.append(wall)
    wood -= 5
    _message("Баррикада построена. Осталось дерева: %d" % wood)

func _reload() -> void:
    if ammo >= 12 or reserve_ammo <= 0:
        _message("Перезарядка не требуется или нет патронов в запасе.")
        return
    var loaded := mini(12 - ammo, reserve_ammo)
    ammo += loaded
    reserve_ammo -= loaded
    _message("Перезаряжено: %d. В запасе: %d" % [loaded, reserve_ammo])

func _craft_medkit() -> void:
    if wood < 2 or food < 1:
        _message("Для аптечки нужны 2 дерева и 1 еда (ткань и спирт заменены ресурсами прототипа).")
        return
    wood -= 2
    food -= 1
    medkits += 1
    _message("Собрана аптечка. Всего: %d" % medkits)

func _repair_nearest() -> void:
    var nearest: Node3D = null
    var best := 4.0
    for wall in buildings:
        if is_instance_valid(wall):
            var d := player.global_position.distance_to(wall.global_position)
            if d < best:
                best = d
                nearest = wall
    if nearest == null:
        _message("Рядом нет построек для ремонта.")
        return
    if wood < 2:
        _message("Для ремонта нужно 2 дерева.")
        return
    wood -= 2
    nearest.set_meta("durability", mini(100, int(nearest.get_meta("durability", 60)) + 25))
    _message("Баррикада укреплена. Прочность: %d/100" % int(nearest.get_meta("durability", 60)))

func _attack() -> void:
    if ammo <= 0:
        _message("Нет патронов.")
        return
    ammo -= 1
    noise_timer = 8.0
    var nearest: CharacterBody3D = null
    var best := 3.8
    for z in zombies:
        if not is_instance_valid(z):
            continue
        var distance := player.global_position.distance_to(z.global_position)
        if distance < best:
            best = distance
            nearest = z
    if nearest:
        zombies.erase(nearest)
        nearest.queue_free()
        experience += 5
        _check_level_up()
        _message("Заражённый остановлен: +5 XP.")
    else:
        _message("Выстрел в пустоту. Подойдите ближе.")

func _advance_day() -> void:
    day += 1
    food = maxi(0, food - (2 + population))
    water = maxi(0, water - (2 + population))
    if food == 0 or water == 0:
        morale = maxi(0, morale - 12)
    if medkits > 0 and hp <= 55:
        medkits -= 1
        hp = mini(100, hp + 35)
        infection = maxi(0, infection - 10)
        _message("Жители оказали первую помощь: использована аптечка.")
    else:
        morale = mini(100, morale + 4)
    stamina = minf(100.0, stamina + 20.0)
    if food == 0:
        hp = maxi(0, hp - 10)
    if water == 0:
        hp = maxi(0, hp - 12)
    if day % 2 == 0:
        _zombie(Vector3(randf_range(-35, 35), 1, randf_range(-35, 35)))
    for plot in farm_plots:
        if is_instance_valid(plot):
            var growth_gain := 2 if weather_state == "Дождь" else 1
            plot.set_meta("growth", int(plot.get_meta("growth", 0)) + growth_gain)
    _check_death()
    _message("Наступил день %d. Запасы уменьшаются." % day)

func _process(delta: float) -> void:
    if dead:
        return
    elapsed += delta
    world_clock = fmod(world_clock + delta * 0.08, 24.0)
    weather_timer += delta
    noise_timer = maxf(0.0, noise_timer - delta)
    dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
    if weather_timer >= 60.0:
        weather_timer = 0.0
        weather_state = ["Ясно", "Дождь", "Туман", "Холодный ветер"][randi() % 4]
        _message("Погода изменилась: %s" % weather_state)
    bite_cooldown = maxf(0.0, bite_cooldown - delta)
    notice_time = maxf(0.0, notice_time - delta)
    if notice_time == 0.0 and notice:
        notice.text = ""
    if elapsed >= 45.0:
        elapsed = 0.0
        _advance_day()
    infection_damage_timer += delta
    if infection >= 100 and infection_damage_timer >= 1.0:
        infection_damage_timer = 0.0
        hp = maxi(0, hp - 2)
        _check_death()
    _refresh()

func _physics_process(delta: float) -> void:
    if dead or not is_instance_valid(player):
        return
    var input_vector := Vector2(Input.get_action_strength("move_right") - Input.get_action_strength("move_left"), Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")).normalized()
    var direction := (player.transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var sprinting := Input.is_key_pressed(KEY_SHIFT) and stamina > 1.0 and input_vector.length() > 0.0
    var speed := 8.5 if sprinting else (2.2 if crouching else 5.0)
    if sprinting:
        stamina = maxf(0.0, stamina - 24.0 * delta)
    else:
        stamina = minf(100.0, stamina + 13.0 * delta)
    player.velocity.x = direction.x * speed
    player.velocity.z = direction.z * speed
    if not player.is_on_floor():
        player.velocity.y -= 22.0 * delta
    else:
        player.velocity.y = 0
    player.move_and_slide()
    player.global_position.x = clamp(player.global_position.x, -WORLD_LIMIT, WORLD_LIMIT)
    player.global_position.z = clamp(player.global_position.z, -WORLD_LIMIT, WORLD_LIMIT)
    for npc in survivors:
        if not is_instance_valid(npc):
            continue
        var target: Vector3 = npc.get_meta("wander_target", npc.global_position)
        if npc.global_position.distance_to(target) < 1.2 or randf() < 0.004:
            target = npc.global_position + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))
            target.x = clamp(target.x, -WORLD_LIMIT, WORLD_LIMIT)
            target.z = clamp(target.z, -WORLD_LIMIT, WORLD_LIMIT)
            npc.set_meta("wander_target", target)
        var stroll := Vector3(target.x - npc.global_position.x, 0, target.z - npc.global_position.z)
        npc.velocity.x = stroll.normalized().x * 1.0 if stroll.length() > 0.2 else 0.0
        npc.velocity.z = stroll.normalized().z * 1.0 if stroll.length() > 0.2 else 0.0
        if not npc.is_on_floor():
            npc.velocity.y -= 22.0 * delta
        else:
            npc.velocity.y = 0
        npc.move_and_slide()
    for z in zombies:
        if not is_instance_valid(z):
            continue
        var offset := player.global_position - z.global_position
        if not z.is_on_floor():
            z.velocity.y -= 22.0 * delta
        else:
            z.velocity.y = 0
        var detection_range := 14.0 if crouching else 28.0
        if weather_state == "Туман":
            detection_range *= 0.65
        if (offset.length() < detection_range or noise_timer > 0.0) and offset.length() > 1.25:
            var chase := Vector3(offset.x, 0, offset.z).normalized()
            z.velocity.x = chase.x * 1.65
            z.velocity.z = chase.z * 1.65
        elif offset.length() <= 1.25:
            z.velocity.x = 0
            z.velocity.z = 0
            if bite_cooldown <= 0.0:
                hp = maxi(0, hp - 8)
                infection = mini(100, infection + 3)
                bite_cooldown = 0.8
        z.move_and_slide()
        for trap in trap_nodes:
            if is_instance_valid(trap) and z.global_position.distance_to(trap.global_position) < 1.0:
                zombies.erase(z)
                trap_nodes.erase(trap)
                trap.queue_free()
                z.queue_free()
                traps = maxi(0, traps - 1)
                experience += 3
                _check_level_up()
                break
    _check_death()
    _refresh()


func _use_inventory_supply(item_id: String) -> void:
    if item_id == "bandage":
        if hp >= 100 or not inventory.remove_item("bandage", 1):
            _message("Нет бинта или здоровье уже полное.")
            return
        hp = mini(100, hp + 20)
        _message("Использован бинт: здоровье +20.")
    elif item_id == "canned_food":
        if not inventory.remove_item("canned_food", 1):
            _message("В инвентаре нет консервов.")
            return
        food += 15
        _message("Консервы съедены: запас еды +15.")
    elif item_id == "water":
        if not inventory.remove_item("water", 1):
            _message("В инвентаре нет бутылки воды.")
            return
        water += 15
        _message("Выпита вода: запас воды +15.")
    elif item_id == "medkit":
        if hp >= 100 or not inventory.remove_item("medkit", 1):
            _message("Нет аптечки или здоровье уже полное.")
            return
        hp = mini(100, hp + 55)
        infection = maxi(0, infection - 8)
        _message("Аптечка использована: здоровье +55, инфекция снижена.")
    _refresh()


func _use_bandage() -> void:
    if bandages <= 0 or hp >= 100:
        _message("Нет бинтов или ранений.")
        return
    bandages -= 1
    hp = mini(100, hp + 18)
    _message("Раны перевязаны: здоровье +18.")

func _purify_water() -> void:
    if water < 2:
        _message("Нужно 2 единицы сырой воды.")
        return
    water -= 2
    clean_water += 1
    _message("Вода очищена. Нажмите 2, чтобы выпить.")

func _cook_food() -> void:
    if food < 2 or wood < 1:
        _message("Для готовки нужны 2 еды и 1 дерево.")
        return
    food -= 2
    wood -= 1
    food += 4
    morale = mini(100, morale + 2)
    _message("Приготовлена горячая еда: чистый прирост +2 еды и +2 морали.")

func _plant_crop() -> void:
    if seeds <= 0 or wood < 1:
        _message("Для грядки нужны семена и 1 дерево.")
        return
    seeds -= 1
    wood -= 1
    var plot := _box(player.global_position + Vector3(0, -0.35, -2.0), Vector3(2.0, 0.25, 2.0), Color(0.25, 0.16, 0.08))
    plot.set_meta("growth", 0)
    farm_plots.append(plot)
    _message("Посажена грядка. Созревание — 3 игровых дня.")

func _harvest_crop() -> void:
    for plot in farm_plots:
        if is_instance_valid(plot) and int(plot.get_meta("growth", 0)) >= 3:
            farm_plots.erase(plot)
            plot.queue_free()
            food += 5
            seeds += 1
            crops += 1
            experience += 5
            _check_level_up()
            _message("Урожай собран: +5 еды, +1 семя.")
            return
    _message("Нет созревших грядок.")

func _place_trap() -> void:
    if wood < 3:
        _message("Для ловушки нужно 3 дерева.")
        return
    wood -= 3
    var trap := _box(player.global_position - player.global_transform.basis.z * 2.5 + Vector3(0, 0.12, 0), Vector3(1.3, 0.2, 1.3), Color(0.28, 0.25, 0.16))
    trap_nodes.append(trap)
    traps += 1
    _message("Ловушка установлена.")

func _sleep() -> void:
    if stamina >= 35.0:
        _message("Сон доступен при энергии ниже 35.")
        return
    stamina = 100.0
    hp = mini(100, hp + 10)
    _advance_day()
    world_clock = 7.0
    _message("Вы поспали до утра: энергия восстановлена.")

func _trade() -> void:
    if population < 2:
        _message("Для торговли нужна община из двух человек.")
    elif wood >= 3:
        wood -= 3
        food += 4
        reputation += 1
        _message("Обмен: 3 дерева на 4 еды.")
    else:
        _message("Торговцы предлагают 4 еды за 3 дерева.")

func _daily_quest() -> void:
    if crops >= 1 or reputation >= 5 or zombies.size() <= 5:
        quests_completed += 1
        experience += 15
        reputation += 3
        food += 5
        crops = 0
        _check_level_up()
        _message("Задание выполнено: +15 XP, +3 репутации, +5 еды.")
    else:
        _message("Задание: вырастите урожай, получите 5 репутации или сократите угрозу до 5 заражённых.")

func _dodge() -> void:
    if dodge_cooldown > 0.0 or stamina < 20.0:
        _message("Уклонение недоступно: нужна энергия или перезарядка.")
        return
    var direction := -player.global_transform.basis.z
    player.velocity.x = direction.x * 13.0
    player.velocity.z = direction.z * 13.0
    stamina -= 20.0
    dodge_cooldown = 2.0
    _message("Уклонение выполнено.")

func _check_level_up() -> void:
    while experience >= player_level * 25:
        experience -= player_level * 25
        player_level += 1
        hp = mini(100, hp + 10)
        stamina = 100.0
        _message("Новый уровень: %d." % player_level)


func _melee_attack() -> void:
    if stamina < 12.0:
        _message("Недостаточно энергии для удара.")
        return
    stamina -= 12.0
    var target: CharacterBody3D = null
    var nearest := 2.0
    for z in zombies:
        if is_instance_valid(z):
            var d := player.global_position.distance_to(z.global_position)
            if d < nearest:
                nearest = d
                target = z
    if target:
        zombies.erase(target)
        target.queue_free()
        experience += 4
        _check_level_up()
        _message("Заражённый убит в ближнем бою: +4 XP.")
    else:
        _message("В радиусе удара нет заражённых.")

func _toggle_crouch() -> void:
    crouching = not crouching
    _message("Вы %s. Шум и радиус обнаружения уменьшены." % ("присели" if crouching else "встали"))

func _use_storage() -> void:
    if wood > 0 or food > 0 or water > 0:
        storage_wood += wood
        storage_food += food
        storage_water += water
        wood = 0
        food = 0
        water = 0
        _message("Ресурсы помещены в общий склад поселения.")
    else:
        wood += storage_wood
        food += storage_food
        water += storage_water
        storage_wood = 0
        storage_food = 0
        storage_water = 0
        _message("Ресурсы забраны со склада.")

func _whistle() -> void:
    noise_timer = 3.0
    for npc in survivors:
        if is_instance_valid(npc):
            npc.set_meta("wander_target", player.global_position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)))
    _message("Свист: выжившие собираются рядом, но заражённые слышат звук.")

func _check_death() -> void:
    if hp <= 0 and not dead:
        dead = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        _message("Вы погибли. Нажмите F9, чтобы загрузить сохранение.")

func _save_game() -> void:
    var data := {
        "save_version": 1,
        "saved_at_unix": int(Time.get_unix_time_from_system()),
        "storage_wood": storage_wood, "storage_food": storage_food, "storage_water": storage_water,
        "crouching": crouching, "bandages": bandages, "clean_water": clean_water,
        "seeds": seeds, "crops": crops, "traps": traps, "experience": experience,
        "player_level": player_level, "weather_state": weather_state, "world_clock": world_clock,
        "hp": hp, "food": food, "water": water, "ammo": ammo, "reserve_ammo": reserve_ammo,
        "medkits": medkits, "infection": infection, "wood": wood, "stamina": stamina,
        "state_name": state_name, "population": population, "morale": morale,
        "reputation": reputation, "quests_completed": quests_completed, "day": day,
        "player_x": player.position.x, "player_y": player.position.y, "player_z": player.position.z, "inventory": inventory.to_save_data()
    }
    var temp_path := SAVE_PATH + ".tmp"
    var file := FileAccess.open(temp_path, FileAccess.WRITE)
    if file == null:
        _message("Не удалось создать временный файл сохранения.")
        return
    file.store_string(JSON.stringify(data))
    file.flush()
    file.close()
    var absolute_temp := ProjectSettings.globalize_path(temp_path)
    var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
    if FileAccess.file_exists(SAVE_PATH):
        var remove_error := DirAccess.remove_absolute(absolute_save)
        if remove_error != OK:
            DirAccess.remove_absolute(absolute_temp)
            _message("Не удалось заменить старое сохранение.")
            return
    var rename_error := DirAccess.rename_absolute(absolute_temp, absolute_save)
    if rename_error != OK:
        _message("Не удалось завершить сохранение.")
        return
    _message("Игра сохранена (версия данных 1).")


func _save_int(data: Dictionary, key: String, fallback: int, minimum: int, maximum: int) -> int:
    var value: Variant = data.get(key, fallback)
    if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
        return fallback
    return clampi(int(value), minimum, maximum)


func _save_float(data: Dictionary, key: String, fallback: float, minimum: float, maximum: float) -> float:
    var value: Variant = data.get(key, fallback)
    if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
        return fallback
    return clampf(float(value), minimum, maximum)


func _load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        _message("Сохранение не найдено. Нажмите F5 для сохранения.")
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        _message("Не удалось открыть сохранение.")
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        _message("Файл сохранения повреждён.")
        return
    var data: Dictionary = parsed
    # Saves without a version are treated as legacy version 1.
    var save_version := _save_int(data, "save_version", 1, 1, 999)
    if save_version > 1:
        _message("Сохранение создано более новой версией игры.")
        return

    inventory.from_save_data(data.get("inventory", []))\n    storage_wood = _save_int(data, "storage_wood", 0, 0, 1000000)
    storage_food = _save_int(data, "storage_food", 0, 0, 1000000)
    storage_water = _save_int(data, "storage_water", 0, 0, 1000000)
    crouching = bool(data.get("crouching", false))
    bandages = _save_int(data, "bandages", 2, 0, 999)
    clean_water = _save_int(data, "clean_water", 0, 0, 999999)
    seeds = _save_int(data, "seeds", 3, 0, 999999)
    crops = _save_int(data, "crops", 0, 0, 999999)
    traps = _save_int(data, "traps", 0, 0, 999999)
    experience = _save_int(data, "experience", 0, 0, 999999999)
    player_level = _save_int(data, "player_level", 1, 1, 100000)
    var saved_weather := str(data.get("weather_state", "Ясно"))
    weather_state = saved_weather if saved_weather in ["Ясно", "Дождь", "Туман", "Холодный ветер"] else "Ясно"
    world_clock = _save_float(data, "world_clock", 8.0, 0.0, 24.0)
    hp = _save_int(data, "hp", 100, 0, 100)
    food = _save_int(data, "food", 75, 0, 1000000)
    water = _save_int(data, "water", 75, 0, 1000000)
    ammo = _save_int(data, "ammo", 12, 0, 12)
    reserve_ammo = _save_int(data, "reserve_ammo", 36, 0, 1000000)
    medkits = _save_int(data, "medkits", 1, 0, 999999)
    infection = _save_int(data, "infection", 0, 0, 100)
    wood = _save_int(data, "wood", 0, 0, 1000000)
    stamina = _save_float(data, "stamina", 100.0, 0.0, 100.0)
    var saved_name := str(data.get("state_name", "Новый союз")).strip_edges()
    state_name = saved_name.left(32) if not saved_name.is_empty() else "Новый союз"
    population = _save_int(data, "population", 1, 1, 100000)
    morale = _save_int(data, "morale", 70, 0, 100)
    reputation = _save_int(data, "reputation", 0, -1000000, 1000000)
    quests_completed = _save_int(data, "quests_completed", 0, 0, 100000000)
    day = _save_int(data, "day", 1, 1, 100000000)
    player.position = Vector3(
        _save_float(data, "player_x", 0.0, -WORLD_LIMIT, WORLD_LIMIT),
        _save_float(data, "player_y", 1.0, 0.0, 100.0),
        _save_float(data, "player_z", 0.0, -WORLD_LIMIT, WORLD_LIMIT)
    )
    dead = hp <= 0
    if dead:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    else:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    _message("Сохранение загружено и проверено.")
    _refresh()
