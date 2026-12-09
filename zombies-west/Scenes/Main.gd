extends Node2D

const RaidHud = preload("res://Scenes/RaidHud.tscn")
const Runner = preload("res://Scenes/Runner.tscn")
const Grunt = preload("res://Scenes/Grunt.tscn")
const TownBuilding = preload("res://Scenes/TownBuilding.tscn")
const TOWN_ART: Array[Texture2D] = [
	preload("res://Assets/map_marker1.png"),
	preload("res://Assets/map_marker3.png"),
	preload("res://Assets/map_marker2.png"),
	preload("res://Assets/map_marker1.png"),
	preload("res://Assets/map_marker3.png"),
]
const TOWN_ROWS: Array[float] = [325.0, 245.0, 505.0, 375.0, 300.0]
const LEVEL_SELECT := "res://Scenes/LevelSelect.tscn"
const BASE_UPGRADE_COST := {"brains": 40, "health": 50, "damage": 50}
const HEALTH_UPGRADE_PERCENT := 40
const DAMAGE_UPGRADE_PERCENT := 30

enum Unit { WALKER, RUNNER, GRUNT }

@onready var currency_label: Label = $CanvasLayer/CurrencyLabel
@onready var upgrade_panel = $CanvasLayer/UpgradePanel
@onready var upgrade_title = $CanvasLayer/UpgradePanel/VBoxContainer/Label
@onready var upgrade_description = $CanvasLayer/UpgradePanel/VBoxContainer/Label2
@onready var upgrade_button = $CanvasLayer/UpgradePanel/VBoxContainer/Button
@onready var raid_hud := RaidHud.instantiate()
@onready var unit_scenes: Array[PackedScene] = [zombie_scene, Runner, Grunt]
@onready var unit_costs: Array[int] = [zombie_cost, 22, 32]

var selected_building: String = "brains"
var upgrades: Dictionary

@export var zombie_scene: PackedScene
@export var starting_currency: int = 80
@export var currency_regen_rate: int = 3
@export var zombie_cost: int = 15
@export var raid_duration: float = 180.0
@export var tower_health: int = 50
@export var tower_damage: int = 5
@export var level_number: int = 1
@export_file("*.tscn") var next_level: String

var current_currency: int = 0
var drop_zone: Rect2 = Rect2(0, 0, 250, 720) # A 250px wide spawn area on the left
var time_passed: float = 0.0
var time_left: float
var selected_unit := Unit.WALKER
var town_building: Node2D

func _ready() -> void:
	Campaign.audio.play_raid_music()
	upgrades = Campaign.starting_upgrades()
	$CanvasLayer.add_child(raid_hud)
	raid_hud.get_node("%LevelIndicator").text = "Level %d" % level_number
	$CanvasLayer.move_child($CanvasLayer/PauseMenu, -1)
	raid_hud.get_node("%Retry").pressed.connect(_retry_raid)
	raid_hud.get_node("%LevelSelect").pressed.connect(_open_level_select)
	raid_hud.get_node("%NextLevel").pressed.connect(_open_next_level)
	raid_hud.get_node("%NoticeTimer").timeout.connect(raid_hud.get_node("%Notice").hide)
	_setup_unit_buttons()
	for tower in get_tree().get_nodes_in_group("defender"):
		tower.configure_stats(tower_health, tower_damage)
	_add_town_building()
	time_left = raid_duration
	current_currency = starting_currency
	update_currency_ui()
	_update_raid_hud(get_tree().get_node_count_in_group("defender"))

func _add_town_building() -> void:
	var index := level_number - 1
	var art := TOWN_ART[index]
	town_building = TownBuilding.instantiate()
	town_building.position = Vector2(1080.0, TOWN_ROWS[index])
	town_building.max_health = 160 + 40 * level_number
	var sprite: Sprite2D = town_building.get_node("Sprite2D")
	sprite.texture = art
	sprite.scale = Vector2.ONE * (122.0 / maxf(art.get_width(), art.get_height()))
	add_child(town_building)

func _setup_unit_buttons() -> void:
	var unit_names := ["Walker", "Runner", "Grunt"]
	for index in range(unit_names.size()):
		var unit_name: String = unit_names[index]
		var button: Button = raid_hud.get_node("%" + unit_name)
		button.text = "%s · %d Brains" % [unit_name, unit_costs[index]]
		button.pressed.connect(func(): selected_unit = index as Unit)

func _process(delta: float) -> void:
	var defenders_left := get_tree().get_node_count_in_group("defender")
	time_left = maxf(0.0, time_left - delta)
	_update_raid_hud(defenders_left)
	if defenders_left == 0:
		_finish_raid(true)
		return
	if time_left == 0.0:
		_finish_raid(false)
		return

	# Passively regenerate currency over time
	time_passed += delta
	if time_passed >= 1.0:
		current_currency += _brains_per_second()
		update_currency_ui()
		time_passed = 0.0

