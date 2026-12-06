class_name BasicProjectile
extends Node2D 

signal hasHitHurtBox
signal hasHitEnvironement

var info = {
	"color": Color(0,0,1,1),
	"radius" : 30,
	"speed" : 3000.0,
	"maxReach" : 3000.0,
	"damage" : 10.0
}

@onready var collisionshape : CircleShape2D = $Hitbox/CollisionShape2D.shape
@onready var hitbox : Hitbox2D = $Hitbox
@onready var raycast : RayCast2D = $RayCast2D

var dir : Vector2
var travelledDistance : float = 0.0

func _ready():
	set_as_top_level(true)
	queue_redraw()
	hitbox.triggerArea.connect(hit)
	hitbox.triggerBody.connect(vanish)
	setRadius(info.radius)

func _physics_process(delta: float) -> void:
	raycast.target_position = dir * (info.speed * delta + 5.0)
	raycast.force_raycast_update()
	if raycast.is_colliding():
		var impact_point := raycast.get_collision_point()
		global_position = impact_point
		vanish(raycast.get_collider())
		return
	var step = info.speed * delta	
	global_position += dir * step
	travelledDistance += step
	if travelledDistance >= info.maxReach:
		queue_free()
	
func _draw():
	draw_circle(Vector2.ZERO, info.radius, info.color)

func hit(collsionEntity: Node2D) -> void:
	if collsionEntity is Hurtbox2D:
		hasHitHurtBox.emit()
		(collsionEntity as Hurtbox2D).receiveHit(info.damage, self)
	hasHitEnvironement.emit()
	vanish(collsionEntity)
	
func vanish(_collsionEntity: Node2D) -> void:
	call_deferred("queue_free")

func setInfoProjectile(nInfo: Dictionary) -> void:
	for key in nInfo:
		if info.has(key):
			info[key] = nInfo[key]
		elif OS.is_debug_build():
			push_warning("Wrong key use to setInfoProjectile : '%s'" % str(key))

func setRadius(nRadius: float) -> void:
	info.radius = nRadius
	if (collisionshape != null):
		collisionshape.set_radius(nRadius)

func setDir(nDir: Vector2) -> void:
	dir = nDir

func setSpeed(nSpeed: float) -> void:
	info.speed = nSpeed

func setCollisionLayer(nCollisionLayer: int) -> void:
	hitbox.collision_layer = nCollisionLayer

func setCollisionMask(nCollisionMask: int) -> void:
	hitbox.collision_mask = nCollisionMask
