class_name WeaponInfo
extends Resource

const WeaponEnum = preload("res://Weapon/WeaponEnum.gd")

@export_category("Stat weapon")
@export var fireRate : BaseStat = BaseStat.new()
@export var speedBullet : BaseStat = BaseStat.new()
@export var sizeBullet : float = 30
var sizeBulletMult : float = 1
var sizeBulletAdd : float = 0
@export var damageBullet : float = 5
var damageBulletMult : float = 1
var damageBulletAdd : float = 0
@export var reach : float = 3000.0
var reachMult : float = 1
var reachAdd : float = 0
@export var sizeMagazine : float = 8
var sizeMagazineMult : float = 1
var sizeMagazineAdd : float = 0
@export var leftInMagazine : float = sizeMagazine
@export var speedReload : float = 0.1
var speedReloadMult : float = 1
var speedReloadAdd : float = 0
@export var energyPerHit : float = 0.5
var energyPerHitMult : float = 1
var energyPerHitAdd : float = 0

func _init() -> void:
	resource_local_to_scene = true
