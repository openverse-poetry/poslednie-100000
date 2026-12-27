# Inventory system

The prototype uses a reusable 24-slot inventory in `scripts/systems/inventory_system.gd`.

## Current behavior

- Item definitions centralize display names and stack limits.
- Matching stacks fill before an empty slot is allocated.
- `add_item` returns the unplaced remainder when capacity is exhausted.
- `remove_item` is atomic: it does not consume anything if the requested amount is unavailable.
- Save data stores only item IDs and quantities; loading rejects unknown IDs and clamps quantities to valid stack limits.
- The inventory is serialized inside the versioned local save file.

## Controls

- `I` toggles the inventory panel.
- `3` uses a bandage (+20 health).
- `4` consumes canned food (+15 food reserve).
- `5` drinks bottled water (+15 water reserve).
- `6` uses a medkit (+55 health and reduces infection).
- `L` transfers the legacy settlement resource counters to/from shared storage.

Loot containers add boards, canned food, ammunition and scrap to the inventory. The older survival counters remain in place for existing crafting and settlement mechanics while the item system is expanded incrementally.

## Automated tests

Run with Godot 4.3:

```sh
godot --headless --path . --script res://tests/test_inventory.gd
```

The test covers stack limits, overflow, removal, invalid item IDs and save/load sanitization.
