extends Area2D

var speed: float = 2000.0 # Extremely fast for a tracer effect
var damage: int = 10 # This will be overwritten by the tower that fired it
var direction: Vector2 = Vector2.ZERO

func _ready() -> void:
	# Look at the direction it's flying so the tracer visually points at the zombie
	rotation = direction.angle()

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("zombie") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
