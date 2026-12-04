# SPDX-License-Identifier: GPL-3.0-only
extends RefCounted


static func apply(menu: Node) -> void:
	for column in menu.find_children("*", "VBoxContainer", true, false):
		align_column(column)
	for label in menu.find_children("*", "Label", true, false):
		if label.get_parent() is BaseButton:
			label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			label.offset_left = 6
			label.offset_right = -6
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	for button in menu.find_children("*", "Button", true, false):
		if button is CheckButton or button.name.begins_with("TaiwanPreset"):
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT


static func align_column(column: VBoxContainer) -> void:
	var fields: Array[Label] = []
	var width := 0.0
	for row in column.get_children():
		if not row is HBoxContainer:
			continue
		for child in row.get_children():
			if child is Label:
				fields.append(child)
				width = maxf(width, child.get_combined_minimum_size().x)
				break
	for label in fields:
		var row: HBoxContainer = label.get_parent()
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.add_theme_constant_override("separation", 8)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.custom_minimum_size.x = width
		for child in row.get_children():
			if child is Control:
				child.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			if child is Button and child.get_index() > label.get_index():
				child.alignment = HORIZONTAL_ALIGNMENT_LEFT
