# SPDX-License-Identifier: GPL-3.0-only
extends "res://scenes/dsr/p6/seq_wroth.gd"

const STRATEGY_ID := 2
const MARKERS := {
	"sp1": "tar_1", "sp2": "tar_2", "sp3": "tar_3", "sp4": "tar_4",
	"st1": "stop_1", "fr1": "link_1", "st2": "stop_2", "fr2": "link_2",
}
# Coordinates for the south exit. Reflect only north/south for the north exit.
# The stagger fits all four spreads between Nidhogg and the centre puddle.
const WING := {
	"sp1": Vector2(-44, -6), "sp2": Vector2(-34, 6),
	"sp3": Vector2(-24, -6), "sp4": Vector2(-14, 6),
	"st1": Vector2(18, 0), "fr1": Vector2(19, 1),
	"st2": Vector2(40, 0), "fr2": Vector2(39, 1),
}
const TAIL := {
	# Stay close enough to pass Mortal Vow even when the tanks draw opposite ends.
	"sp1": Vector2(-36, 20), "sp2": Vector2(-26, 31),
	"sp3": Vector2(-16, 20), "sp4": Vector2(-6, 31),
	"st1": Vector2(16, 23), "fr1": Vector2(17, 24),
	"st2": Vector2(35, 20), "fr2": Vector2(36, 21),
}

var marked_strategy: int


func add_player_markers() -> void:
	var settings := get_node("/root/DsrSavedVariables")
	marked_strategy = settings.get_data("p6", "wroth")
	if marked_strategy != STRATEGY_ID:
		super.add_player_markers()
		return
	if settings.get_data("p6", "t_markers") == settings.t_markers.NONE:
		return
	for slot: String in party_wroth:
		target_marker_controller.add_marker(MARKERS[slot], party_wroth[slot])


func move_to_spread() -> void:
	# Resolve the positions for the marks already displayed on this pull.
	if marked_strategy != STRATEGY_ID:
		var settings := get_node("/root/DsrSavedVariables")
		if settings.get_data("p6", "wroth") == STRATEGY_ID and marked_strategy == settings.wroth.J_RELATIVE:
			move_party("n_spread" if south_orb else "s_spread", "wing" if hot_wing else "tail")
		else:
			super.move_to_spread()
		return
	var layout := WING if hot_wing else TAIL
	var axis := Vector2(1, 1 if south_orb else -1)
	for slot: String in party_wroth:
		party_wroth[slot].move_to(layout[slot] * axis)


func move_tanks_to_middle() -> void:
	if marked_strategy != STRATEGY_ID:
		super.move_tanks_to_middle()
		return
	# Black 4 is already outside the vow pass; only the two tanks move in.
	party["t1"].move_to(Vector2(1, 1))
	party["t2"].move_to(Vector2(-1, -1))
