extends CardAbilityNode

signal skillShot()

const PATH_PROJECTILE = "res://Cards/Ability/SkillShot/"

var defaultParam = {
	"speed": 2000,
	"damage" : 10,
	"radius" : 30,
	"maxReach" : 3000.0,
	"projectileName": "BasicProjectile"
}

@onready var projectileScene : PackedScene

func resolve() -> void: 
	##TODO add a protection type by creating a projectile type
	var bullet : BasicProjectile = projectileScene.instantiate()
	var cursor : Cursor = caster.weapon.cursor
	bullet.dir = cursor.dir
	bullet.position = cursor.global_position
	bullet.setInfoProjectile({
		"speed": defaultParam.speed,
		"damage": defaultParam.damage,
		"radius": defaultParam.radius
		})
	caster.add_child(bullet)
	bullet.setCollisionLayer(caster.layerHitbox)
	bullet.setCollisionMask(caster.maskHitbox)
	skillShot.emit()
	
func setupParam(nParam: Dictionary) -> void:
	defaultParam.merge(nParam, true)
	var pathProjectile = PATH_PROJECTILE + defaultParam.get("projectileName") + ".tscn"
	if ResourceLoader.exists(pathProjectile):
		projectileScene = load(pathProjectile) as PackedScene
