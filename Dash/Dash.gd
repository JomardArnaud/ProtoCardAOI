class_name Dash
extends Node2D

signal startDash()
signal endDash()

@export var info : DashInfo

@onready var timerDuration = %TimerDuration
@onready var timerCooldown = %TimerCooldown

var holder : Commander

func _ready() -> void:
	if info != null:
		timerDuration.wait_time = info.duration
		timerDuration.timeout.connect(_onDurationTimeout)
		timerCooldown.wait_time = info.cooldown
		timerCooldown.timeout.connect(_onCooldownTimeout)
		
func dash() -> void:
	if timerCooldown.time_left == 0:
		var dirDash : Vector2 = holder.getDirDash.call()
		holder.body.setDir(dirDash.normalized())
		holder.body.addSpeed(info.power)
		holder.body.lockDir(true)
		timerDuration.start()
		timerCooldown.start()
		startDash.emit()
	
func _onDurationTimeout() -> void:
	holder.body.lockDir(false)
	holder.body.addSpeed(-info.power)
	endDash.emit()
	#holder.body.resetEnergy(Vector2(0.3, 0.3))

func _onCooldownTimeout() -> void:
	pass
	
