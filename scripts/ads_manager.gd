extends Node

signal banner_geometry_changed
signal reward_earned(request_id: int)
signal request_finished(request_id: int, earned: bool)
signal presentation_changed(showing: bool)
signal privacy_options_changed

const Settings = preload("res://scripts/admob_settings.gd")
enum Result { COMPLETED, CANCELLED, UNAVAILABLE }

var banner_height_pixels := 0
var banner_hidden := false
var pending_id := -1
var sequence := 0
var provider: Node
var configuration: Dictionary = {}
var last_result: int = Result.CANCELLED
var waiting_age := 0.0
var presentation_active := false
var session_age := 0.0
var last_full_screen_at := 0.0
var eligible_wins := 0
var counted_levels: Dictionary = {}
var interstitial_continuation: Callable

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(Settings.CONFIG_PATH))
	if parsed is Dictionary:
		configuration = parsed
	if Settings.app_id(configuration, uses_test_ads()).is_empty():
		push_error("Set a valid android.app_id in assets/admob_config.json.")
		return
	if is_enabled() and OS.has_feature("android"):
		provider = preload("res://scripts/admob_provider.gd").new()
		provider.manager = self
		add_child(provider)

func is_enabled() -> bool:
	return bool(configuration.get("enabled", true))

func uses_test_ads() -> bool:
	return OS.is_debug_build()

func get_ad_unit(format_name: String) -> String:
	return Settings.ad_unit(configuration, format_name, uses_test_ads())

func set_banner_hidden(value: bool) -> void:
	banner_hidden = value
	if is_instance_valid(provider):
		provider.update_banner_visibility()

func _process(delta: float) -> void:
	session_age += delta
	if pending_id < 0 or presentation_active:
		return
	waiting_age += delta
	if waiting_age >= 15:
		var id := pending_id
		if is_instance_valid(provider) and provider.active_id == id:
			provider.finish_video(id, Result.UNAVAILABLE)
		else:
			finish_reward(id, Result.UNAVAILABLE)

func mark_presented(id: int) -> void:
	if id == pending_id:
		presentation_active = true

func begin_reward() -> int:
	if not is_enabled() or pending_id >= 0 or presentation_active:
		return -1
	sequence += 1
	pending_id = sequence
	waiting_age = 0
	return pending_id

func finish_reward(id: int, result: Result) -> void:
	if id < 0 or id != pending_id:
		return
	pending_id = -1
	last_result = result
	var earned := result == Result.COMPLETED
	if earned:
		reward_earned.emit(id)
	request_finished.emit(id, earned)

func request_provider(id: int) -> void:
	if is_instance_valid(provider):
		provider.show_rewarded(id)
	else:
		finish_reward(id, Result.UNAVAILABLE)

func set_full_screen_active(value: bool) -> void:
	presentation_active = value
	last_full_screen_at = session_age
	if is_instance_valid(provider):
		provider.update_banner_visibility()
	presentation_changed.emit(value)

func record_level_win(level: int) -> void:
	if counted_levels.has(level):
		return
	counted_levels[level] = true
	var rules: Dictionary = configuration.get("interstitial", {})
	if level >= int(rules.get("skip_first_levels", 3)):
		eligible_wins += 1

func interstitial_due() -> bool:
	var rules: Dictionary = configuration.get("interstitial", {})
	return (
		is_enabled()
		and pending_id < 0
		and not presentation_active
		and eligible_wins >= maxi(1, int(rules.get("wins_between_ads", 3)))
		and session_age - last_full_screen_at >= maxf(120.0, float(rules.get("minimum_interval_seconds", 120)))
	)

func continue_after_interstitial(completed_level: int, continuation: Callable) -> void:
	if interstitial_continuation.is_valid():
		return
	var rules: Dictionary = configuration.get("interstitial", {})
	if completed_level >= int(rules.get("skip_first_levels", 3)) and interstitial_due() and is_instance_valid(provider):
		interstitial_continuation = continuation
		if provider.show_interstitial():
			return
		interstitial_continuation = Callable()
	continuation.call()

func interstitial_presented() -> void:
	eligible_wins = 0

func finish_interstitial() -> void:
	var continuation := interstitial_continuation
	interstitial_continuation = Callable()
	set_full_screen_active(false)
	if continuation.is_valid():
		continuation.call_deferred()

func privacy_options_required() -> bool:
	return is_instance_valid(provider) and provider.privacy_options_required()

func show_privacy_options() -> void:
	if is_instance_valid(provider):
		provider.show_privacy_options()
