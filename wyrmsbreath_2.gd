# SPDX-License-Identifier: GPL-3.0-only
extends "res://scenes/dsr/p6/seq_wyrm2.gd"


func move_wyrm_pre() -> void:
	# The player may have chosen a strategy after entering P6.
	wb2_index = get_node("/root/DsrSavedVariables").get_data("p6", "wb_2")
	super.move_wyrm_pre()
