# SPDX-License-Identifier: GPL-3.0-only
extends Node

const DEFAULTS := {"move_forward": KEY_W, "move_backward": KEY_S, "move_left": KEY_A, "move_right": KEY_D}
const LABELS := {
	"move_forward": "前進", "move_backward": "後退", "move_left": "左移", "move_right": "右移",
	"jump": "跳躍", "tab": "切換目標", "pause": "暫停", "reset": "重置", "move_ui": "移動介面",
	"ab1_sprint": "疾跑", "ab2_arms": "親疏自行", "ab3_dash": "前衝步", "ab4_mit": "減傷",
}
const MIRROR := &"tw_forward_sources"
var bindings := DEFAULTS.duplicate()
var original := {}
var menu: CanvasLayer
var buttons := {}
var notice: Label
var accept: Button
var cancel: Button
var reset: Button
var editing := ""
var pending := {}
var suspended := {}
var held_modifier := KEY_NONE

# Movement uses physical positions. Native shortcuts use the current layout.
func _logical(physical: int) -> int:
	if DisplayServer.get_name() == "headless":
		return physical
	var code := DisplayServer.keyboard_get_keycode_from_physical(physical)
	return code if code and code != KEY_UNKNOWN else physical

func _key_name(physical: int) -> String:
	return OS.get_keycode_string(_logical(physical))

func _owner(physical: int) -> String:
	var code := _logical(physical)
	for action in SavedVariables.get_keybinds():
		if SavedVariables.get_keybinds()[action] == code:
			return LABELS.get(action, action)
	return ""

func _ready() -> void:
	# Keep a separate copy of the real inputs. The stock controller synthesizes
	# move_forward during two-button movement, then releases it unless W is down.
	InputMap.add_action(MIRROR, InputMap.action_get_deadzone("move_forward"))
	for event in InputMap.action_get_events("move_forward"):
		if not event is InputEventKey:
			InputMap.action_add_event(MIRROR, event)
	process_physics_priority = 100
	for action in ["jump", "tab"]:
		original[action] = InputMap.action_get_events(action).filter(func(e): return e is InputEventKey)
	var saved = SavedVariables.config_file.get_value("tw_controls", "movement", {})
	if saved is Dictionary and saved.size() == DEFAULTS.size():
		var seen := []
		for action in DEFAULTS:
			var code = saved.get(action)
			if not code is int or code <= 0 or code in seen or code & KEY_MODIFIER_MASK:
				break
			if code in [KEY_ESCAPE, KEY_UNKNOWN, KEY_P]:
				break
			seen.append(code)
		if seen.size() == DEFAULTS.size() and not _missing_action(saved):
			bindings.merge(saved, true)
	_apply()
	get_tree().scene_changed.connect(_setup)

func _physics_process(_delta: float) -> void:
	if Input.is_action_pressed("left_click") and Input.is_action_pressed("right_click"):
		var strength := Input.get_action_raw_strength(MIRROR)
		if strength > 0:
			Input.action_press("move_forward", strength)
		else:
			Input.action_release("move_forward")

func _apply() -> void:
	for action in DEFAULTS.keys() + original.keys() + [MIRROR]:
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				InputMap.action_erase_event(action, event)
		if original.has(action):
			for event in original[action]:
				if not event.physical_keycode in bindings.values():
					InputMap.action_add_event(action, event)
		else:
			var key := InputEventKey.new()
			key.physical_keycode = bindings["move_forward" if action == MIRROR else action]
			InputMap.action_add_event(action, key)

func _missing_action(candidate: Dictionary) -> String:
	for action in original:
		if original[action].all(func(e): return e.physical_keycode in candidate.values()):
			return action
	return ""

func _commit(candidate: Dictionary) -> void:
	_resume_keys()
	bindings = candidate
	_apply()
	GameEvents.emit_variable_saved("tw_controls", "movement", bindings)
	_finish()

