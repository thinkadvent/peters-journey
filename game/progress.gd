extends RefCounted

var error_message: String = ""
var _path: String
var _done := {}
var _blocked := false

func _init(path: String = "user://story-v1.json"):
	_path = ProjectSettings.globalize_path(path)
	_reload()

func _reload():
	if not FileAccess.file_exists(_path):
		return
	var parser := JSON.new()
	var data = parser.data if parser.parse(FileAccess.get_file_as_string(_path)) == OK else null
	if data is Dictionary and data.get("version") == 1 and data.get("done") is Dictionary:
		if data.done.values().all(func(v): return v is bool and v):
			_done.merge(data.done)
			return
	_blocked = true
	error_message = "进度无法读取，已保留原档。本次仅临时记录。"

func has(id: String) -> bool:
	return _done.has(id)

func mark(id: String) -> bool:
	if id.is_empty():
		return false
	if not _blocked:
		_reload()
	_done[id] = true
	if _blocked:
		return false
	var tmp := _path + ".%d.tmp" % OS.get_process_id()
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	var text := JSON.stringify({"version":1, "done":_done})
	if f:
		f.store_string(text)
		f.close()
		if FileAccess.get_file_as_string(tmp) == text and DirAccess.rename_absolute(tmp, _path) == OK:
			error_message = ""
			return true
		DirAccess.remove_absolute(tmp)
	error_message = "进度暂时无法保存，下次互动时重试。"
	return false
