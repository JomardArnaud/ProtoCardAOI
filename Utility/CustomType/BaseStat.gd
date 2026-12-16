class_name BaseStat
extends Resource

signal valueChanged(nValue : float)

@export var base : float = 0.0:
	set(nBase):
		base = nBase
		valueChanged.emit(value)
@export var add : float = 0.0:
	set(nAdd):
		add = nAdd
		valueChanged.emit(value)
@export var mult : float = 1.0:
	set(nMult):
		mult = nMult
		valueChanged.emit(value)
@export var minValue : float = 0.001
@export var invertMult : bool = false # true si un mult plus grand réduit la valeur (ex: cooldown / fireRate)

var value : float:
	get:
		var safeMult := maxf(0.001, mult)
		var raw := (base / safeMult - add) if invertMult else ((base + add) * safeMult)
		return maxf(minValue, raw)

func _init() -> void:
	resource_local_to_scene = true
