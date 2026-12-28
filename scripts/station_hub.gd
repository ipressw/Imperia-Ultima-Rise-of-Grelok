extends Control

var hud: GameHUD
var status_label: Label
var panel_host: Control
var panel_title: Label
var panel_body: VBoxContainer
var current_panel: String = ""


func _ready() -> void:
	UIKit.full_rect(self)
	UIKit.backdrop(self, "space_station_hub", 0.28)
	_build_hotspots()
	_build_bottom_bar()
	_build_panel()
	hud = GameHUD.new()
	add_child(hud)
	hud.request_title.connect(_to_title)
	hud.status_text.connect(_set_status)
	GameState.message.connect(_set_status)
	_set_status("Imperial Space Station. Choose a substation.")
	UIKit.focus_first(self)


func _build_hotspots() -> void:
	var layer := Control.new()
	UIKit.full_rect(layer)
	layer.offset_top = 82
	layer.offset_bottom = -118
	add_child(layer)
	_hotspot(layer, "TRADE\nSUBSTATION", 0.02, 0.04, 0.28, 0.28, "trade")
	_hotspot(layer, "HANGAR\nSUBSTATION", 0.70, 0.04, 0.98, 0.28, "hangar")
	_hotspot(layer, "CENTER PLAZA\nIMPERIUM", 0.36, 0.28, 0.64, 0.62, "plaza")
	_hotspot(layer, "HOUSING\nSUBSTATION", 0.02, 0.62, 0.30, 0.96, "housing")
	_hotspot(layer, "ENTERTAINMENT\nSUBSTATION", 0.70, 0.62, 0.98, 0.96, "entertainment")


func _hotspot(layer: Control, text: String, l: float, t: float, r: float, b: float, panel_id: String) -> void:
	var btn := UIKit.button(text, 64)
	btn.set_anchors_preset(Control.PRESET_TOP_LEFT)
	btn.anchor_left = l
	btn.anchor_top = t
	btn.anchor_right = r
	btn.anchor_bottom = b
	btn.offset_left = 0
	btn.offset_top = 0
	btn.offset_right = 0
	btn.offset_bottom = 0
	btn.modulate = Color(1, 1, 1, 0.92)
	btn.pressed.connect(open_panel.bind(panel_id))
	layer.add_child(btn)


func _build_bottom_bar() -> void:
	var bar := PanelContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -112
	bar.add_theme_stylebox_override("panel", UIKit.panel_box(Color(0.05, 0.08, 0.14, 0.94), UIKit.COBALT_DIM, 0, 0))
	add_child(bar)
	var v := UIKit.vbox(6)
	bar.add_child(v)
	status_label = UIKit.label("", 14, UIKit.AMBER)
	v.add_child(status_label)
	var row := UIKit.hbox(6)
	v.add_child(row)
	for pair in [
		["Center Plaza", "plaza"],
		["Trade", "trade"],
		["Hangar", "hangar"],
		["Housing", "housing"],
		["Entertainment", "entertainment"],
	]:
		var btn := UIKit.button(str(pair[0]), 40)
		btn.pressed.connect(open_panel.bind(str(pair[1])))
		row.add_child(btn)


func _build_panel() -> void:
	panel_host = Control.new()
	UIKit.full_rect(panel_host)
	panel_host.visible = false
	panel_host.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel_host)
	var dim := ColorRect.new()
	UIKit.full_rect(dim)
	dim.color = Color(0, 0, 0, 0.5)
	panel_host.add_child(dim)
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	panel_host.add_child(center)
	var card := UIKit.panel()
	card.custom_minimum_size = Vector2(860, 540)
	center.add_child(card)
	var v := UIKit.vbox(8)
	card.add_child(v)
	panel_title = UIKit.label("Substation", 24, UIKit.AMBER)
	v.add_child(panel_title)
	panel_body = UIKit.vbox(8)
	panel_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(UIKit.scroll(panel_body))
	var close := UIKit.button("Return to Hub Map")
	close.pressed.connect(close_panel)
	v.add_child(close)


func open_panel(panel_id: String) -> void:
	current_panel = panel_id
	panel_host.visible = true
	_rebuild_panel()
	UIKit.focus_first(panel_host)


