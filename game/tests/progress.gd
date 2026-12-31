extends SceneTree
const Progress = preload("res://progress.gd")

func _initialize():
	var path := "user://progress-test-%d.json" % Time.get_ticks_usec()
	var p = Progress.new(path)
	assert(not p.has("03") and p.error_message.is_empty())
	var other = Progress.new(path)
	assert(p.mark("03") and p.mark("03"))
	assert(other.mark("npc_jesus"))
	assert(p.mark("04"))
	var saved = Progress.new(path)
	assert(saved.has("03") and saved.has("04") and saved.has("npc_jesus"))
	for invalid in ["", "{", '{"version":2,"done":{}}', '{"version":1,"done":{"03":4}}']:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(invalid)
		file.close()
		var failed = Progress.new(path)
		assert(not failed.error_message.is_empty())
		assert(not failed.mark("04") and failed.has("04"))
		assert(FileAccess.get_file_as_string(path)==invalid)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS progress")
	quit()
