extends Control

var hud: GameHUD
var status_label: Label
var detail_label: Label
var action_box: VBoxContainer


func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.backdrop(self, "arid_frontier", 0.38)
	_build_map()
	hud = GameHUD.new()
	add_child(hud)
	hud.request_title.connect(_to_title)
	hud.status_text.connect(_set_status)
	GameState.message.connect(_set_status)
	_refresh_node()
	UIKit.focus_first(self)


func _build_map() -> void:
	var wrap := UIKit.vbox(8)
	add_child(UIKit.margin(wrap, 16))
	wrap.offset_top = 86
	wrap.offset_bottom = -12
	wrap.add_child(UIKit.label("ARID FRONTIER  ·  CONTESTED TERRITORY", 22, UIKit.AMBER))
	detail_label = UIKit.label("", 15, UIKit.TEXT)
	wrap.add_child(detail_label)
	status_label = UIKit.label("", 14, UIKit.COBALT)
	wrap.add_child(status_label)

	var nodes := UIKit.hbox(8)
	wrap.add_child(nodes)
	for node_id in ["landing_pad", "sandstone_bazaar", "scrap_canyon", "relay_outpost", "grelok_citadel"]:
		var data: Dictionary = GameData.FRONTIER_NODES[node_id]
		var btn := UIKit.button(str(data.get("name", node_id)), 48)
		btn.pressed.connect(_travel.bind(node_id))
		nodes.add_child(btn)

	var panel := UIKit.panel()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wrap.add_child(panel)
	action_box = UIKit.vbox(8)
	panel.add_child(action_box)


func _travel(node_id: String) -> void:
	GameState.frontier_node = node_id
	GameState.gain_skill("Astrogation")
	SaveManager.autosave()
	_refresh_node()


func _refresh_node() -> void:
	for child in action_box.get_children():
		child.queue_free()
	var node_id := GameState.frontier_node
	var data: Dictionary = GameData.FRONTIER_NODES.get(node_id, {})
	detail_label.text = "%s — %s" % [data.get("name", node_id), data.get("detail", "")]
	match node_id:
		"landing_pad":
			_add_action("Return to Imperial Space Station", _return_station)
			action_box.add_child(UIKit.label("The shuttle pad is quiet. Dust ticks against the hull.", 14, UIKit.MUTED))
		"sandstone_bazaar":
			_add_action("Engage Frontier Raiders", _fight_raiders)
			_add_action("Sell Scrap & Cores to the Bazaar Buyer", _sell_scrap)
			action_box.add_child(UIKit.label("Quest: clear 2 raider packs. Cleared %d/2." % GameState.raider_packs_cleared, 14, UIKit.MUTED))
		"scrap_canyon":
			_add_action("Work Salvage / Mining Node", _salvage)
			_add_action("Hunt Dune Stalkers", _fight_stalkers)
			action_box.add_child(UIKit.label("Energy Cores recovered: %d/3." % GameState.cores_salvaged, 14, UIKit.MUTED))
		"relay_outpost":
			_add_action("Assault Rogue Sentinels", _fight_sentinels)
			action_box.add_child(UIKit.label("Relay status: %s" % ("Imperial control restored" if GameState.sentinels_cleared else "held by rogue machines"), 14, UIKit.MUTED))
		"grelok_citadel":
			action_box.add_child(UIKit.art_rect("grelok_boss", Vector2(0, 180)))
			_add_action("Challenge Warlord Grelok", _fight_grelok)
			action_box.add_child(UIKit.label("Multi-phase turn-based boss fight. Bring stims, mana, and a plan.", 14, UIKit.MUTED))
	UIKit.focus_first(action_box)


func _add_action(text: String, callback: Callable) -> void:
	var btn := UIKit.button(text)
	btn.pressed.connect(callback)
	action_box.add_child(btn)


func _return_station() -> void:
	GameState.location = "station"
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_station()


func _fight_raiders() -> void:
	_begin_fight("bazaar_raiders", "Frontier Raiders", ["frontier_raider", "frontier_raider"], "arid_frontier")


func _fight_stalkers() -> void:
	_begin_fight("dune_stalkers", "Dune Stalkers", ["dune_stalker", "dune_stalker"], "arid_frontier")


func _fight_sentinels() -> void:
	_begin_fight("relay_sentinels", "Rogue Sentinels", ["rogue_sentinel", "rogue_sentinel"], "sallet_skirmish")


func _fight_grelok() -> void:
	if GameState.grelok_defeated:
		_set_status("The citadel is already broken. Return to Command if the bounty is open.")
		return
	_begin_fight("grelok_boss", "Warlord Grelok", ["grelok"], "grelok_boss")


func _begin_fight(encounter_id: String, title: String, enemies: Array, backdrop: String) -> void:
	GameState.start_encounter({
		"id": encounter_id,
		"title": title,
		"enemies": enemies,
		"backdrop": backdrop,
		"can_retreat": encounter_id != "grelok_boss",
		"arena": false,
		"wager": 0,
	}, "frontier")
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_combat()


func _salvage() -> void:
	var skill := GameState.skill_value("Salvage & Mining")
	var roll := randf() * 100.0
	GameState.gain_skill("Salvage & Mining")
	GameState.stamina = maxf(0.0, GameState.stamina - 8.0)
	if roll < 18.0 + skill * 0.4:
		GameState.add_item("energy_core")
		GameState.note_salvage_core()
		var pay := int(round(12.0 * GameState.credit_multiplier()))
		GameState.credits += pay
		_set_status("You cut an Energy Core from the wreck (+%d CR finder's dust)." % pay)
	elif roll < 70.0 + skill * 0.2:
		GameState.add_item("scrap_metal")
		GameState.add_item("scrap_metal")
		var pay := int(round((8.0 + skill * 0.1) * GameState.credit_multiplier()))
		GameState.credits += pay
		_set_status("Salvage haul: Scrap Metal x2 and %d CR." % pay)
	else:
		_set_status("The node is stripped slag. Salvage & Mining still ticks upward.")
	if GameState.skill_value("Cyber-Engineering") > 0.0 and randf() < 0.35:
		GameState.gain_skill("Cyber-Engineering")
	SaveManager.autosave()
	hud.refresh()
	_refresh_node()


func _sell_scrap() -> void:
	var sold := 0
	var gained := 0
	for item_id in ["scrap_metal", "energy_core"]:
		while GameState.count_item(item_id) > 0:
			if item_id == "energy_core" and GameState.quest_step == 2 and GameState.count_item("energy_core") <= (3 - GameState.cores_salvaged + GameState.count_item("energy_core")):
				# Keep cores while the salvage quest still needs them.
				if GameState.cores_salvaged < 3:
					break
			GameState.remove_item(item_id, 1)
			var price := GameData.vendor_price(item_id, GameState.skill_value("Mercantile"), false)
			GameState.credits += price
			gained += price
			sold += 1
	if sold == 0:
		_set_status("No spare scrap to sell. Quest cores stay in your pack until Command's salvage step is done.")
	else:
		GameState.gain_skill("Mercantile")
		_set_status("Bazaar buyer pays %d CR for %d lots." % [gained, sold])
	SaveManager.autosave()
	hud.refresh()


func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text
	if hud:
		hud.refresh()


func _to_title() -> void:
	get_tree().get_first_node_in_group("main").show_title()