func close_panel() -> void:
	panel_host.visible = false
	current_panel = ""
	UIKit.focus_first(self)


func _clear_panel() -> void:
	for child in panel_body.get_children():
		child.queue_free()


func _rebuild_panel() -> void:
	_clear_panel()
	match current_panel:
		"plaza":
			_panel_plaza()
		"trade":
			_panel_trade()
		"hangar":
			_panel_hangar()
		"housing":
			_panel_housing()
		"entertainment":
			_panel_entertainment()
		"trainers":
			_panel_trainers()
		"bank":
			_panel_bank()
		"quests":
			_panel_quests()
		"vendor_weapons":
			_panel_vendor("weapons")
		"vendor_armor":
			_panel_vendor("armor")
		"vendor_electromancy":
			_panel_vendor("electromancy")
		"vendor_medtech":
			_panel_vendor("medtech")
		"ships":
			_panel_ships()
		"personal_hangar":
			_panel_personal_hangar()
		"apartment":
			_panel_apartment()
		"arena":
			_panel_arena()
		"lounge":
			_panel_lounge()
		_:
			panel_title.text = "Substation"


func _nav_button(text: String, panel_id: String) -> void:
	var btn := UIKit.button(text)
	btn.pressed.connect(open_panel.bind(panel_id))
	panel_body.add_child(btn)


func _panel_plaza() -> void:
	panel_title.text = "Center Plaza — Imperium Substation"
	panel_body.add_child(UIKit.label("Skill trainers, the Imperium Bank, and Command's Rise of Grelok board.", 15, UIKit.MUTED))
	_nav_button("Skill Trainers  (train any skill from 0 to 30)", "trainers")
	_nav_button("Imperium Bank", "bank")
	_nav_button("Command Quest Board", "quests")


func _panel_trainers() -> void:
	panel_title.text = "Skill Trainers"
	panel_body.add_child(UIKit.label("Pay Imperial Credits to raise any skill up to 30.0. Credits: %d" % GameState.credits, 14, UIKit.MUTED))
	for skill in GameData.SKILLS:
		var value := GameState.skill_value(skill)
		var cost := 12 + int(value * 2.0)
		var row := UIKit.hbox(8)
		var info := UIKit.label("%s   %.1f" % [skill, value], 16)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var btn := UIKit.button("Train +1  (%d CR)" % cost, 36)
		btn.custom_minimum_size = Vector2(180, 36)
		btn.disabled = value >= GameData.TRAINER_CAP
		btn.pressed.connect(_train.bind(skill))
		row.add_child(btn)
		panel_body.add_child(row)
	_nav_button("Back to Center Plaza", "plaza")


func _panel_bank() -> void:
	panel_title.text = "Imperium Bank"
	panel_body.add_child(UIKit.label("Wallet %d CR   ·   Vault %d CR   ·   Capacity %d / %d stacks" % [GameState.credits, GameState.bank_credits, GameState.bag_slots(GameState.bank_items), GameState.bank_capacity], 14, UIKit.MUTED))
	var cred := UIKit.hbox(8)
	var dep := UIKit.button("Deposit All Credits")
	dep.pressed.connect(_deposit_all_credits)
	var wit := UIKit.button("Withdraw All Credits")
	wit.pressed.connect(_withdraw_all_credits)
	cred.add_child(dep)
	cred.add_child(wit)
	panel_body.add_child(cred)
	var up := UIKit.button("Purchase Capacity Upgrade")
	up.pressed.connect(_bank_upgrade)
	panel_body.add_child(up)
	panel_body.add_child(UIKit.label("Pack → Bank", 16, UIKit.COBALT))
	_item_action_list(GameState.inventory, "Store", _bank_store)
	panel_body.add_child(UIKit.label("Bank → Pack", 16, UIKit.COBALT))
	_item_action_list(GameState.bank_items, "Withdraw", _bank_withdraw)
	_nav_button("Back to Center Plaza", "plaza")


