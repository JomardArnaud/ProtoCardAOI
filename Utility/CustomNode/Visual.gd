class_name Visual
extends Node2D

@export var movementBox : CollisionShape2D
@export var hurtBox : CollisionShape2D

func _ready() -> void:
	correctScale(movementBox)
	correctScale(hurtBox)

func correctScale(box : CollisionShape2D) -> void:
	if box.shape is CircleShape2D:
		(box.shape as CircleShape2D).radius *= scale.x
	elif box.shape is RectangleShape2D:
		box.shape.size *= scale.x
	elif box.shape is CapsuleShape2D:
		box.shape.capsule.radius *= scale.x
		box.shape.capsule.height *= scale.x
