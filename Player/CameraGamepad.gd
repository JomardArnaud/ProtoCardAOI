extends Camera2D

@export var speedCamera := 1.0
@export var entityA: Node2D
@export var entityB: Node2D # Joueur 2 en local, ou le boss en solo

@export_group("Framing & Smoothing")
@export var positionSmoothSpeed := 10.0
@export var zoomSmoothSpeed := 6.0
@export var midpointBias := 0.5 # 0.5 = milieu exact, < 0.5 tire vers A, > 0.5 vers B
@export var framingOffset := Vector2.ZERO

@export_group("Zoom Limits")
@export var minZoom := 0.65 # Dézoom max (entités très éloignées)
@export var maxZoom := 1.45 # Zoom max (entités proches)
@export var margin := Vector2(220.0, 160.0) # Marge de sécurité en pixels monde

@export_group("Arena Bounds")
@export var clampToBounds := true
@export var arenaBounds := Rect2(-1000.0, -600.0, 2000.0, 1200.0)

var focusOnEntityDoubleTap = 0

func _ready() -> void:
	position_smoothing_enabled = false
	if hasValidTarget():
		teleportToTargets()

func setFocusEntity(newFocus: Node2D, secondFocus: Node2D = null) -> void:
	entityA = newFocus
	entityB = secondFocus
	if is_node_ready() and hasValidTarget():
		teleportToTargets()

func teleportToTargets() -> void:
	if !hasValidTarget():
		return

	var targetZoom := computeTargetZoom()
	var targetPos := clampPositionToBounds(computeTargetPosition(), targetZoom)

	global_position = targetPos
	offset = Vector2.ZERO
	zoom = Vector2.ONE * targetZoom
	reset_smoothing()

func _process(delta: float) -> void:
	if !hasValidTarget():
		return

	var targetZoom := computeTargetZoom()
	var zoomT := 1.0 - exp(-zoomSmoothSpeed * delta * speedCamera)
	var nextZoom := zoom.lerp(Vector2.ONE * targetZoom, zoomT)

	var targetPos := clampPositionToBounds(computeTargetPosition(), nextZoom.x)
	var posT := 1.0 - exp(-positionSmoothSpeed * delta * speedCamera)

	zoom = nextZoom
	global_position = global_position.lerp(targetPos, posT)

func hasValidTarget() -> bool:
	return entityA != null && is_instance_valid(entityA)

func computeTargetPosition() -> Vector2:
	if entityB == null || !is_instance_valid(entityB):
		return entityA.global_position + framingOffset

	return entityA.global_position.lerp(entityB.global_position, midpointBias) + framingOffset

func computeTargetZoom() -> float:
	if entityB == null || !is_instance_valid(entityB):
		return clampf(maxZoom, minZoom, maxZoom)

	var viewportSize := get_viewport_rect().size
	var dist := entityA.global_position.distance_to(entityB.global_position)

	# Plus la marge est grande, plus la caméra dézoome tôt
	var spanX := absf(entityA.global_position.x - entityB.global_position.x) + margin.x
	var spanY := absf(entityA.global_position.y - entityB.global_position.y) + margin.y

	var neededZoomX := viewportSize.x / maxf(spanX, 1.0)
	var neededZoomY := viewportSize.y / maxf(spanY, 1.0)
	var desiredZoom := minf(neededZoomX, neededZoomY)

	# Plafonne aussi selon la distance directe (utile si l'un est très haut/bas)
	var distanceFactor := clampf(1.0 - (dist / 3500.0), 0.0, 1.0)
	var cappedMax := lerpf(minZoom, maxZoom, distanceFactor)

	return clampf(desiredZoom, minZoom, minf(maxZoom, cappedMax))
	
func clampPositionToBounds(pos: Vector2, zoomValue: float) -> Vector2:
	if !clampToBounds:
		return pos

	var halfView := (get_viewport_rect().size / zoomValue) * 0.5
	var minX := arenaBounds.position.x + halfView.x
	var maxX := arenaBounds.end.x - halfView.x
	var minY := arenaBounds.position.y + halfView.y
	var maxY := arenaBounds.end.y - halfView.y

	var clamped := pos
	clamped.x = clampf(clamped.x, minX, maxX) if minX <= maxX else arenaBounds.get_center().x
	clamped.y = clampf(clamped.y, minY, maxY) if minY <= maxY else arenaBounds.get_center().y
	return clamped