func _panel_quests() -> void:
	panel_title.text = "Command Quest Board"
	var step: Dictionary = GameData.QUEST_STEPS[clampi(GameState.quest_step, 0, GameData.QUEST_STEPS.size() - 1)]
	panel_body.add_child(UIKit.label("Rise of Grelok", 20, UIKit.AMBER))
	panel_body.add_child(UIKit.label(str(step.get("title", "")), 18, UIKit.COBALT))
	panel_body.add_child(UIKit.label(str(step.get("detail", "")), 15, UIKit.TEXT))
	panel_body.add_child(UIKit.label("Raider packs: %d/2   ·   Cores: %d/3   ·   Relay: %s   ·   Grelok: %s" % [
		GameState.raider_packs_cleared, GameState.cores_salvaged,
		"cleared" if GameState.sentinels_cleared else "held",
		"defeated" if GameState.grelok_defeated else "at large",
	], 14, UIKit.MUTED))
	if GameState.quest_step == 0:
		var accept := UIKit.button("Accept Rise of Grelok Bounty")
		accept.pressed.connect(_accept_quest)
		panel_body.add_child(accept)
	elif GameState.quest_step == 5:
		var turn := UIKit.button("Turn In Bounty")
		turn.pressed.connect(_turn_in)
		panel_body.add_child(turn)
	_nav_button("Back to Center Plaza", "plaza")


func _panel_trade() -> void:
	panel_title.text = "Trade Substation"
	panel_body.add_child(UIKit.label("Category vendors. High-tier sets display their approved concept art.", 15, UIKit.MUTED))
	_nav_button("Weapon Vendor", "vendor_weapons")
	_nav_button("Armor Vendor", "vendor_armor")
	_nav_button("Electromancy Vendor", "vendor_electromancy")
	_nav_button("Med-Tech & Supplies", "vendor_medtech")
	panel_body.add_child(UIKit.label("Sell from pack", 16, UIKit.COBALT))
	_item_action_list(GameState.inventory, "Sell", _sell)


func _panel_vendor(vendor_id: String) -> void:
	var vendor: Dictionary = GameData.VENDORS[vendor_id]
	panel_title.text = str(vendor.get("name", "Vendor"))
	panel_body.add_child(UIKit.label("Mercantile %.1f adjusts prices. Credits: %d" % [GameState.skill_value("Mercantile"), GameState.credits], 14, UIKit.MUTED))
	for item_id in vendor.get("stock", []):
		var data: Dictionary = GameData.item(str(item_id))
		var card := UIKit.panel()
		var row := UIKit.hbox(10)
		card.add_child(row)
		if str(data.get("art", "")) != "":
			var art := UIKit.art_rect(str(data.get("art")), Vector2(160, 100))
			art.custom_minimum_size = Vector2(160, 100)
			row.add_child(art)
		var info := UIKit.vbox(4)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var set_name := str(data.get("set", ""))
		var title := GameData.item_name(str(item_id))
		if not set_name.is_empty():
			title += "  ·  %s" % set_name
		info.add_child(UIKit.label(title, 16, UIKit.AMBER if not set_name.is_empty() else UIKit.TEXT))
		info.add_child(UIKit.label(str(data.get("desc", "")), 13, UIKit.MUTED))
		var stats := "DMG %s   DEF %s   %s" % [str(data.get("damage", 0)), str(data.get("defense", 0)), str(data.get("weight", ""))]
		info.add_child(UIKit.label(stats, 13, UIKit.COBALT))
		row.add_child(info)
		var price := GameData.vendor_price(str(item_id), GameState.skill_value("Mercantile"), true)
		var buy := UIKit.button("Buy %d CR" % price, 40)
		buy.custom_minimum_size = Vector2(130, 40)
		buy.pressed.connect(_buy.bind(str(item_id)))
		row.add_child(buy)
		panel_body.add_child(card)
	_nav_button("Back to Trade Substation", "trade")


func _panel_hangar() -> void:
	panel_title.text = "Hangar Substation"
	var fare := GameState.shuttle_fare()
	panel_body.add_child(UIKit.label("Main Imperial Shuttle to the Arid Frontier. Fare: %s" % ("WAIVED — personal ship on file" if fare == 0 else "%d CR" % fare), 15, UIKit.TEXT))
	var shuttle := UIKit.button("Board Shuttle to Arid Frontier")
	shuttle.pressed.connect(_board_shuttle)
	panel_body.add_child(shuttle)
	_nav_button("Shipwright Vendor", "ships")
	_nav_button("Personal Hangar", "personal_hangar")


