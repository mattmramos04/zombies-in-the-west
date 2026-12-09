extends CharacterBody2D

@onready var health_bar: ProgressBar = $HealthBar

# For zombie separation, stopping them from doing Conga lines
@export var separation_radius: float = 35.0
@export var separation_strength: float = 1.8
 
@export var move_speed: float = 90.0
@export var attack_damage: int = 15
@export var attack_cooldown: float = 1
@export var max_health: int = 30
@export var animate_walk: bool = true

var current_health: int = 30

var current_target: Node2D = null
var attack_timer: float = 0.0

func _ready() -> void:
	current_health = max_health
	health_bar.max_value = max_health
	health_bar.value = current_health
	
	if animate_walk:
		$AnimationPlayer.play("walk")

	add_to_group("zombie")

func take_damage(amount: int) -> void:
	current_health -= amount
	health_bar.value = max(current_health, 0)

	if current_health <= 0:
		queue_free()


func _physics_process(delta: float) -> void:
	var nearest_defender = get_nearest_defender()

	if nearest_defender == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var distance = global_position.distance_to(
		nearest_defender.global_position
	)

	if distance <= nearest_defender.zombie_attack_radius:
		velocity = Vector2.ZERO
		attack_timer += delta

		if attack_timer >= attack_cooldown:
			if nearest_defender.has_method("take_damage"):
				nearest_defender.take_damage(attack_damage)
				Campaign.audio.play_effect("impact")

				var game = get_tree().current_scene
				if game.has_method("add_brains"):
					game.add_brains(2)


			attack_timer = 0.0
	else:
		attack_timer = attack_cooldown
		var direction = global_position.direction_to(
			nearest_defender.global_position
		)

		var separation = get_separation_force()

		var final_direction = (
			direction + separation * separation_strength
		).normalized()

		velocity = final_direction * move_speed


	move_and_slide()

# Iterates through all active defenders to find the closest one geometrically
func get_nearest_defender() -> Node2D:
	var defenders = get_tree().get_nodes_in_group("defender")
	if defenders.is_empty():
		return null
		
	var nearest: Node2D = null
	var min_dist: float = INF
	
	for defender in defenders:
		if defender.is_queued_for_deletion():
			continue
		# distance_squared_to is computationally cheaper than distance_to because it avoids a square root calculation
		var dist = global_position.distance_squared_to(defender.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = defender
			
	return nearest

# These Area2D signals still determine when the zombie has successfully reached the target to begin attacking
func _on_aggro_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("defender") and current_target == null:
		current_target = body

func _on_aggro_range_body_exited(body: Node2D) -> void:
	if body == current_target:
		current_target = null

func get_separation_force() -> Vector2:
	var force := Vector2.ZERO

	for other in get_tree().get_nodes_in_group("zombie"):
		if other == self or not is_instance_valid(other):
			continue

		var offset = global_position - other.global_position
		var distance = offset.length()

		if distance > 0.01 and distance < separation_radius:
			force += offset.normalized() * (
				1.0 - distance / separation_radius
			)

	return force.limit_length(1.0)
