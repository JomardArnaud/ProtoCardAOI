class_name PlayerController
extends MovementBody2D

const CardEnum = preload("res://Cards/CardEnum.gd")

@onready var commander : Commander = %Commander
@onready var weapon : Weapon = $%Weapon
@onready var dash : Dash = %Dash

var horizontalDirection : float
var verticalDirection : float
var L2Pressed : bool = false
var R2Pressed : bool = false
var lastAimDir : Vector2 = Vector2.ZERO

var HotkeyPlayer : Dictionary = {
	"MoveUp": [InputManager.createKeyEvent(KEY_W), InputManager.createJoyAxisEvent(JOY_AXIS_LEFT_Y, -1.0)],
	"MoveDown": [InputManager.createKeyEvent(KEY_S), InputManager.createJoyAxisEvent(JOY_AXIS_LEFT_Y, 1.0)],
	"MoveLeft": [InputManager.createKeyEvent(KEY_A), InputManager.createJoyAxisEvent(JOY_AXIS_LEFT_X, -1.0)],
	"MoveRight": [InputManager.createKeyEvent(KEY_D), InputManager.createJoyAxisEvent(JOY_AXIS_LEFT_X, 1.0)],
	"Dash": [InputManager.createKeyEvent(KEY_SHIFT)],
	"Shoot": [InputManager.createMouseEvent(MOUSE_BUTTON_LEFT)],
	"Reload": [InputManager.createKeyEvent(KEY_R), InputManager.createJoyButtonEvent(JOY_BUTTON_A)]
}

var CardSlotHotkey : Dictionary = {
	"CastATTACK": [InputManager.createKeyEvent(KEY_SPACE), InputManager.createJoyButtonEvent(JOY_BUTTON_RIGHT_SHOULDER)],
	"CastDEFENSE": [InputManager.createKeyEvent(KEY_Q), InputManager.createJoyButtonEvent(JOY_BUTTON_B)],
	"CastGEAR": [InputManager.createKeyEvent(KEY_F), InputManager.createJoyButtonEvent(JOY_BUTTON_X)]}

var NormalSlotHotkey : Dictionary = {
	"CastSlot0": [InputManager.createKeyEvent(KEY_1), InputManager.createJoyButtonEvent(JOY_BUTTON_DPAD_UP)],
	"CastSlot1": [InputManager.createKeyEvent(KEY_2), InputManager.createJoyButtonEvent(JOY_BUTTON_DPAD_RIGHT)],
	"CastSlot2": [InputManager.createKeyEvent(KEY_3), InputManager.createJoyButtonEvent(JOY_BUTTON_DPAD_DOWN)],
	"CastSlot3": [InputManager.createKeyEvent(KEY_4), InputManager.createJoyButtonEvent(JOY_BUTTON_DPAD_LEFT)],
	"CastSlot4": [InputManager.createKeyEvent(KEY_5), InputManager.createJoyButtonEvent(JOY_BUTTON_Y)]
}
var StartingDeck : Dictionary[int, int] = {
	CardCollection.getCardIdByName("Ida's Wind") : 6,
	CardCollection.getCardIdByName("Wind Rises") : 3,
	CardCollection.getCardIdByName("Blank Attack") : 0,
	CardCollection.getCardIdByName("Blank Defense") : 0,
	CardCollection.getCardIdByName("Blank Gear") : 0
}

func _ready() -> void:
	bindindHotkeyFromPlayer()
	InputManager.deviceChanged.connect(onDeviceChanged)
	if commander != null:
		if weapon != null:
			commander.getDirAttack = getDirAttack
			commander.getDirDash = getDirDash
			commander.setWeapon(weapon)
			weapon.holder = commander
		if dash != null:
			commander.setDash(dash)
			dash.holder = commander
		if commander.deck != null:
			commander.fillDeck(StartingDeck)
		if commander.hand != null:
			commander.hand.setVisibleHotkey(true)
			commander.hand.updateHandHotkeys()
		commander.setupCardEnvironment()