func _update_raid_hud(defenders_left: int) -> void:
	var seconds := ceili(time_left)
	var towers_left := defenders_left
	var town_status := "DOWN"
	if is_instance_valid(town_building):
		towers_left -= 1
		town_status = "%d HP" % maxi(town_building.current_health, 0)
	raid_hud.get_node("%RaidStatus").text = "%d:%02d   |   TOWERS: %d   |   TOWN: %s" % [
		floori(seconds / 60.0), seconds % 60, towers_left, town_status
	]

func _finish_raid(won: bool) -> void:
	upgrade_panel.hide()
	raid_hud.get_node("%Notice").hide()
	$CanvasLayer/PauseMenu.set_process_unhandled_key_input(false)
	var title := "Time's up"
	var detail := "The defenses are still standing. Buy upgrades here\nor earn them by replaying an earlier raid."
	if won:
		title = "Raid won"
		if level_number == Campaign.FINAL_LEVEL:
			title = "Congratulations! You beat the final raid."
		detail = "All towers and the town building destroyed."
		if Campaign.record_win(level_number, upgrades) != OK:
			detail = "Progress saved for this session only."
	raid_hud.get_node("%ResultTitle").text = title
	raid_hud.get_node("%ResultDetail").text = detail
	raid_hud.get_node("%NextLevel").visible = won and not next_level.is_empty()
	raid_hud.get_node("%Results").show()
	raid_hud.get_node("%Retry").grab_focus()
	get_tree().paused = true

func _retry_raid() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _open_level_select() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVEL_SELECT)

func _open_next_level() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(next_level)

func _show_insufficient_brains() -> void:
	raid_hud.get_node("%Notice").show()
	raid_hud.get_node("%NoticeTimer").start()

func update_currency_ui() -> void:
	currency_label.text = "BRAINS: " + str(current_currency) + " 🧠"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if drop_zone.has_point(event.position):
			_attempt_spawn(event.position)

func _attempt_spawn(spawn_pos: Vector2) -> void:
	var cost := unit_costs[selected_unit]
	if current_currency >= cost:
		current_currency -= cost
		update_currency_ui()

		var zombie = unit_scenes[selected_unit].instantiate()

		# Apply upgrades before the zombie enters the scene
		zombie.max_health = _buffed_stat(zombie.max_health, "health", HEALTH_UPGRADE_PERCENT)
		zombie.attack_damage = _buffed_stat(zombie.attack_damage, "damage", DAMAGE_UPGRADE_PERCENT)

		add_child(zombie)
		zombie.global_position = spawn_pos
	else:
		_show_insufficient_brains()

func _on_close_button_pressed() -> void:
	upgrade_panel.hide()

func update_upgrade_panel() -> void:
	var level: int = upgrades[selected_building]
	var description := ""
	var title := ""
	var at_cap := level >= Campaign.MAX_UPGRADE_LEVEL
	match selected_building:
		"brains":
			title = "BRAIN PIT"
			description = "%d Brains/sec" % _brains_per_second()
			if not at_cap:
				description += " · Next: %d Brains/sec" % (_brains_per_second() + 1)
		"health":
			title = "MUTATION HUT"
			description = _upgrade_description(level, HEALTH_UPGRADE_PERCENT, "HP", at_cap)
		"damage":
			title = "WAR SHRINE"
			description = _upgrade_description(level, DAMAGE_UPGRADE_PERCENT, "damage", at_cap)
	upgrade_title.text = "%s - LEVEL %d" % [title, level]
	upgrade_description.text = description
	upgrade_button.disabled = at_cap
	upgrade_button.text = "MAX LEVEL" if at_cap else "UPGRADE - %d BRAINS" % _upgrade_cost()

func _upgrade_description(level: int, percent: int, stat: String, at_cap: bool) -> String:
	var description := "+%d%% %s" % [(level - 1) * percent, stat]
	if not at_cap:
		description += " · Next: +%d%%" % (level * percent)
	return description

func _upgrade_cost() -> int:
	return BASE_UPGRADE_COST[selected_building] + (upgrades[selected_building] - 1) * 30

func _brains_per_second() -> int:
	return currency_regen_rate + upgrades["brains"] - 1

func _buffed_stat(base: int, building: String, percent: int) -> int:
	return roundi(base * (1.0 + (upgrades[building] - 1) * percent / 100.0))

func _on_upgrade_button_pressed() -> void:
	if upgrades[selected_building] >= Campaign.MAX_UPGRADE_LEVEL:
		return
	var cost := _upgrade_cost()
	if current_currency < cost:
		_show_insufficient_brains()
		return

	current_currency -= cost
	upgrades[selected_building] += 1
	update_currency_ui()
	update_upgrade_panel()


func add_brains(amount: int) -> void:
	current_currency += amount
	update_currency_ui()

func _on_building_button_pressed() -> void:
	selected_building = "brains"
	upgrade_panel.show()
	update_upgrade_panel()

func _on_mutation_hut_pressed() -> void:
	selected_building = "health"
	upgrade_panel.show()
	update_upgrade_panel()

func _on_war_shrine_pressed() -> void:
	selected_building = "damage"
	upgrade_panel.show()
	update_upgrade_panel()
