extends SceneTree

func _init():
	var args = _get_user_args()
	if args.size() < 2:
		push_error("Usage: -- <pack_path> <output_dir>")
		quit(1)
		return

	var pack_path = args[0]
	var out_dir = args[1]

	var err = _make_dir_recursive(out_dir)
	if err != OK and err != ERR_ALREADY_EXISTS:
		push_error("Failed to create output dir: %s" % out_dir)
		quit(1)
		return

	var ok = ProjectSettings.load_resource_pack(pack_path, false)
	if not ok:
		push_error("Failed to load resource pack: %s" % pack_path)
		quit(1)
		return

	var files = []
	if not _collect_files("res://", files):
		push_error("Failed to enumerate pack contents.")
		quit(1)
		return

	var extracted = 0
	for path in files:
		var rel = path.replace("res://", "")
		var dst = out_dir.plus_file(rel)
		var base_dir = dst.get_base_dir()
		var mk_err = _make_dir_recursive(base_dir)
		if mk_err != OK and mk_err != ERR_ALREADY_EXISTS:
			push_error("Failed to create dir: %s" % base_dir)
			continue

		var data = _read_all_bytes(path)
		if data == null:
			push_error("Failed to read: %s" % path)
			continue

		var out = File.new()
		if out.open(dst, File.WRITE) != OK:
			push_error("Failed to write: %s" % dst)
			continue
		out.store_buffer(data)
		out.close()
		extracted += 1

	print("Extracted %d files." % extracted)
	quit()


func _get_user_args():
	var args = OS.get_cmdline_args()
	var sep = args.find("--")
	if sep == -1:
		return args
	var out = []
	for i in range(sep + 1, args.size()):
		out.append(args[i])
	return out


func _make_dir_recursive(path):
	var dir = Directory.new()
	return dir.make_dir_recursive(path)


func _read_all_bytes(path):
	var file = File.new()
	if file.open(path, File.READ) != OK:
		return null
	var data = file.get_buffer(file.get_len())
	file.close()
	return data


func _collect_files(root, out):
	var dir = Directory.new()
	if dir.open(root) != OK:
		return false

	dir.list_dir_begin(true, false)
	var name = dir.get_next()
	while name != "":
		var path = root.plus_file(name)
		if dir.current_is_dir():
			if not _collect_files(path, out):
				dir.list_dir_end()
				return false
		else:
			out.append(path)
		name = dir.get_next()
	dir.list_dir_end()
	return true
