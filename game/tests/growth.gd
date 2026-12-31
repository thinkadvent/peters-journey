extends SceneTree

const Growth = preload("res://growth.gd")
const Progress = preload("res://progress.gd")
const Arcade = preload("res://arcade.gd")

func _initialize():
	var path := ProjectSettings.globalize_path("user://growth-test-%d-%d.json" % [OS.get_process_id(), Time.get_ticks_usec()])
	var passed = check_growth(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	if passed == true:
		print("PASS growth")
		quit()
	else:
		quit(1)

func check_growth(path: String):
	var unavailable=path+".missing"
	var retry=Progress.new(unavailable+"/save")
	assert(Growth.inspect_item(retry,0,1) and retry.error_message!="")
	assert(DirAccess.make_dir_absolute(unavailable)==OK)
	assert(not Growth.inspect_item(retry,0,1) and retry.error_message=="")
	assert(Growth.xp(Progress.new(unavailable+"/save"))==1)
	DirAccess.remove_absolute(unavailable+"/save")
	DirAccess.remove_absolute(unavailable)
	var p = Progress.new(path)
	assert(Growth.xp(p) == 0 and Growth.level(p) == 1)
	assert(not Growth.inspect_item(p, -1, 1) and not Growth.solve(p, 4))
	assert(not Growth.inspect_item(p, 0, 2) and not FileAccess.file_exists(path))
	var legacy := ["01", "note_10", "npc_andrew", "side_10", "trace_25_1", "shore_memory_2"]
	for key in legacy:
		assert(p.mark(key))
	p = Progress.new(path)
	assert(Growth.xp(p) == 0)
	for i in 4:
		assert(Growth.found(p, i) == 0 and not Growth.solve(p, i))
		assert(Growth.inspect_item(p, i, 1))
		p = Progress.new(path)
		assert(Growth.found(p, i) == 2 and not Growth.solve(p, i))
		assert(not Growth.inspect_item(p, i, 1) and Growth.xp(p) == i * 4 + 1)
		assert(Growth.level(p) == [1, 2, 3, 4][i])
		assert(Growth.inspect_item(p, i, 0) and Growth.found(p, i) == 3)
		assert(not Growth.solved(p, i) and Growth.level(p) == [2, 3, 3, 4][i])
		assert(Growth.solve(p, i))
		p = Progress.new(path)
		assert(Growth.solved(p, i) and not Growth.solve(p, i))
		assert(not Growth.inspect_item(p, i, 0) and Growth.xp(p) == (i + 1) * 4)
		assert(Growth.level(p) == [2, 3, 4, 5][i])
		assert(p.has("trail_%s_solved" % ["01", "10", "25", "39"][i]))
	for key in legacy:
		assert(p.has(key))
	assert(not p.has("10") and not p.has("25") and not p.has("39"))
	var arcade = Arcade.new()
	assert(arcade.NAMES.size() == Growth.BADGES.size())
	for i in arcade.NAMES.size():
		arcade.best[i] = 42
		arcade.badges[i] = true
		assert(Growth.award(p, arcade) and not Growth.award(p, arcade))
		assert(Growth.xp(p) == 17 + i)
	p = Progress.new(path)
	var fresh = Arcade.new()
	Growth.restore(p, fresh)
	assert(fresh.badges == arcade.badges and fresh.best.count(-1) == 7)
	assert(not Growth.award(p, fresh) and Growth.xp(p) == 23)
	assert(JSON.parse_string(FileAccess.get_file_as_string(path)).done.size() == legacy.size() + 19)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{broken")
	file.close()
	p = Progress.new(path)
	Growth.restore(p, fresh)
	assert(fresh.badges.is_empty() and not p.error_message.is_empty())
	assert(Growth.inspect_item(p, 0, 0) and Growth.found(p, 0) == 1)
	assert(FileAccess.get_file_as_string(path) == "{broken")
	assert(Growth.xp(Progress.new(path)) == 0)
	return true
