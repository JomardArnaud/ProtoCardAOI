extends Counter

var durationTimer : DynamicTimer = null

var defaultParam = {
	"duration" : 5,
	"buffSpeed" : 0.05,
	"buffFireRateMul" : 0.05,
	"buffSpeedBulletMul" : 0.05
}

func _ready() -> void:
	durationTimer = DynamicTimer.new()
	durationTimer.autoStart = true
	durationTimer.cd = defaultParam["duration"]
	add_child(durationTimer)
	durationTimer.timeout.connect(removeCounter)
	
func putCounter() -> void:
	if caster.weapon != null:
		applyEffect()

func applyEffect(add : int = 1) -> void:
	caster.body.speedMul += defaultParam["buffSpeed"] * add
	caster.weapon.info.fireRate.mult += defaultParam["buffFireRateMul"] * add
	caster.weapon.info.speedBullet.mult += defaultParam["buffSpeedBulletMul"] * add

func removeCounter() -> void:
	if is_instance_valid(durationTimer):
		applyEffect(-1)
		queue_free()
