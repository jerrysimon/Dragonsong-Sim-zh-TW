# SPDX-License-Identifier: GPL-3.0-only
extends Node

# These two layers in v1.2.0 manage their own visibility, including while paused
# or between casts. A sibling handle lets the player edit an idle cast bar.
const BARS := {
	"target_cast_bar": ["目標施法條", "dsr_target_cast_bar"],
	"enemy_cast_bar": ["敵方施法列表", "dsr_enemy_cast_list"],
}


func _ready() -> void:
	get_tree().scene_changed.connect(_install)


func _install() -> void:
	var scene := get_tree().current_scene
	var reset := scene.find_child("MoveUIResetButton", true, false)
	if not reset:
		return
	for group: String in BARS:
		for bar: CanvasLayer in get_tree().get_nodes_in_group(group):
			if not scene.is_ancestor_of(bar) or bar is MovableCanvasLayer:
				continue
			var container := bar.get_node("MarginContainer") as MarginContainer
			var overlay := CanvasLayer.new()
			overlay.layer = bar.layer
			bar.add_sibling(overlay)
			var handle := CastHandle.new()
			handle.name = "Edit" + str(bar.name)
			overlay.add_child(handle)
			handle.setup(container, BARS[group][0], BARS[group][1])
			reset.reset_position.connect(handle.restore_defaults)


class CastHandle extends Panel:
	var target: MarginContainer
	var key: String
	var original_offsets: Rect2
	var original_scale: Vector2
	var fraction := Vector2.ZERO
	var customized := false
	var dragging := false
	var grab_offset := Vector2.ZERO

	func setup(container: MarginContainer, title: String, settings_key: String) -> void:
		target = container
		key = settings_key
		original_offsets = Rect2(
			Vector2(target.offset_left, target.offset_top),
			Vector2(target.offset_right - target.offset_left, target.offset_bottom - target.offset_top))
		original_scale = target.scale
		mouse_default_cursor_shape = Control.CURSOR_MOVE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.267, 0.267, 0.267, 0.88)
		style.border_color = Color(0.78, 0.50, 0.36)
		style.set_border_width_all(2)
		add_theme_stylebox_override("panel", style)
		var caption := Label.new()
		caption.text = title
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var translator = get_node("/root/TaiwanChinese")
		if translator._font_ready:
			caption.add_theme_font_override("font", translator._font)
		add_child(caption)
		caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		if SavedVariables.has_data("ui_scales", key):
			var saved_scale = SavedVariables.get_data("ui_scales", key)
			if saved_scale is Vector2 and saved_scale.is_finite():
				target.scale = Vector2.ONE * clampf(saved_scale.x, 0.5, 2.0)
		if SavedVariables.has_data("ui_positions", key):
			var saved = SavedVariables.get_data("ui_positions", key)
			if saved is Vector2 and saved.is_finite():
				fraction = saved.clamp(Vector2.ZERO, Vector2.ONE)
				customized = true
		target.item_rect_changed.connect(_sync, CONNECT_DEFERRED)
		get_viewport().size_changed.connect(_sync, CONNECT_DEFERRED)
		GameEvents.toggle_move_ui.connect(_toggle_editing)
		_toggle_editing(Global.is_moving_ui)

	func _travel() -> Vector2:
		return (get_viewport_rect().size - target.size * target.scale).max(Vector2.ZERO)

	func _sync() -> void:
		if not is_instance_valid(target):
			return
		if customized:
			var desired := fraction * _travel()
			if not target.position.is_equal_approx(desired):
				target.position = desired
		var rect := target.get_global_rect()
		position = rect.position
		size = rect.size

	func _toggle_editing(enabled: bool) -> void:
		if not enabled:
			_finish_drag()
		visible = enabled
		_sync()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					grab_offset = event.position
					dragging = true
				else:
					_finish_drag()
			elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				var step := 0.05 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -0.05
				var top_left := position
				target.scale = Vector2.ONE * clampf(target.scale.x + step, 0.5, 2.0)
				_place(top_left)
				GameEvents.emit_variable_saved("ui_scales", key, target.scale)
				GameEvents.emit_variable_saved("ui_positions", key, fraction)
			accept_event()
		elif dragging and event is InputEventMouseMotion:
			_place(position + event.position - grab_offset)
			accept_event()

	func _place(point: Vector2) -> void:
		var travel := _travel()
		fraction = point.clamp(Vector2.ZERO, travel) / travel.max(Vector2.ONE)
		customized = true
		_sync()

	func _finish_drag() -> void:
		if dragging and customized:
			GameEvents.emit_variable_saved("ui_positions", key, fraction)
		dragging = false

	func restore_defaults() -> void:
		dragging = false
		customized = false
		target.scale = original_scale
		target.offset_left = original_offsets.position.x
		target.offset_top = original_offsets.position.y
		target.offset_right = original_offsets.end.x
		target.offset_bottom = original_offsets.end.y
		GameEvents.emit_variable_removed("ui_positions", key)
		GameEvents.emit_variable_removed("ui_scales", key)
		_sync()
