class_name Dash
extends Node2D

signal startDash()
signal endDash()

@export var info : DashInfo

@onready var timerDuration = %TimerDuration

var holder : Commander

func _ready() -> void:
	if info != null:
		timerDuration.wait_time = info.duration
		timerDuration.timeout.connect(_on_duration_timeout)
		
func dash() -> void:
	var dirDash : Vector2 = holder.getDirDash.call()
	holder.body.setDir(dirDash.normalized())
	holder.body.addSpeed(info.power)
	holder.body.lockDir(true)
	timerDuration.start()
	startDash.emit()
	
func _on_duration_timeout() -> void:
	holder.body.lockDir(false)
	holder.body.addSpeed(-info.power)
	endDash.emit()
	#holder.body.resetEnergy(Vector2(0.3, 0.3))

#func addDashSkill(nParam: Dictionary) -> void:
	#defaultParam.merge(nParam, true)
	#if not durationTimer:
		#durationTimer = Timer.new()
		#durationTimer.one_shot = true
		#durationTimer.wait_time = float(defaultParam.get("duration"))
		#durationTimer.timeout.connect(_on_duration_timeout)
		#holder.add_child(durationTimer)
