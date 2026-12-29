class_name DialogueOverlay
extends Control

signal closed
signal request_arena(enemy_id: String, wager: int)
signal request_zone(zone: String)
signal status_text(text: String)

var npc_id: String = ""
var page: String = "root"
var title_label: Label
var body: VBoxContainer
var host: PanelContainer


func _ready() -> void:
	UIKit.full_rect(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var dim := ColorRect.new()
	UIKit.full_rect(dim)
	dim.color = Color(0, 0, 0, 0.42)
	dim.gui_input.connect(_on_dim)
	add_child(dim)
	var center := CenterContainer.new()
	UIKit.full_rect(center)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	host = UIKit.panel()
	host.custom_minimum_size = Vector2(460, 0)
	center.add_child(host)
	var col := UIKit.vbox(6)
	col.custom_minimum_size = Vector2(440, 0)
	host.add_child(col)
	title_label = UIKit.label("Dialogue", 16, UIKit.AMBER)
	col.add_child(title_label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(440, 520)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	body = UIKit.vbox(5)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	var close := UIKit.wide_button("Close", 32)
	close.pressed.connect(hide_dialogue)
	col.add_child(close)


func _on_dim(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		hide_dialogue()


func open_npc(id: String) -> void:
	npc_id = id
	page = "root"
	visible = true
	_rebuild()
	UIKit.focus_first(self)


func hide_dialogue() -> void:
	visible = false
	closed.emit()


func refresh() -> void:
	if visible:
		_rebuild()


func _clear() -> void:
	for child in body.get_children():
		child.queue_free()


func _line(text: String, color: Color = UIKit.TEXT) -> void:
	body.add_child(UIKit.label(text, 13, color))


func _btn(text: String, cb: Callable) -> void:
	var b := UIKit.wide_button(text, 32)
	b.pressed.connect(cb)
	body.add_child(b)


func _rebuild() -> void:
	_clear()
	var npc: Dictionary = GameData.NPCS.get(npc_id, {"name": npc_id})
	title_label.text = str(npc.get("name", npc_id))
	match npc_id:
		"trainer":
			_page_trainers()
		"bank":
			_page_bank()
		"commander":
			_page_quests()
		"weapons":
			_page_vendor("weapons")
		"armor":
			_page_vendor("armor")
		"electromancy":
			_page_vendor("electromancy")
		"supplies":
			_page_vendor("medtech")
		"shuttle":
			_page_shuttle()
		"shipwright":
			_page_ships()
		"hangar_clerk":
			_page_hangar()
		"housing":
			_page_housing()
		"apartment_door":
			_page_apartment_door()
		"arena":
			_page_arena()
		"lounge":
			_page_lounge()
		"buyer":
			_page_buyer()
		"settler":
			_page_settler()
		"zuno_scout":
			_page_scout()
		_:
			_line("The spacer nods and returns to their post.")


func _page_trainers() -> void:
	_line("Train any skill from 0.0 to 30.0. Field use carries you to Grandmaster 100.0.", UIKit.MUTED)
	_line("Credits: %d" % GameState.credits, UIKit.AMBER)
	for skill in GameData.SKILLS:
		var value := GameState.skill_value(skill)
		var cost := 12 + int(value * 2.0)
		var row := UIKit.hbox(6)
		var info := UIKit.label("%s  %.1f / 100.0" % [skill, value], 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var btn := UIKit.button("Train %d CR" % cost, 30)
		btn.disabled = value >= GameData.TRAINER_CAP
		btn.pressed.connect(_train.bind(skill))
		row.add_child(btn)
		body.add_child(row)


func _page_bank() -> void:
	_line("Wallet %d CR  ·  Vault %d CR  ·  %d / %d stacks" % [
		GameState.credits, GameState.bank_credits, GameState.bag_slots(GameState.bank_items), GameState.bank_capacity
	], UIKit.MUTED)
	var cred := UIKit.hbox(6)
	var dep := UIKit.button("Deposit All", 30)
	dep.pressed.connect(_deposit)
	var wit := UIKit.button("Withdraw All", 30)
	wit.pressed.connect(_withdraw)
	cred.add_child(dep)
	cred.add_child(wit)
	body.add_child(cred)
	_btn("Capacity Upgrade", _upgrade)
	_line("Pack → Bank", UIKit.COBALT)
	_item_list(GameState.inventory, "Store", _bank_store)
	_line("Bank → Pack", UIKit.COBALT)
	_item_list(GameState.bank_items, "Take", _bank_take)


func _page_quests() -> void:
	var step: Dictionary = GameData.QUEST_STEPS[clampi(GameState.quest_step, 0, GameData.QUEST_STEPS.size() - 1)]
	_line(GameData.CANON_INTRO, UIKit.MUTED)
	_line(str(step.get("title", "")), UIKit.COBALT)
	_line(str(step.get("detail", "")))
	_line("Raiders %d/2  ·  Cores %d/3  ·  Relay %s  ·  Grelok %s" % [
		GameState.raider_packs_cleared, GameState.cores_salvaged,
		"cleared" if GameState.sentinels_cleared else "held",
		"defeated" if GameState.grelok_defeated else "at large",
	], UIKit.MUTED)
	if GameState.quest_step == 0:
		_btn("Accept Rise of Grelok Bounty", _accept)
	elif GameState.quest_step == 5:
		_btn("Turn In Bounty", _turn_in)


func _page_vendor(vendor_id: String) -> void:
	var vendor: Dictionary = GameData.VENDORS[vendor_id]
	title_label.text = str(vendor.get("name", "Vendor"))
	_line("Mercantile %.1f  ·  %d CR" % [GameState.skill_value("Mercantile"), GameState.credits], UIKit.MUTED)
	for item_id in vendor.get("stock", []):
		var data: Dictionary = GameData.item(str(item_id))
		var row := UIKit.hbox(6)
		row.add_child(UIKit.icon_rect(GameData.item_icon_path(str(item_id)), Vector2(32, 32)))
		var info := UIKit.vbox(2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(UIKit.label(GameData.item_name(str(item_id)), 13, UIKit.AMBER if str(data.get("set", "")) != "" else UIKit.TEXT))
		info.add_child(UIKit.label("DMG %s  DEF %s  %s" % [str(data.get("damage", 0)), str(data.get("defense", 0)), str(data.get("weight", ""))], 12, UIKit.COBALT))
		row.add_child(info)
		var price := GameData.vendor_price(str(item_id), GameState.skill_value("Mercantile"), true)
		var buy := UIKit.button("%d CR" % price, 30)
		buy.pressed.connect(_buy.bind(str(item_id)))
		row.add_child(buy)
		body.add_child(row)
	_line("Sell from pack", UIKit.COBALT)
	_item_list(GameState.inventory, "Sell", _sell)


func _page_shuttle() -> void:
	_line("Imperial Shuttle ramps serve the outer-rim. Fare: %s" % ("waived" if GameState.shuttle_fare() == 0 else "%d CR" % GameState.shuttle_fare()), UIKit.MUTED)
	_btn("Shuttle to Arid Frontier", _go_frontier)
	var zuno := UIKit.wide_button("Shuttle to Zuno Approach", 32)
	zuno.disabled = not GameState.zuno_unlocked()
	zuno.pressed.connect(_go_zuno)
	body.add_child(zuno)
	if not GameState.zuno_unlocked():
		_line("Zuno unlocks after the relay falls, or once a personal ship is registered.", UIKit.MUTED)


func _page_ships() -> void:
	var ship_row := UIKit.hbox(6)
	ship_row.add_child(UIKit.sprite_rect("salvage_tug", Vector2(72, 48)))
	ship_row.add_child(UIKit.sprite_rect("frontier_gunship", Vector2(72, 48)))
	ship_row.add_child(UIKit.sprite_rect("starfighter_interceptor", Vector2(72, 48)))
	body.add_child(ship_row)
	for ship_id in GameData.SHIPS.keys():
		var data: Dictionary = GameData.SHIPS[ship_id]
		var owned := GameState.owned_ships.has(ship_id)
		var row := UIKit.hbox(6)
		var info := UIKit.label("%s\n%s" % [data.get("name", ship_id), data.get("desc", "")], 12)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var btn := UIKit.button("Active" if owned else "%d CR" % int(data.get("price", 0)), 30)
		btn.pressed.connect(_buy_ship.bind(str(ship_id)))
		row.add_child(btn)
		body.add_child(row)


func _page_hangar() -> void:
	if GameState.owned_ships.is_empty():
		_line("No personal ships on file. The Shipwright can register one.", UIKit.MUTED)
	else:
		_line("Active ship: %s" % str(GameState.ship_data().get("name", GameState.active_ship)), UIKit.COBALT)
		for ship_id in GameState.owned_ships:
			var data: Dictionary = GameData.SHIPS.get(ship_id, {})
			_line("%s — %s" % [data.get("name", ship_id), data.get("desc", "")])


func _page_housing() -> void:
	if GameState.world_zone == "apartment":
		_line("Your quarters. Rest for a stronger skill-gain buff, or manage overflow storage.", UIKit.MUTED)
		_btn("Rest — Rested Quarters", _rest_apt)
		_line("Pack → Apartment", UIKit.COBALT)
		_item_list(GameState.inventory, "Store", _apt_store)
		_line("Apartment → Pack", UIKit.COBALT)
		_item_list(GameState.apartment_items, "Take", _apt_take)
		return
	if not GameState.apartment_owned:
		_line("A Personal Apartment grants overflow storage and a stronger rest buff. 750 CR.", UIKit.TEXT)
		_btn("Purchase Apartment — 750 CR", _buy_apt)
	else:
		_line("Apartment owned. Walk the door beside this desk to enter.", UIKit.COBALT)
		_btn("Rest here", _rest_apt)


func _page_apartment_door() -> void:
	if not GameState.apartment_owned:
		_line("This hatch is sealed. The Housing Vendor sells Personal Apartments.", UIKit.MUTED)
		return
	_line("Your apartment hatch cycles open.", UIKit.COBALT)
	_btn("Enter Apartment", _enter_apt)


func _page_arena() -> void:
	_line("1v1 winner-take-all wagers. The bout happens on this same station deck.", UIKit.MUTED)
	for bout in GameData.ARENA_BOUTS:
		_btn(str(bout.get("label", "Bout")), _arena.bind(str(bout.get("id")), int(bout.get("wager", 25))))


func _page_lounge() -> void:
	body.add_child(UIKit.sprite_rect("tavern_keeper", Vector2(90, 120)))
	_line("Quiet talk, cooling engines, and a warm lantern. Rest for a 1-hour skill-gain buff.", UIKit.TEXT)
	_btn("Relax in the Lounge", _rest_lounge)


func _page_buyer() -> void:
	_line("I buy scrap and spare cores. Quest cores stay until Command's salvage step is done.", UIKit.MUTED)
	_btn("Sell Scrap & Spare Cores", _sell_scrap)


func _page_settler() -> void:
	_line("Grelok's brutes hit the bazaar at dusk. They only survive by stripping outer-rim worlds.", UIKit.TEXT)
	_line("Clear two raider packs, then work the canyon nodes.", UIKit.MUTED)


func _page_scout() -> void:
	_line("Zuno is Grelok's forward citadel. Lava vents, brute patrols, and dark-magic hexers.", UIKit.TEXT)
	_line("The warlord waits on the north rise.", UIKit.MUTED)


func _item_list(bag: Array, verb: String, cb: Callable) -> void:
	if bag.is_empty():
		_line("None.", UIKit.MUTED)
		return
	for entry in bag:
		var item_id := str(entry.get("id", ""))
		var qty := int(entry.get("qty", 1))
		var row := UIKit.hbox(6)
		var info := UIKit.label("%s  x%d" % [GameData.item_name(item_id), qty], 13)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var btn := UIKit.button(verb, 28)
		btn.pressed.connect(cb.bind(item_id))
		row.add_child(btn)
		body.add_child(row)


func _say(text: String) -> void:
	status_text.emit(text)
	SaveManager.autosave()
	_rebuild()


func _train(skill: String) -> void:
	_say(GameState.train_skill(skill))


func _deposit() -> void:
	_say(GameState.deposit_credits(GameState.credits))


func _withdraw() -> void:
	_say(GameState.withdraw_credits(GameState.bank_credits))


func _upgrade() -> void:
	_say(GameState.buy_bank_upgrade())


func _bank_store(item_id: String) -> void:
	_say(GameState.deposit_item(item_id))


func _bank_take(item_id: String) -> void:
	_say(GameState.withdraw_item(item_id))


func _accept() -> void:
	_say(GameState.accept_quest())


func _turn_in() -> void:
	_say(GameState.turn_in_quest())


func _buy(item_id: String) -> void:
	_say(GameState.buy_item(item_id))


func _sell(item_id: String) -> void:
	_say(GameState.sell_item(item_id))


func _go_frontier() -> void:
	var result := GameState.travel_to_zone("frontier")
	status_text.emit(result)
	if result.begins_with("Shuttle fare"):
		return
	SaveManager.autosave()
	request_zone.emit("frontier")


func _go_zuno() -> void:
	var result := GameState.travel_to_zone("zuno")
	status_text.emit(result)
	if result.begins_with("Shuttle fare") or result.begins_with("Zuno"):
		return
	SaveManager.autosave()
	request_zone.emit("zuno")


func _buy_ship(ship_id: String) -> void:
	_say(GameState.buy_ship(ship_id))


func _buy_apt() -> void:
	_say(GameState.buy_apartment())


func _rest_apt() -> void:
	_say(GameState.rest_apartment())


func _apt_store(item_id: String) -> void:
	_say(GameState.apartment_store(item_id))


func _apt_take(item_id: String) -> void:
	_say(GameState.apartment_take(item_id))


func _enter_apt() -> void:
	request_zone.emit("apartment")


func _arena(enemy_id: String, wager: int) -> void:
	if GameState.credits < wager:
		status_text.emit("You need %d CR to cover the wager." % wager)
		return
	GameState.credits -= wager
	hide_dialogue()
	request_arena.emit(enemy_id, wager)


func _rest_lounge() -> void:
	_say(GameState.rest_lounge())


func _sell_scrap() -> void:
	var sold := 0
	var gained := 0
	for item_id in ["scrap_metal", "energy_core"]:
		while GameState.count_item(item_id) > 0:
			if item_id == "energy_core" and GameState.quest_step == 2 and GameState.cores_salvaged < 3:
				break
			GameState.remove_item(item_id, 1)
			var price := GameData.vendor_price(item_id, GameState.skill_value("Mercantile"), false)
			GameState.credits += price
			gained += price
			sold += 1
	if sold == 0:
		status_text.emit("No spare scrap to sell.")
	else:
		GameState.try_gain_skill("Mercantile")
		_say("Bazaar buyer pays %d CR for %d lots." % [gained, sold])
