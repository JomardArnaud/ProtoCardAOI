extends CardAbilityNode

const PATH_COUNTER = "res://Cards/Counter/"
const CounterScene = preload("res://Cards/Counter/Counter.tscn")

signal PutCounter()

var counterScript : GDScript = null
var defaultParam = {
	"counterName" : "notFound"
}

func resolve() -> void:
	if counterScript == null:
		push_error("PutCounter: counterScript is null")
		return
	var counterNode := CounterScene.instantiate()
	counterNode.set_script(counterScript)
	counterNode.caster = caster
	caster.add_child(counterNode)
	counterNode.putCounter()
	PutCounter.emit()
	
func setupParam(nParam: Dictionary) -> void:
	defaultParam.merge(nParam, true)
	var pathCounter : String = PATH_COUNTER + str(defaultParam["counterName"]) + ".gd"
	if ResourceLoader.exists(pathCounter):
		var resCounter := load(pathCounter)
		if resCounter is GDScript:
			counterScript = resCounter
		else:
			push_error("Counter resource is not a GDScript: " + pathCounter)
	else:
		push_error("Counter not found, path : " + pathCounter + " don't exist")