func updateDir() -> void:
	var tmpDir := Vector2.ZERO
	if InputManager.currentDevice == InputManager.Device.GAMEPAD && !Input.get_connected_joypads().is_empty():
		tmpDir = InputManager.getMoveVectorGamepad(0)
		if tmpDir == Vector2.ZERO:
			tmpDir = Vector2(
				float(Input.is_action_pressed("MoveRight")) - float(Input.is_action_pressed("MoveLeft")),
				float(Input.is_action_pressed("MoveDown")) - float(Input.is_action_pressed("MoveUp"))
			).limit_length(1.0)
	else:
		tmpDir = Vector2(
			float(Input.is_action_pressed("MoveRight")) - float(Input.is_action_pressed("MoveLeft")),
			float(Input.is_action_pressed("MoveDown")) - float(Input.is_action_pressed("MoveUp"))
		).normalized()
	horizontalDirection = tmpDir.x
	verticalDirection = tmpDir.y
	setDir(tmpDir)
	
func getDirAttack() -> Vector2:
	return InputManager.getDirAttack(self)
	
func getDirDash() -> Vector2:
	return InputManager.getDirDash(self)
	

func _process(_delta: float) -> void:
	if weapon != null:
		weapon.setDirCursor(getDirAttack())
		var askShoot : bool = R2Pressed if InputManager.hasGamepad() else Input.is_action_pressed("Shoot")
		if askShoot:
			weapon.tryShoot()
	if dash != null:
		var askDask : bool = L2Pressed if InputManager.hasGamepad() else Input.is_action_just_pressed("Dash")
		if askDask:
			dash.dash()

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_TRIGGER_LEFT:
			handleTriggerLeft()
		elif event.axis == JOY_AXIS_TRIGGER_RIGHT:
			handleTriggerRight()
	for nameEvent : String in CardSlotHotkey:
		if event.is_action_released(nameEvent):
			commander.castSlotCard(CardEnum.CardType.get(nameEvent.get_slice("Cast", 1)))
	for hotkey : String in NormalSlotHotkey:
		if event.is_action_released(hotkey):
			commander.castHandCard(hotkey.get_slice("CastSlot", 1).to_int())
	## TODO remove it for release
	if Input.is_action_just_pressed("ExitGame"):
		get_tree().quit()
	#if Input.is_action_just_pressed("PauseGame"):
		#get_tree().paused = !get_tree().paused
		
func setupHotkey() -> void:
	var handHotkeyArray: Array[String] = []
	for slotName in NormalSlotHotkey:
		var events : Array = NormalSlotHotkey[slotName]
		if not events.is_empty() && events[0] is InputEventKey:
			handHotkeyArray.append(OS.get_keycode_string(events[0].keycode))
	commander.hand.setHandHotkeys(CardSlotHotkey, handHotkeyArray)
	
func bindindHotkeyFromPlayer() -> void:
	for actionName: String in CardSlotHotkey:
		registerActionInInputMap(actionName, CardSlotHotkey[actionName])
	for actionName: String in NormalSlotHotkey:
		registerActionInInputMap(actionName, NormalSlotHotkey[actionName])
	for actionName: String in HotkeyPlayer:
		registerActionInInputMap(actionName, HotkeyPlayer[actionName])

func registerActionInInputMap(actionName: String, events: Array) -> void:
	if not InputMap.has_action(actionName):
		InputMap.add_action(actionName)
	else:
		InputMap.action_erase_events(actionName)
	for nEvent in events:
		if nEvent != null:
			InputMap.action_add_event(actionName, nEvent)

func handleTriggerLeft() -> void:
	if !InputManager.hasGamepad():
		L2Pressed = false
		return
	var val := InputManager.getTriggerValue(JOY_AXIS_TRIGGER_LEFT, 0)
	if !L2Pressed && val >= InputManager.triggerPressThreshold:
		L2Pressed = true
	elif L2Pressed && val <= InputManager.triggerReleaseThreshold:
		L2Pressed = false

func handleTriggerRight() -> void:
	if !InputManager.hasGamepad():
		R2Pressed = false
		return
	var val := InputManager.getTriggerValue(JOY_AXIS_TRIGGER_RIGHT, 0)
	if !R2Pressed && val >= InputManager.triggerPressThreshold:
		R2Pressed = true
	elif R2Pressed && val <= InputManager.triggerReleaseThreshold:
		R2Pressed = false

func onDeviceChanged(newDevice: InputManager.Device) -> void:
	var isGamepad := newDevice == InputManager.Device.GAMEPAD
	L2Pressed = false
	R2Pressed = false
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if isGamepad else Input.MOUSE_MODE_VISIBLE
	if commander != null && commander.hand != null:
		commander.hand.updateHandHotkeys()