func _button(parent: Node, title: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _setup() -> void:
	var scene := get_tree().current_scene
	menu = scene.find_child("ControlMenu", true, false)
	if not menu:
		return
	var column: VBoxContainer = menu.reset_key_button.get_parent().get_parent()
	column.add_theme_constant_override("separation", 7)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	column.add_child(grid)
	column.move_child(grid, 1)
	for action in DEFAULTS:
		var label := Label.new()
		label.text = LABELS[action]
		label.add_theme_font_size_override("font_size", 23)
		grid.add_child(label)
		var button := _button(grid, "", _begin.bind(action))
		button.custom_minimum_size.x = 147
		button.clip_text = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons[action] = button
	var row := HBoxContainer.new()
	grid.add_sibling(row)
	notice = Label.new()
	notice.add_theme_font_size_override("font_size", 17)
	notice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notice.clip_text = true
	row.add_child(notice)
	reset = _button(row, "還原 WASD", _restore)
	accept = _button(row, "確定", func(): _commit(pending))
	cancel = _button(row, "取消", _finish)
	for i in menu.buttons.size():
		menu.buttons[i].pressed.connect(_begin.bind(menu.saved_var_keys[i]))
	menu.control_margin_container.visibility_changed.connect(_finish)
	menu.visibility_changed.connect(_finish)
	menu.tree_exiting.connect(_finish)
	_finish()
	# Input travels in reverse tree order. Capture before PauseMenu and GUI navigation.
	var catcher := Capture.new()
	catcher.handler = _capture
	scene.add_child(catcher)

class Capture extends Node:
	var handler: Callable
	func _input(event: InputEvent) -> void:
		if event is InputEventKey and handler.call(event):
			get_viewport().set_input_as_handled()

func _begin(action: String) -> void:
	_finish()
	editing = action
	var button: Button = buttons[action] if action in buttons else menu.buttons[menu.saved_var_keys.find(action)]
	button.text = "請按鍵"
	notice.text = "按 Esc 取消"
	_suspend_keys()

func _suspend_keys() -> void:
	# GUI handling alone cannot stop Input polling by movement and targeting.
	for name in LABELS.keys() + [MIRROR]:
		var keys := InputMap.action_get_events(name).filter(func(e): return e is InputEventKey)
		suspended[name] = keys
		for key in keys:
			InputMap.action_erase_event(name, key)

func _resume_keys() -> void:
	for action in suspended:
		for event in suspended[action]:
			InputMap.action_add_event(action, event)
	suspended.clear()

func _finish(message := "") -> void:
	_resume_keys()
	held_modifier = KEY_NONE
	editing = ""
	pending = {}
	menu.awaited_key = null
	menu.awaiting_ui = false
	for i in menu.buttons.size():
		menu.buttons[i].text = OS.get_keycode_string(SavedVariables.get_keybinds()[menu.saved_var_keys[i]])
	for action in buttons:
		buttons[action].text = _key_name(bindings[action])
		buttons[action].tooltip_text = buttons[action].text
		# Old profiles could already have a shortcut on WASD. Keep both
		# available until the player explicitly moves one of them.
		var owner := _owner(bindings[action])
		if not message and owner:
			message = "%s 同時用於%s，請改鍵" % [buttons[action].text, owner]
	notice.text = message
	notice.tooltip_text = message
	accept.hide()
	cancel.hide()
	reset.show()

func _confirm(candidate: Dictionary, message: String) -> void:
	_suspend_keys()
	pending = candidate
	notice.text = message
	notice.tooltip_text = message
	reset.hide()
	accept.show()
	cancel.show()

func _restore() -> void:
	_finish()
	for physical in DEFAULTS.values():
		var owner := _owner(physical)
		if owner:
			_finish("請先更改「%s」按鍵" % owner)
			return
	_commit(DEFAULTS.duplicate())

func _capture(event: InputEventKey) -> bool:
	if editing.is_empty() and pending.is_empty():
		return false
	var action := editing
	var physical := event.physical_keycode if event.physical_keycode else event.keycode
	if event.echo:
		return true
	if not event.pressed:
		if held_modifier != KEY_NONE and held_modifier == physical:
			_finish()
			_propose(action, physical, event.keycode)
		return true
	if event.keycode == KEY_ESCAPE or event.physical_keycode == KEY_ESCAPE:
		_finish()
		return true
	if action.is_empty():
		return true
	# A modifier is a single key only if released without pressing another key.
	if held_modifier != KEY_NONE:
		_finish("移動請使用單鍵")
		return true
	if physical in [KEY_CTRL, KEY_SHIFT, KEY_ALT, KEY_META]:
		if action in DEFAULTS:
			held_modifier = physical
			return true
		if action != "move_ui":
			return true
	_finish()
	if action in DEFAULTS:
		if event.get_modifiers_mask() or not physical or physical == KEY_UNKNOWN:
			_finish("移動請使用單鍵")
		else:
			_propose(action, physical, event.keycode)
	else:
		var code := event.get_keycode_with_modifiers()
		if physical in bindings.values():
			_finish("此鍵已用於%s" % LABELS[bindings.find_key(physical)])
		elif physical == KEY_P or physical in [KEY_L, KEY_SPACE, KEY_TAB, KEY_HOME]:
			_finish("此鍵已有其他用途")
		elif code in SavedVariables.get_keybinds().values() and code != SavedVariables.get_keybinds()[action]:
			_finish("此鍵已有其他用途")
		else:
			GameEvents.emit_variable_saved("keybinds", action, code)
			_finish()
	return true

func _propose(action: String, code: int, logical: int) -> void:
	if bindings[action] == code:
		return
	for other in SavedVariables.get_keybinds():
		if SavedVariables.get_keybinds()[other] in [logical, _logical(code)]:
			_finish("此鍵已用於%s" % LABELS.get(other, other))
			return
	if code == KEY_P:
		_finish("此鍵已用於暫停")
		return
	var candidate := bindings.duplicate()
	candidate[action] = code
	var swap = bindings.find_key(code)
	if swap != null:
		candidate[swap] = bindings[action]
		_confirm(candidate, "交換「%s」和「%s」的按鍵？" % [LABELS[action], LABELS[swap]])
		return
	var missing := _missing_action(candidate)
	if missing:
		_finish("須保留一個%s鍵" % LABELS[missing])
		return
	for other in original:
		if original[other].any(func(e): return e.physical_keycode == code):
			var remaining = original[other].filter(func(e): return not e.physical_keycode in candidate.values())
			_confirm(candidate, "%s改用 %s，%s 給%s？" % [LABELS[other], _key_name(remaining[0].physical_keycode), _key_name(code), LABELS[action]])
			return
	_commit(candidate)
