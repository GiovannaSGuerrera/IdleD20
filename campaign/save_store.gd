extends RefCounted

const VERSION := 1
const MAX_SIZE := 262144

static func write(path: String, state: Dictionary) -> Error:
	var payload := Marshalls.raw_to_base64(var_to_bytes(state))
	var content := JSON.stringify({"version": VERSION, "payload": payload, "sha256": payload.sha256_text()})
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(content)
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		return error
	if FileAccess.file_exists(path) and not read(path).is_empty():
		error = DirAccess.copy_absolute(path, path + ".bak")
		if error != OK:
			return error
	return DirAccess.rename_absolute(temporary, path)

static func read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_SIZE:
		return {}
	var outer: Variant = JSON.parse_string(file.get_as_text())
	if not outer is Dictionary or outer.get("version") != VERSION or not outer.get("payload") is String:
		return {}
	var payload: String = outer.payload
	if payload.sha256_text() != outer.get("sha256"):
		return {}
	var state: Variant = bytes_to_var(Marshalls.base64_to_raw(payload))
	return state if state is Dictionary else {}
