# SPDX-License-Identifier: GPL-3.0-only
extends "res://scenes/dsr/p6/p6_enc_menu.gd"

const BREATH_1 = preload("res://wyrmsbreath_1.gd")
const TUUFLESS = preload("res://wroth_tuufless.gd")


func _ready() -> void:
	wb_1_button.add_item("攻略三角（補師、D4 固定）", BREATH_1.STRATEGY_ID)
	wb_1_button.fit_to_longest_item = true
	wb_2_button.set_item_text(1, "固定式（中文攻略）")
	wb_2_button.fit_to_longest_item = true
	wb_1_button.get_parent().get_node("Opt1InfoIcon").tooltip_text = "攻略三角：左下 H1／D1、中間 D4／D3、右下 H2／D2。兩組同色時由機動 DPS 互換。"
	wb_2_button.get_parent().get_node("Opt5InfoIcon").tooltip_text = "固定式：H1、D4、D2 在北，H2、D3、D1 在南。單吃點為 MT 西北、ST 東南；雙亮時雙坦到中央分攤。"
	wroth_spread_button.add_item("Tuufless（黑找黑、白找白）", TUUFLESS.STRATEGY_ID)
	wroth_spread_button.fit_to_longest_item = true
	wroth_spread_button.tooltip_text = "Tuufless 由黑龍往白龍：黑1、黑2、黑3、黑4、白1、白2。\n白點與無點以同號的禁止和鎖鏈配對。"
	super._ready()
