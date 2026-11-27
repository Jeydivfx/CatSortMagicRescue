extends RefCounted

const CONFIG_PATH := "res://assets/admob_config.json"
const DEMO_APP_ID := "ca-app-pub-3940256099942544~3347511713"
const DEMO_UNITS := {
	"banner": "ca-app-pub-3940256099942544/6300978111",
	"interstitial": "ca-app-pub-3940256099942544/1033173712",
	"rewarded": "ca-app-pub-3940256099942544/5224354917",
}

static func app_id(configuration: Dictionary, debug_build: bool) -> String:
	if debug_build:
		return DEMO_APP_ID
	return validated_id(str(configuration.get("android", {}).get("app_id", "")), "~")

static func ad_unit(configuration: Dictionary, format_name: String, debug_build: bool) -> String:
	if not DEMO_UNITS.has(format_name):
		return ""
	if debug_build:
		return DEMO_UNITS[format_name]
	var value := str(configuration.get("android", {}).get(format_name + "_unit_id", ""))
	return validated_id(value, "/")

static func validated_id(value: String, separator: String) -> String:
	value = value.strip_edges()
	if value.begins_with("ca-app-pub-3940256099942544"):
		return ""
	var expression := RegEx.new()
	expression.compile("^ca-app-pub-[0-9]{16}" + separator + "[0-9]{10}$")
	return value if expression.search(value) else ""
