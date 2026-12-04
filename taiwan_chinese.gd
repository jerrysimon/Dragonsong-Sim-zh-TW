extends Node

var wroth_tuufless: Script = preload("res://wroth_tuufless.gd")
var wyrmsbreath_1: Script = preload("res://wyrmsbreath_1.gd")
var wyrmsbreath_2: Script = preload("res://wyrmsbreath_2.gd")
var p6_menu: Script = preload("res://p6_tuufless_menu.gd")
const SETTINGS_ALIGNMENT = preload("res://settings_alignment.gd")
const STRINGS = preload("res://taiwan_chinese_strings.gd")
const FONT_NAME = "NotoSansCJKtc-Regular.otf"
const SCAN_INTERVAL = 0.10
const P6_SEQUENCE_INDEX := 3
const P6_DEFAULTS_VERSION := 1

var _font := FontFile.new()
var _font_ready := false
var _styled_fonts: Dictionary = {}
var _elapsed := SCAN_INTERVAL
var _scene: Node


func _ready() -> void:
	wroth_tuufless.take_over_path("res://scenes/dsr/p6/seq_wroth.gd")
	wyrmsbreath_1.take_over_path("res://scenes/dsr/p6/seq_wyrm1.gd")
	wyrmsbreath_2.take_over_path("res://scenes/dsr/p6/seq_wyrm2.gd")
	p6_menu.take_over_path("res://scenes/dsr/p6/p6_enc_menu.gd")
	_font_ready = _font.load_dynamic_font(ProjectSettings.globalize_path("res://" + FONT_NAME)) == OK
	if not _font_ready:
		push_warning("Unable to load the Traditional Chinese font: " + FONT_NAME)
	_apply_p6_defaults()
	_register_presets()


func _apply_p6_defaults() -> void:
	var settings := get_node("/root/DsrSavedVariables")
	var guide := {
		"wb_1": wyrmsbreath_1.STRATEGY_ID,
		"wb_2": settings.wb_2.STATIC,
		"wroth": wroth_tuufless.STRATEGY_ID,
	}
	for preset: Dictionary in settings.defaults.values():
		preset["p6"].merge(guide, true)

	if settings.config_file.get_value("p6", "tw_defaults_version", 0) >= P6_DEFAULTS_VERSION:
		return
	# -1 is the simulator's sentinel for using the active preset.
	for key: String in guide:
		settings.save_data["p6"][key] = -1
	settings.save_data["settings"]["selected_seq"] = P6_SEQUENCE_INDEX
	settings.save_data["p6"]["tw_defaults_version"] = P6_DEFAULTS_VERSION
	settings.set_defaults()
	settings.save()


func _process(delta: float) -> void:
	var current := get_tree().current_scene
	_elapsed += delta
	if current == _scene and _elapsed < SCAN_INTERVAL:
		return
	_scene = current
	_elapsed = 0.0
	if is_instance_valid(_scene):
		if get_window().title == "DSR Sim":
			get_window().title = "絕龍詩模擬器"
		_visit(_scene)


func _visit(node: Node) -> void:
	if node.name == &"WaymarkMenu":
		_install_preset_buttons(node)

	if (node is Label or node is Button or node is Label3D) and node.name not in [&"Custom1Label", &"Custom2Label"]:
		_translate_text(node)
	elif node is Label and node.name in [&"Custom1Label", &"Custom2Label"]:
		if node.text in ["Custom 1", "Custom 2"]:
			_translate_text(node)
		else:
			_style_text(node)

	if node is Control:
		var tip: String = node.tooltip_text
		var translated := _translate(tip)
		if translated != tip:
			_style_control(node)
			node.tooltip_text = translated

	if node is TextEdit or node is LineEdit:
		var placeholder: String = node.placeholder_text
		var translated := _translate(placeholder)
		if translated != placeholder:
			_style_control(node)
			node.placeholder_text = translated

	if node is OptionButton or node is PopupMenu or node is ItemList:
		for index in range(node.item_count):
			var old: String = node.get_item_text(index)
			var translated := _translate(old)
			if translated != old:
				if node is PopupMenu:
					_add_fallback(node.get_theme_font("font"))
				else:
					_style_control(node)
					if node is OptionButton:
						_add_fallback(node.get_popup().get_theme_font("font"))
				node.set_item_text(index, translated)

	for child in node.get_children():
		_visit(child)

	if node is OptionButton:
		node.alignment = HORIZONTAL_ALIGNMENT_LEFT
		node.layout_direction = Control.LAYOUT_DIRECTION_LTR
	if node.name in [&"EncounterMenu", &"ControlMenu", &"WaymarkMenu"] and not node.has_meta(&"settings_aligned"):
		SETTINGS_ALIGNMENT.apply(node)
		node.set_meta(&"settings_aligned", true)


func _translate_text(node: Node) -> void:
	var old: String = node.text
	var translated := _translate(old)
	if translated != old:
		_style_text(node)
		node.text = translated


