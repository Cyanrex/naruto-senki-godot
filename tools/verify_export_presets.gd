extends SceneTree

func _init() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load("res://export_presets.cfg")
	if err != OK:
		push_error("verify_export_presets: parse failed (%d)" % err)
		quit(1)
		return

	var ok := true
	for section in cfg.get_sections():
		if not section.begins_with("preset.") or section.ends_with(".options"):
			continue
		var name: String = cfg.get_value(section, "name", "")
		var platform: String = cfg.get_value(section, "platform", "")
		var path: String = cfg.get_value(section, "export_path", "")
		print("preset: %s | platform=%s | out=%s" % [name, platform, path])
		var opts := section + ".options"
		for key in ["application/icon", "launcher_icons/main_192x192",
				"launcher_icons/adaptive_foreground_432x432",
				"launcher_icons/adaptive_background_432x432"]:
			var icon_path: String = cfg.get_value(opts, key, "")
			if icon_path.is_empty():
				continue
			if not FileAccess.file_exists(icon_path):
				push_error("missing icon asset for %s.%s: %s" % [name, key, icon_path])
				ok = false
			else:
				print("  icon %s -> %s (ok)" % [key, icon_path])

	quit(0 if ok else 1)
