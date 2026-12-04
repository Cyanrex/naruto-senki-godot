extends SceneTree

const SRC := "res://icon.svg"

func _init() -> void:
	var svg := FileAccess.get_file_as_string(SRC)
	if svg.is_empty():
		push_error("make_icons: cannot read %s" % SRC)
		quit(1)
		return

	var sizes := {
		"res://assets/ui/icon_192.png": 192,
		"res://assets/ui/icon_432.png": 432,
		"res://assets/ui/icon_512.png": 512,
	}
	for path in sizes:
		var px: int = sizes[path]
		var img := Image.new()
		var err := img.load_svg_from_string(svg, float(px) / 128.0)
		if err != OK:
			push_error("make_icons: svg load failed (%d) for %s" % [err, path])
			quit(1)
			return
		if img.get_width() != px or img.get_height() != px:
			img.resize(px, px, Image.INTERPOLATE_LANCZOS)
		img.save_png(path)
		print("make_icons: wrote %s (%dx%d)" % [path, px, px])

	var bg := Image.create(432, 432, false, Image.FORMAT_RGBA8)
	bg.fill(Color("363d52"))
	bg.save_png("res://assets/ui/icon_bg_432.png")
	print("make_icons: wrote res://assets/ui/icon_bg_432.png")

	quit()
