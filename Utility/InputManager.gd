extends Node

enum Device { KEYBOARD_MOUSE, GAMEPAD }
enum PadStyle { GENERIC, XBOX, PLAYSTATION, NINTENDO }

signal deviceChanged(newDevice: Device)

var currentDevice: Device = Device.KEYBOARD_MOUSE
var joyDeadzone: float = 0.18
var joyOuter: float = 0.96
var rightStickFireThreshold: float = 0.55

var triggerDeadzone : float = 0.15
var triggerPressThreshold : float = 0.55
var triggerReleaseThreshold : float = 0.25

var lastMousePos: Vector2 = Vector2.ZERO
var mouseInitialized: bool = false

func _ready() -> void:
	Input.joy_connection_changed.connect(onJoyConnectionChanged)
	if !Input.get_connected_joypads().is_empty():
		currentDevice = Device.GAMEPAD
		deviceChanged.emit(currentDevice)

func onJoyConnectionChanged(_deviceId: int, connected: bool) -> void:
	if !connected and currentDevice == Device.GAMEPAD and Input.get_connected_joypads().is_empty():
		setDevice(Device.KEYBOARD_MOUSE)

func _input(event: InputEvent) -> void:
	if event is InputEventKey || event is InputEventMouseButton:
		setDevice(Device.KEYBOARD_MOUSE)
	elif event is InputEventMouseMotion:
		if !mouseInitialized:
			lastMousePos = event.position
			mouseInitialized = true
		elif event.position.distance_to(lastMousePos) > 4.0:
			lastMousePos = event.position
			setDevice(Device.KEYBOARD_MOUSE)
	elif event is InputEventJoypadButton:
		setDevice(Device.GAMEPAD)
	elif event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_TRIGGER_LEFT || event.axis == JOY_AXIS_TRIGGER_RIGHT:
			if event.axis_value >= triggerPressThreshold:
				setDevice(Device.GAMEPAD)
		elif absf(event.axis_value) > 0.45:
			setDevice(Device.GAMEPAD)

func setDevice(newDevice: Device) -> void:
	if currentDevice == newDevice:
		return
	currentDevice = newDevice
	deviceChanged.emit(currentDevice)

func hasGamepad() -> bool:
	return currentDevice == Device.GAMEPAD && !Input.get_connected_joypads().is_empty()