func _panel_ships() -> void:
	panel_title.text = "Shipwright Vendor"
	panel_body.add_child(UIKit.art_rect("night_spaceport", Vector2(0, 140)))
	for ship_id in GameData.SHIPS.keys():
		var data: Dictionary = GameData.SHIPS[ship_id]
		var owned := GameState.owned_ships.has(ship_id)
		var row := UIKit.hbox(8)
		var info := UIKit.label("%s\n%s" % [data.get("name", ship_id), data.get("desc", "")], 14)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var btn := UIKit.button("Owned — Set Active" if owned else "Buy %d CR" % int(data.get("price", 0)), 40)
		btn.custom_minimum_size = Vector2(180, 40)
		btn.pressed.connect(_buy_ship.bind(str(ship_id)))
		row.add_child(btn)
		panel_body.add_child(row)
	_nav_button("Back to Hangar", "hangar")


func _panel_personal_hangar() -> void:
	panel_title.text = "Personal Hangar"
	if GameState.owned_ships.is_empty():
		panel_body.add_child(UIKit.label("No personal ships. Visit the Shipwright.", 15, UIKit.MUTED))
	else:
		panel_body.add_child(UIKit.label("Active ship: %s" % str(GameState.ship_data().get("name", GameState.active_ship)), 16, UIKit.COBALT))
		for ship_id in GameState.owned_ships:
			var data: Dictionary = GameData.SHIPS.get(ship_id, {})
			panel_body.add_child(UIKit.label("%s — %s" % [data.get("name", ship_id), data.get("desc", "")], 14))
	_nav_button("Back to Hangar", "hangar")


func _panel_housing() -> void:
	panel_title.text = "Housing Substation"
	_nav_button("Housing Vendor — Personal Apartment (750 CR)", "apartment")
	if GameState.apartment_owned:
		var rest := UIKit.button("Rest in Personal Apartment")
		rest.pressed.connect(_rest_apartment)
		panel_body.add_child(rest)


func _panel_apartment() -> void:
	panel_title.text = "Housing Vendor"
	if not GameState.apartment_owned:
		panel_body.add_child(UIKit.label("A Personal Apartment grants a stronger rest / skill-gain buff and overflow storage.", 15, UIKit.TEXT))
		var buy := UIKit.button("Purchase Personal Apartment — 750 CR")
		buy.pressed.connect(_buy_apartment)
		panel_body.add_child(buy)
	else:
		panel_body.add_child(UIKit.label("Apartment owned. Overflow storage  %d / 20 stacks." % GameState.bag_slots(GameState.apartment_items), 15, UIKit.COBALT))
		var rest := UIKit.button("Rest — stronger skill-gain buff")
		rest.pressed.connect(_rest_apartment)
		panel_body.add_child(rest)
		panel_body.add_child(UIKit.label("Pack → Apartment", 16, UIKit.COBALT))
		_item_action_list(GameState.inventory, "Store", _apt_store)
		panel_body.add_child(UIKit.label("Apartment → Pack", 16, UIKit.COBALT))
		_item_action_list(GameState.apartment_items, "Take", _apt_take)
	_nav_button("Back to Housing", "housing")


func _panel_entertainment() -> void:
	panel_title.text = "Entertainment Substation"
	panel_body.add_child(UIKit.art_rect("sallet_skirmish", Vector2(0, 140)))
	_nav_button("1v1 Arena — winner-take-all wagers", "arena")
	_nav_button("Spaceport Lounge", "lounge")


func _panel_arena() -> void:
	panel_title.text = "1v1 Arena"
	panel_body.add_child(UIKit.label("Matched single-player challengers. Winner takes the combined Imperial Credit wager.", 15, UIKit.MUTED))
	for bout in GameData.ARENA_BOUTS:
		var btn := UIKit.button(str(bout.get("label", "Bout")))
		btn.pressed.connect(_start_arena.bind(str(bout.get("id")), int(bout.get("wager", 25))))
		panel_body.add_child(btn)
	_nav_button("Back to Entertainment", "entertainment")


