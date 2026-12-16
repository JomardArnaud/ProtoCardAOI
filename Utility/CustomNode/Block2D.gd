@tool
class_name Block2D
extends CPolygon2D

func _ready():
	setBodyFromPolygon(polygon)
 