func getMoveVectorGamepad(deviceId: int = 0) -> Vector2:
	var raw := Vector2(
		Input.get_joy_axis(deviceId, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(deviceId, JOY_AXIS_LEFT_Y)
	)
	return applyCircularDeadzone(raw, joyDeadzone, joyOuter)

func getAimVectorGamepad(deviceId: int = 0) -> Vector2:
	var raw := Vector2(
		Input.get_joy_axis(deviceId, JOY_AXIS_RIGHT_X),
		Input.get_joy_axis(deviceId, JOY_AXIS_RIGHT_Y)
	)
	return applyCircularDeadzone(raw, joyDeadzone, joyOuter)

func getTriggerValue(axis: JoyAxis, deviceId: int = 0) -> float:
	var raw := Input.get_joy_axis(deviceId, axis)
	if raw <= triggerDeadzone:
		return 0.0
	var remapped := (raw - triggerDeadzone) / maxf(1.0 - triggerDeadzone, 0.0001)
	return clampf(remapped, 0.0, 1.0)

func isTriggerPressedThreshold(axis: JoyAxis, deviceId: int = 0) -> bool:
	return getTriggerValue(axis, deviceId) >= triggerPressThreshold

func isTriggerReleasedThreshold(axis: JoyAxis, deviceId: int = 0) -> bool:
	return getTriggerValue(axis, deviceId) <= triggerReleaseThreshold

func applyCircularDeadzone(raw: Vector2, deadzone: float = 0.18, outerThreshold: float = 0.96) -> Vector2:
	var length := raw.length()
	if length <= deadzone:
		return Vector2.ZERO
	var clampedLen := minf(length, outerThreshold)
	var remapped := (clampedLen - deadzone) / maxf(outerThreshold - deadzone, 0.0001)
	return raw.normalized() * remapped
	
func createKeyEvent(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	return event

func createMouseEvent(buttonIndex: MouseButton) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = buttonIndex
	return event

func createJoyButtonEvent(buttonIndex: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = buttonIndex
	return event

func createJoyAxisEvent(axis: JoyAxis, axisValue: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = axisValue
	return event

func getHotkeyStr(strInput: String) -> String:
	if !InputMap.has_action(strInput):
		return ""
	var events := InputMap.action_get_events(strInput)
	if events.is_empty():
		return ""
	var idx : int = mini(currentDevice, events.size() - 1)
	var ev : InputEvent = events[idx]
	if ev is InputEventJoypadButton:
		var padLabel := getButtonLabel(ev.button_index, 0)
		if !padLabel.is_empty():
			return padLabel
	return ev.as_text().split(" ")[0]
		
func getDirAttack(player: PlayerController) -> Vector2:
	if player == null || !is_instance_valid(player):
		return Vector2.ZERO
	if hasGamepad():
		var stickAim := getAimVectorGamepad(0)
		return stickAim.normalized()
	return getDirFromMouse(player)

func getDirDash(player: PlayerController) -> Vector2:
	if player == null || !is_instance_valid(player):
		return Vector2.ZERO
	if hasGamepad():
		if player.commander != null && player.commander.body != null && player.commander.body.dir.length_squared() > 0.01:
			return player.commander.body.dir.normalized()
		return player.lastAimDir
	return player.commander.body.dir

func getDirFromMouse(entity: Node) -> Vector2:
	if !entity || !is_instance_valid(entity):
		return Vector2.ZERO
	var destDir : Vector2
	destDir = entity.get_global_mouse_position() - entity.global_position
	if destDir.length_squared() > 0.0001: 
		return destDir.normalized()
	return Vector2.ZERO
	
func getPadStyle(deviceId: int = 0) -> PadStyle:
	if Input.get_connected_joypads().is_empty():
		return PadStyle.GENERIC
	var joyName : String = Input.get_joy_name(deviceId).to_lower()
	var joyGuid : String = Input.get_joy_guid(deviceId).to_lower()

	if joyName.contains("dualSense") || joyName.contains("dualsense") || joyName.contains("dualshock") || joyName.contains("ps5") || joyName.contains("ps4") || joyGuid.begins_with("050000004c05"):
		return PadStyle.PLAYSTATION
	if joyName.contains("xbox") || joyName.contains("xinput") || joyGuid.begins_with("030000005e04"):
		return PadStyle.XBOX
	if joyName.contains("switch") || joyName.contains("pro controller") || joyName.contains("joy-con") || joyGuid.begins_with("050000007e05"):
		return PadStyle.NINTENDO
	return PadStyle.GENERIC

func getButtonLabel(btn: JoyButton, deviceId: int = 0) -> String:
	match btn:
		JOY_BUTTON_DPAD_UP: return "D-Up"
		JOY_BUTTON_DPAD_DOWN: return "D-Down"
		JOY_BUTTON_DPAD_LEFT: return "D-Left"
		JOY_BUTTON_DPAD_RIGHT: return "D-Right"
	match getPadStyle(deviceId):
		PadStyle.PLAYSTATION:
			match btn:
				JOY_BUTTON_A: return "Cross"
				JOY_BUTTON_B: return "Circle"
				JOY_BUTTON_X: return "Square"
				JOY_BUTTON_Y: return "Triangle"
				JOY_BUTTON_LEFT_SHOULDER: return "L1"
				JOY_BUTTON_RIGHT_SHOULDER: return "R1"
		PadStyle.NINTENDO:
			match btn:
				JOY_BUTTON_A: return "B"
				JOY_BUTTON_B: return "A"
				JOY_BUTTON_X: return "Y"
				JOY_BUTTON_Y: return "X"
				JOY_BUTTON_LEFT_SHOULDER: return "L"
				JOY_BUTTON_RIGHT_SHOULDER: return "R"
		_:
			match btn:
				JOY_BUTTON_A: return "A"
				JOY_BUTTON_B: return "B"
				JOY_BUTTON_X: return "X"
				JOY_BUTTON_Y: return "Y"
				JOY_BUTTON_LEFT_SHOULDER: return "LB"
				JOY_BUTTON_RIGHT_SHOULDER: return "RB"
	return ""
