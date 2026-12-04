extends Node

const TRANSLATIONS := [
	"res://assets/data/strings.en.translation",
	"res://assets/data/strings.zh.translation",
]

const EN_LOCALE := "en"
const ZH_LOCALE := "zh"

var ascii_fallback := true

func _ready() -> void:
	reload()

func reload() -> void:
	for path in TRANSLATIONS:
		if not ResourceLoader.exists(path):
			continue
		var translation: Translation = load(path)
		if translation != null:
			TranslationServer.add_translation(translation)
	apply_locale()

func apply_locale() -> void:
	TranslationServer.set_locale(EN_LOCALE if ascii_fallback else ZH_LOCALE)

func set_ascii_fallback(enabled: bool) -> void:
	ascii_fallback = enabled
	apply_locale()

func has(key: String) -> bool:
	return TranslationServer.translate(key) != key

func text(key: String, fallback: String = "") -> String:
	var value := TranslationServer.translate(key)
	if value == "" or value == key:
		return fallback if fallback != "" else key
	return value