func _panel_lounge() -> void:
	panel_title.text = "Spaceport Lounge"
	panel_body.add_child(UIKit.art_rect("night_spaceport", Vector2(0, 180)))
	panel_body.add_child(UIKit.label("A low-lit cantina of rain-dark transparisteel, quiet talk, and cooling engines. Rest here for a 1-hour slight skill-gain buff.", 15, UIKit.TEXT))
	var rest := UIKit.button("Relax in the Lounge")
	rest.pressed.connect(_rest_lounge)
	panel_body.add_child(rest)
	_nav_button("Back to Entertainment", "entertainment")


func _item_action_list(bag: Array, verb: String, callback: Callable) -> void:
	if bag.is_empty():
		panel_body.add_child(UIKit.label("None.", 13, UIKit.MUTED))
		return
	for entry in bag:
		var item_id := str(entry.get("id", ""))
		var qty := int(entry.get("qty", 1))
		var row := UIKit.hbox(8)
		var info := UIKit.label("%s  x%d" % [GameData.item_name(item_id), qty], 14)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var btn := UIKit.button(verb, 34)
		btn.custom_minimum_size = Vector2(110, 34)
		btn.pressed.connect(callback.bind(item_id))
		row.add_child(btn)
		panel_body.add_child(row)


func _set_status(text: String) -> void:
	if status_label:
		status_label.text = text
	if hud:
		hud.refresh()
	if panel_host.visible:
		_rebuild_panel()


func _train(skill: String) -> void:
	_set_status(GameState.train_skill(skill))
	SaveManager.autosave()


func _deposit_all_credits() -> void:
	_set_status(GameState.deposit_credits(GameState.credits))
	SaveManager.autosave()


func _withdraw_all_credits() -> void:
	_set_status(GameState.withdraw_credits(GameState.bank_credits))
	SaveManager.autosave()


func _bank_upgrade() -> void:
	_set_status(GameState.buy_bank_upgrade())
	SaveManager.autosave()


func _bank_store(item_id: String) -> void:
	_set_status(GameState.deposit_item(item_id))
	SaveManager.autosave()


func _bank_withdraw(item_id: String) -> void:
	_set_status(GameState.withdraw_item(item_id))
	SaveManager.autosave()


func _accept_quest() -> void:
	_set_status(GameState.accept_quest())
	SaveManager.autosave()


func _turn_in() -> void:
	_set_status(GameState.turn_in_quest())
	SaveManager.autosave()


func _buy(item_id: String) -> void:
	_set_status(GameState.buy_item(item_id))
	SaveManager.autosave()


func _sell(item_id: String) -> void:
	_set_status(GameState.sell_item(item_id))
	SaveManager.autosave()


func _board_shuttle() -> void:
	var result := GameState.travel_to_frontier()
	_set_status(result)
	if result.begins_with("Shuttle fare"):
		return
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_frontier()


func _buy_ship(ship_id: String) -> void:
	_set_status(GameState.buy_ship(ship_id))
	SaveManager.autosave()


func _buy_apartment() -> void:
	_set_status(GameState.buy_apartment())
	SaveManager.autosave()


func _rest_apartment() -> void:
	_set_status(GameState.rest_apartment())
	SaveManager.autosave()


func _apt_store(item_id: String) -> void:
	_set_status(GameState.apartment_store(item_id))
	SaveManager.autosave()


func _apt_take(item_id: String) -> void:
	_set_status(GameState.apartment_take(item_id))
	SaveManager.autosave()


func _start_arena(enemy_id: String, wager: int) -> void:
	if GameState.credits < wager:
		_set_status("You need %d CR to cover the wager." % wager)
		return
	GameState.credits -= wager
	GameState.start_encounter({
		"id": "arena_%s" % enemy_id,
		"title": "Arena — %s" % GameData.ENEMIES[enemy_id]["name"],
		"enemies": [enemy_id],
		"backdrop": str(GameData.ENEMIES[enemy_id].get("art", "sallet_skirmish")),
		"can_retreat": true,
		"arena": true,
		"wager": wager,
	}, "station")
	SaveManager.autosave()
	get_tree().get_first_node_in_group("main").show_combat()


func _rest_lounge() -> void:
	_set_status(GameState.rest_lounge())
	SaveManager.autosave()


func _to_title() -> void:
	get_tree().get_first_node_in_group("main").show_title()
