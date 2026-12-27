extends SceneTree

const Inventory = preload("res://scripts/systems/inventory_system.gd")

func _initialize() -> void:
    call_deferred("_run_tests")

func _run_tests() -> void:
    var inventory = Inventory.new(2)
    assert(inventory.add_item("wood", 55) == 0)
    assert(inventory.count_item("wood") == 55)
    assert(inventory.add_item("wood", 50) == 5)
    assert(inventory.remove_item("wood", 51))
    assert(inventory.count_item("wood") == 4)
    assert(not inventory.remove_item("wood", 5))
    assert(inventory.add_item("not_a_real_item", 3) == 3)
    assert(inventory.add_item("scrap", 40) == 0)
    assert(inventory.add_item("bandage", 1) == 1)
    var serialized = inventory.to_save_data()
    var restored = Inventory.new(2)
    restored.from_save_data(serialized)
    assert(restored.count_item("wood") == 4)
    assert(restored.count_item("scrap") == 40)
    assert(restored.count_item("bandage") == 0)
    restored.from_save_data([{"id":"ammo","amount":12},{"id":"unknown","amount":99},{"id":"water","amount":-4}])
    assert(restored.count_item("ammo") == 12)
    assert(restored.count_item("unknown") == 0)
    assert(restored.count_item("water") == 0)
    print("Inventory tests passed.")
    quit(0)
