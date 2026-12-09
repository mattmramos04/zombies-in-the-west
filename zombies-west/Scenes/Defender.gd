extends StaticBody2D

@export var max_health: int = 50
@export var attack_damage: int = 5
@export var attack_range: float = 250.0
@export var attack_cooldown: float = 1.0
@export var zombie_attack_radius: float = 45.0

var current_health: int
var attack_timer: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar

func _ready() -> void:
	_reset_health()
	add_to_group("defender")
	set_physics_process(attack_damage > 0)

func configure_stats(health: int, damage: int) -> void:
	max_health = health
	attack_damage = damage
	_reset_health()
	set_physics_process(attack_damage > 0)

func _reset_health() -> void:
	current_health = max_health
	health_bar.max_value = max_health
	health_bar.value = current_health

func _physics_process(delta: float) -> void:
	attack_timer -= delta

	if attack_timer <= 0:
		var target = get_nearest_zombie()

		if target:
			if target.has_method("take_damage"):
				shoot_effect(target)
				Campaign.audio.play_effect("rifle")
				target.take_damage(attack_damage)
				attack_timer = attack_cooldown

func get_nearest_zombie() -> Node2D:
	var nearest: Node2D = null
	var closest_distance: float = attack_range

	for zombie in get_tree().get_nodes_in_group("zombie"):
		if not is_instance_valid(zombie):
			continue

		var distance = global_position.distance_to(zombie.global_position)

		if distance < closest_distance:
			closest_distance = distance
			nearest = zombie

	return nearest

func take_damage(amount: int) -> void:
	if is_queued_for_deletion():
		return
	current_health -= amount
	health_bar.value = max(current_health, 0)

	if sprite:
		sprite.modulate = Color.RED
		get_tree().create_timer(0.1).timeout.connect(
			func():
				if is_instance_valid(sprite):
					sprite.modulate = Color.WHITE
		)

	if current_health <= 0:
		die()

func die() -> void:
	Campaign.audio.play_effect("collapse")
	var game = get_tree().current_scene

	if game.has_method("add_brains"):
		game.add_brains(15)

	queue_free()

func shoot_effect(target: Node2D) -> void:
	var bullet = Line2D.new()
	bullet.width = 3.0
	bullet.default_color = Color(1.0, 0.85, 0.25)
	bullet.z_index = 10

	get_tree().current_scene.add_child(bullet)

	bullet.add_point(global_position)
	bullet.add_point(target.global_position)

	var tween = create_tween()
	tween.tween_property(bullet, "modulate:a", 0.0, 0.15)
	tween.tween_callback(bullet.queue_free)
