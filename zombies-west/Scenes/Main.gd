extends Node2D

@export var zombie_scene: PackedScene
@export var starting_currency: int = 50
@export var currency_regen_rate: int = 5
@export var zombie_cost: int = 15

# Reference to the Label inside your sign
@onready var currency_label: Label = $Background/CurrencySign/CurrencyLabel

var current_currency: int = 0
var drop_zone: Rect2 = Rect2(0, 0, 600, 600)
var time_passed: float = 0.0

func _ready() -> void:
	current_currency = starting_currency
	update_currency_ui()
	
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var click_pos = get_global_mouse_position()
		if $Background/SpawnZone.get_rect().has_point($Background/SpawnZone.to_local(click_pos)):
			_attempt_spawn(click_pos)
func _process(delta: float) -> void:
	time_passed += delta
	if time_passed >= 1.0:
		current_currency += currency_regen_rate
		time_passed = 0.0
		update_currency_ui()

func _attempt_spawn(spawn_pos: Vector2) -> void:
	if current_currency >= zombie_cost:
		current_currency -= zombie_cost
		update_currency_ui()
		
		var zombie = zombie_scene.instantiate()
		zombie.global_position = spawn_pos
		add_child(zombie)
	else:
		print("Not enough currency!")

func update_currency_ui() -> void:
	currency_label.text = str(current_currency)
