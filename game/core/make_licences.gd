extends SceneTree
## Writes Godot's licence notice to a text file (DEC-079, REQ-PLAT-12).
## The text comes from the Godot engine itself, so it always matches the version
## that made the build. Run with:
##   godot --headless --path game -s core/make_licences.gd -- <output file>


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("make_licences: no output file given")
		quit(1)
		return
	var out := PackedStringArray()
	out.append("Karma Dungeon is made with Godot Engine.")
	out.append("")
	out.append(Engine.get_license_text())
	out.append("")
	out.append("---- Parts inside Godot Engine ----")
	for part: Dictionary in Engine.get_copyright_info():
		out.append("")
		out.append(str(part.get("name", "")))
		for piece: Dictionary in part.get("parts", []):
			for c: String in piece.get("copyright", []):
				out.append("  (c) " + c)
			out.append("  Licence: " + str(piece.get("license", "")))
	out.append("")
	out.append("---- Licence texts ----")
	var texts := Engine.get_license_info()
	for licence_name: String in texts:
		out.append("")
		out.append("== " + licence_name + " ==")
		out.append(str(texts[licence_name]))
	# The lettering, Selawik, is under the SIL Open Font License, whose text must go
	# with the game (core/fonts.gd; owner, 2026-12-06: "Yes, use Selawik").
	out.append("")
	out.append("---- The font: Selawik ----")
	out.append(FileAccess.get_file_as_string("res://assets/fonts/SELAWIK_LICENCE.txt"))
	var f := FileAccess.open(args[0], FileAccess.WRITE)
	if f == null:
		push_error("make_licences: cannot write " + args[0])
		quit(1)
		return
	f.store_string("\n".join(out) + "\n")
	f.close()
	quit(0)
