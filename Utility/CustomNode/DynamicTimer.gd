class_name DynamicTimer
extends Node2D

signal timeout

@export var cd : float = 1
@export var oneShot : bool = false
@export var autoStart : bool = false

var elapsed : float = 0
var paused : bool = true

func _ready() -> void:
	if autoStart:
		start()
		
func _process(delta: float) -> void:
	if paused:
		return
	elapsed += delta
	if elapsed >= cd:
		elapsed = 0
		if oneShot:
			paused = true
		timeout.emit()
			
func start() -> void:
	elapsed = 0.0
	paused = false
