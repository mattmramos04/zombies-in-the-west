extends StaticBody2D

@export var bullet_scene: PackedScene
@export var max_health: int = 100
@export var fire_rate: float = 1.0
@export var bullet_damage: int = 10 # Change this in the Inspector for different towers

var current_health: int = 100
var targets_in_range: Array = []
var fire_timer: float = 0.0

func _ready() -> void:
	current_health = max_health

func _process(delta: float) -> void:
	# Remove any zombies from the list that died while in range
	targets_in_range = targets_in_range.filter(func(t): return is_instance_valid(t))
	
	if targets_in_range.size() > 0:
		fire_timer += delta
		if fire_timer >= fire_rate:
			shoot_at(targets_in_range[0]) # Shoot the first zombie in the list
			fire_timer = 0.0
	else:
		fire_timer = 0.0


func shoot_at(target: Node2D) -> void:
	if bullet_scene:
		var bullet = bullet_scene.instantiate()
		# Calculate direction first so the bullet can rotate itself in _ready()
		bullet.direction = global_position.direction_to(target.global_position)
		bullet.damage = bullet_damage # Pass this specific base's damage to the bullet
		bullet.global_position = global_position
		
		get_tree().current_scene.add_child(bullet)

func take_damage(amount: int) -> void:
	current_health -= amount
	if current_health <= 0:
		queue_free()

func _on_shooting_range_body_entered(body: Node2D) -> void:
	if body.is_in_group("zombie"):
		targets_in_range.append(body)

func _on_shooting_range_body_exited(body: Node2D) -> void:
	if body in targets_in_range:
		targets_in_range.erase(body)