func _style_text(node: Node) -> void:
	if node is Label3D:
		_add_fallback(node.font)
		if _font_ready and node.font == null:
			node.font = _font
		return
	if node is Label and node.label_settings != null:
		_add_fallback(node.label_settings.font)
	_style_control(node)


func _style_control(node: Control) -> void:
	_add_fallback(node.get_theme_font("font"))
	_add_fallback(node.get_theme_font("font", "TooltipLabel"))


func _add_fallback(base: Font) -> void:
	if not _font_ready or not is_instance_valid(base) or base == _font:
		return
	var id := base.get_instance_id()
	if _styled_fonts.has(id):
		return
	var fallbacks := base.fallbacks
	fallbacks.append(_font)
	base.fallbacks = fallbacks
	_styled_fonts[id] = base


func _translate(value: String) -> String:
	if STRINGS.EXACT.has(value):
		return STRINGS.EXACT[value]
	if value.begins_with("Warning: Encounter ID does not match "):
		return "副本 ID 與 %s 不符。" % value.trim_prefix("Warning: Encounter ID does not match ").trim_suffix(".")
	if value.begins_with("Not enough targets hit by "):
		return "%s 命中的目標不足。" % _term(value.trim_prefix("Not enough targets hit by "))
	if value.begins_with("Multiple targets were hit by "):
		return "%s 命中了多個目標。" % _term(value.trim_prefix("Multiple targets were hit by "))
	if " was hit by " in value:
		var parts := value.split(" was hit by ", false, 1)
		if parts.size() == 2:
			return "%s 被%s擊中。" % [_term(parts[0]), _term(parts[1])]
	if value.ends_with(" hit deathwall."):
		return "%s 碰到場地邊界。" % _term(value.trim_suffix(" hit deathwall."))
	if value.ends_with(" did not stretch tether."):
		return "%s 未拉開連線。" % _term(value.trim_suffix(" did not stretch tether."))
	return value


func _term(value: String) -> String:
	var clean := value.trim_suffix(".")
	return STRINGS.EXACT.get(clean, clean)


const EXTRA_PRESETS = [
	{
		"Name": "TW_龍詩場標",
		"MapID": 788,
		"A": {
			"X": 100,
			"Y": 0,
			"Z": 86.8,
			"Active": true
		},
		"B": {
			"X": 113.199,
			"Y": 0,
			"Z": 100,
			"Active": true
		},
		"C": {
			"X": 100,
			"Y": 0,
			"Z": 113.199,
			"Active": true
		},
		"D": {
			"X": 86.8,
			"Y": 0,
			"Z": 100,
			"Active": true
		},
		"One": {
			"X": 109.333,
			"Y": 0,
			"Z": 90.666,
			"Active": true
		},
		"Two": {
			"X": 109.333,
			"Y": 0,
			"Z": 109.333,
			"Active": true
		},
		"Three": {
			"X": 90.666,
			"Y": 0,
			"Z": 109.333,
			"Active": true
		},
		"Four": {
			"X": 90.666,
			"Y": 0,
			"Z": 90.666,
			"Active": true
		}
	}
]

func _register_presets() -> void:
	var dsr = get_node_or_null("/root/DsrGlobal")
	if dsr == null:
		return
	var key_map = {"A": "wm_a", "B": "wm_b", "C": "wm_c", "D": "wm_d", "One": "wm_1", "Two": "wm_2", "Three": "wm_3", "Four": "wm_4"}
	for i in EXTRA_PRESETS.size():
		var source: Dictionary = EXTRA_PRESETS[i]
		var preset := {"name": source.Name}
		for key in key_map:
			var mark: Dictionary = source[key]
			var position := Vector2((mark.X - 100.0) * 2.0, (mark.Z - 100.0) * 2.0)
			preset[key_map[key]] = position if mark.Active else Vector2(999.0, 999.0)
		dsr.waymarks["tw_dsr_slot_%d" % (20 + i)] = preset


func _install_preset_buttons(menu: Node) -> void:
	if menu.has_meta("taiwan_presets"):
		return
	var slot := menu.find_child("ButtonSlot3", true, false)
	var controller = menu.get("waymark_controller")
	if slot == null or controller == null:
		return
	menu.set_meta("taiwan_presets", true)
	var list := slot.get_parent()
	var dsr = get_node("/root/DsrGlobal")
	for i in EXTRA_PRESETS.size():
		var key := "tw_dsr_slot_%d" % (20 + i)
		var button := Button.new()
		button.name = "TaiwanPreset%d" % i
		button.text = dsr.waymarks[key].name
		button.custom_minimum_size.y = slot.get_combined_minimum_size().y
		_style_text(button)
		list.add_child(button)
		list.move_child(button, slot.get_index() + 1 + i)
		button.pressed.connect(_select_preset.bind(controller, key))


func _select_preset(controller: Node, key: String) -> void:
	var dsr = get_node("/root/DsrGlobal")
	controller.wm_scene.set_waymarks(dsr.waymarks[key].duplicate())
	get_node("/root/GameEvents").emit_encounter_variable_saved("waymarks", "active", key)
