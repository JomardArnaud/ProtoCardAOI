extends Resource

const WeaponEnum = preload("res://Weapon/WeaponEnum.gd")

@export_category("Stat weapon")
@export var fireRate : float = 0.2
var fireRateMult = 1
var fireRateAdd = 0
@export var speedBullet : float = 3000
@export var sizeBullet : float = 30
@export var damageBullet : float = 5
@export var reach : float = 3000.0
@export var sizeMagazine : float = 8
@export var leftInMagazine : float = sizeMagazine
@export var speedReload : float = 0.1
@export var energyPerHit : float = 0.5
