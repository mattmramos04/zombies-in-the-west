extends Node

const SAVE_PATH := "user://campaign.cfg"
const FINAL_LEVEL := 5
const MAX_UPGRADE_LEVEL := 3
const DEFAULT_UPGRADES := {"brains": 1, "health": 1, "damage": 1}
const GameAudio = preload("res://Scenes/GameAudio.gd")

@onready var audio := GameAudio.new()

var cleared_level := 0
var _upgrades := DEFAULT_UPGRADES.duplicate()

func _ready() -> void:
	add_child(audio)
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) != OK:
		return
	cleared_level = clampi(int(save.get_value("campaign", "cleared_level", 0)), 0, FINAL_LEVEL)
	for building in _upgrades:
		_upgrades[building] = clampi(
			int(save.get_value("upgrades", building, 1)), 1, MAX_UPGRADE_LEVEL
		)

func is_unlocked(level: int) -> bool:
	return level >= 1 and level <= mini(cleared_level + 1, FINAL_LEVEL)

func starting_upgrades() -> Dictionary:
	return _upgrades.duplicate()

func record_win(level: int, raid_upgrades: Dictionary) -> Error:
	if not is_unlocked(level):
		return OK
	var highest_clear := maxi(cleared_level, level)
	if highest_clear == cleared_level and raid_upgrades == _upgrades:
		return OK
	cleared_level = highest_clear
	for building in _upgrades:
		_upgrades[building] = maxi(_upgrades[building], raid_upgrades[building])
	return _write_save(cleared_level, _upgrades)

func reset_campaign() -> Error:
	var fresh_upgrades := DEFAULT_UPGRADES.duplicate()
	var result := _write_save(0, fresh_upgrades)
	if result == OK:
		cleared_level = 0
		_upgrades = fresh_upgrades
	return result

func _write_save(level: int, upgrades: Dictionary) -> Error:
	var save := ConfigFile.new()
	save.set_value("campaign", "cleared_level", level)
	for building in upgrades:
		save.set_value("upgrades", building, upgrades[building])
	var temp_path := SAVE_PATH + ".tmp"
	var result := save.save(temp_path)
	if result != OK:
		return result
	return DirAccess.rename_absolute(temp_path, SAVE_PATH)
