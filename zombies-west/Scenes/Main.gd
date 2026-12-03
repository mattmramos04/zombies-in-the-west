extends Node2D

@onready var currency_label: Label = $CanvasLayer/CurrencyLabel
@onready var upgrade_panel = $CanvasLayer/UpgradePanel
@onready var upgrade_title = $CanvasLayer/UpgradePanel/VBoxContainer/Label
@onready var upgrade_description = $CanvasLayer/UpgradePanel/VBoxContainer/Label2
@onready var upgrade_button = $CanvasLayer/UpgradePanel/VBoxContainer/Button

var selected_building: String = "brains"

var mutation_level: int = 1
var mutation_upgrade_cost: int = 50

var war_shrine_level: int = 1
var war_shrine_upgrade_cost: int = 50

var brain_pit_level: int = 1
var brain_pit_upgrade_cost: int = 40

var zombie_health_bonus: int = 0
var zombie_damage_bonus: int = 0

@export var zombie_scene: PackedScene
@export var starting_currency: int = 80
@export var currency_regen_rate: int = 3
@export var zombie_cost: int = 15

var current_currency: int = 0
var drop_zone: Rect2 = Rect2(0, 0, 250, 720) # A 250px wide spawn area on the left
var time_passed: float = 0.0

func _ready() -> void:
	current_currency = starting_currency
	update_currency_ui()

func _process(delta: float) -> void:
	# Passively regenerate currency over time
	time_passed += delta
	if time_passed >= 1.0:
		current_currency += currency_regen_rate
		update_currency_ui()
		time_passed = 0.0
		# In a full game, you would update your UI label here:
		# $CanvasLayer/CurrencyLabel.text = "Infection: " + str(current_currency)

func update_currency_ui() -> void:
	currency_label.text = "BRAINS: " + str(current_currency) + " 🧠"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if drop_zone.has_point(event.position):
			_attempt_spawn(event.position)

func _attempt_spawn(spawn_pos: Vector2) -> void:
	if current_currency >= zombie_cost:
		current_currency -= zombie_cost
		update_currency_ui()

		var zombie = zombie_scene.instantiate()

		# Apply upgrades before the zombie enters the scene
		zombie.max_health += zombie_health_bonus
		zombie.attack_damage += zombie_damage_bonus

		add_child(zombie)
		zombie.global_position = spawn_pos
	else:
		print("Not enough Brains!")

func _on_close_button_pressed() -> void:
	upgrade_panel.hide()

func update_upgrade_panel() -> void:
	match selected_building:
		"brains":
			upgrade_title.text = "BRAIN PIT - LEVEL " + str(brain_pit_level)
			upgrade_description.text = "+" + str(currency_regen_rate) + " Brains/sec"
			upgrade_button.text = "UPGRADE - " + str(brain_pit_upgrade_cost) + " BRAINS"

		"health":
			upgrade_title.text = "MUTATION HUT - LEVEL " + str(mutation_level)
			upgrade_description.text = "Next upgrade: +15 Zombie HP"
			upgrade_button.text = "UPGRADE - " + str(mutation_upgrade_cost) + " BRAINS"

		"damage":
			upgrade_title.text = "WAR SHRINE - LEVEL " + str(war_shrine_level)
			upgrade_description.text = "Next upgrade: +5 Zombie Damage"
			upgrade_button.text = "UPGRADE - " + str(war_shrine_upgrade_cost) + " BRAINS"

	# Only Brain Pit upgrades are wired up so far.
	upgrade_button.disabled = false



func _on_upgrade_button_pressed() -> void:
	var cost: int = 0

	match selected_building:
		"brains":
			cost = brain_pit_upgrade_cost
		"health":
			cost = mutation_upgrade_cost
		"damage":
			cost = war_shrine_upgrade_cost
		_:
			return

	if current_currency < cost:
		print("Not enough Brains!")
		return

	current_currency -= cost

	match selected_building:
		"brains":
			brain_pit_level += 1
			currency_regen_rate += 2
			brain_pit_upgrade_cost += 30

		"health":
			mutation_level += 1
			zombie_health_bonus += 15
			mutation_upgrade_cost += 30

		"damage":
			war_shrine_level += 1
			zombie_damage_bonus += 5
			war_shrine_upgrade_cost += 30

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
