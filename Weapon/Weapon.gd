class_name Weapon
extends Node2D

signal reloading()
signal reloaded()

const WeaponInfo = preload("res://Weapon/WeaponInfo.gd")
const BacisProjectileScene = preload("res://Cards/Ability/SkillShot/BasicProjectile.tscn")

@export var info : WeaponInfo

@onready var timerFireRate = %TimerFireRate
@onready var timerReload = %TimerRelooad
@onready var cursor = %Cursor

var holder : Commander

var hpBar : ProgressBar

func _ready() -> void:
	if info != null:
		info.leftInMagazine = info.sizeMagazine
		timerFireRate.cd = info.fireRate.value
		info.fireRate.valueChanged.connect(onFireRateChanged)
		timerReload.wait_time = info.speedReload
		if !timerReload.timeout.is_connected(reload):
			timerReload.timeout.connect(reload) 

func setDirCursor(nDir: Vector2) -> void:
	cursor.setDir(nDir)

func tryShoot() -> bool:
	if (timerFireRate.elapsed == 0 && info.leftInMagazine > 0):
		shootBullet()
		return true
	return false

func reload() -> void:
	info.leftInMagazine = info.sizeMagazine
	reloaded.emit()
		
func shootBullet() -> void:
	info.leftInMagazine -= 1
	if info.leftInMagazine == 0:
		reloading.emit()
		timerReload.start()
	var bullet := BacisProjectileScene.instantiate()
	bullet.hasHitHurtBox.connect(onHitHurtBox)
	bullet.dir = cursor.dir
	bullet.setInfoProjectile({
		"speed" : info.speedBullet.value,
		"radius" : info.sizeBullet,
		"damage" : 5,
		"maxReach" : 3000
	})
	bullet.global_position = cursor.global_position
	holder.add_child(bullet)
	bullet.setCollisionLayer(holder.layerHitbox)
	bullet.setCollisionMask(holder.maskHitbox)
	timerFireRate.start()

func onHitHurtBox() -> void:
	holder.commanderInfo.setEnergy(holder.commanderInfo.currentEnergy + info.energyPerHit)

func onFireRateChanged(_nValue: float) -> void:
	timerFireRate.cd = info.fireRate.value
