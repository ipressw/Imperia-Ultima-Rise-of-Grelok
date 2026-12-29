extends SceneTree

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await process_frame
	var map := GameMap.new()
	map.build("station")
	var fails: PackedStringArray = []
	if map.width < 90 or map.height < 68:
		fails.append("station map is not several times larger")
	if not map.is_walkable(map.spawn):
		fails.append("spawn blocked")
	var seen: Dictionary = {}
	var queue: Array[Vector2i] = [map.spawn]
	seen[map.spawn] = true
	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		for nxt in Grid.neighbors8(cur):
			if seen.has(nxt) or not map.is_walkable(nxt):
				continue
			if map.occupant_block_tiles().has(nxt):
				continue
			seen[nxt] = true
			queue.append(nxt)
	var required := ["commander", "trainer", "bank", "weapons", "armor", "electromancy", "supplies", "shuttle", "shipwright", "hangar_clerk", "housing", "apartment_door", "lounge"]
	var found: Dictionary = {}
	for npc in map.npcs:
		var id := str(npc.get("id", ""))
		found[id] = true
		var tile: Vector2i = npc["tile"]
		if not map.is_walkable(tile):
			fails.append("%s stands on a blocked tile %s" % [id, tile])
		elif not seen.has(tile) and id != "apartment_door":
			# NPCs occupy their tile, so reach a neighbor.
			var reached := false
			for n in Grid.neighbors8(tile):
				if seen.has(n):
					reached = true
			if not reached:
				fails.append("%s is unreachable" % id)
	for id in required:
		if not found.has(id):
			fails.append("missing npc %s" % id)
	if not map.portals.has(Vector2i(86, 42)):
		fails.append("apartment portal missing")
	if map.buildings.size() < 12:
		fails.append("too few buildings")
	print("reachable tiles ", seen.size(), " buildings ", map.buildings.size(), " npcs ", map.npcs.size())
	if fails.is_empty():
		print("STATION_OK")
		quit(0)
	else:
		for line in fails:
			printerr("STATION_FAIL: ", line)
		quit(1)
