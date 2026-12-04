# SPDX-License-Identifier: GPL-3.0-only
extends "res://scenes/dsr/p6/seq_wyrm1.gd"

const STRATEGY_ID := 3
# Each anchor stays on its spot. The corresponding DPS can cross to another anchor.
const ANCHORS := {"h1": "left", "r2": "melee", "h2": "right"}
const PARTNERS := {"h1": "m1", "r2": "r1", "h2": "m2"}


func move_wyrm_pre() -> void:
	wb1_index = get_node("/root/DsrSavedVariables").get_data("p6", "wb_1")
	if wb1_index != STRATEGY_ID:
		super.move_wyrm_pre()
		return
	var spots: Dictionary = pc_positions["wyrm1"]
	for anchor: String in ANCHORS:
		party[anchor].move_to(spots[ANCHORS[anchor]])
	party["m1"].move_to(Vector2(-14, 31))
	party["r1"].move_to(Vector2(0, 24))
	party["m2"].move_to(Vector2(14, 31))
	party["t1"].move_to(spots["t1"])
	party["t2"].move_to(spots["t2"])


func move_to_wyrm_pos() -> void:
	if wb1_index != STRATEGY_ID:
		super.move_to_wyrm_pos()
		return
	var spots: Dictionary = pc_positions["wyrm1"]
	if orb_config == 2:
		party["t1"].move_to(spots["tanks"])
		party["t2"].move_to(spots["tanks"])

	var same_color: Array[String] = []
	var destinations := ANCHORS.duplicate()
	for anchor: String in ANCHORS:
		var anchor_line: String = party_tether.find_key(party[anchor])
		var partner_line: String = party_tether.find_key(party[PARTNERS[anchor]])
		if anchor_line.begins_with("ice") == partner_line.begins_with("ice"):
			same_color.append(anchor)
	# With exactly three ice and three fire tethers there are either zero or two.
	if same_color.size() == 2:
		destinations[same_color[0]] = ANCHORS[same_color[1]]
		destinations[same_color[1]] = ANCHORS[same_color[0]]
	for anchor: String in ANCHORS:
		party[PARTNERS[anchor]].move_to(spots[destinations[anchor]])
