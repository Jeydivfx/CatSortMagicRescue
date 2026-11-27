extends SceneTree

const Settings = preload("res://scripts/admob_settings.gd")
const Manager = preload("res://scripts/ads_manager.gd")
const Provider = preload("res://scripts/admob_provider.gd")

class FakeProvider extends Node:
	var manager
	var ready_to_show := true
	var shown := 0
	func update_banner_visibility() -> void:
		pass
	func show_interstitial() -> bool:
		if not ready_to_show:
			return false
		shown += 1
		manager.set_full_screen_active(true)
		return true

class FakeInterstitial extends InterstitialAd:
	var destroyed := false
	func _init() -> void:
		super(3333)
	func show() -> void:
		full_screen_content_callback.on_ad_showed_full_screen_content.call()
	func destroy() -> void:
		destroyed = true

class FakeReward extends RewardedAd:
	var listener: OnUserEarnedRewardListener
	var destroyed := false
	func _init() -> void:
		super(4444)
	func show(value: OnUserEarnedRewardListener = OnUserEarnedRewardListener.new()) -> void:
		listener = value
		full_screen_content_callback.on_ad_showed_full_screen_content.call()
	func destroy() -> void:
		destroyed = true

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var manager = Manager.new()
	root.add_child(manager)
	manager.set_process(false)
	for format_name in Settings.DEMO_UNITS:
		assert(Settings.ad_unit(manager.configuration, format_name, true) == Settings.DEMO_UNITS[format_name])
	assert(Settings.app_id(manager.configuration, true) == Settings.DEMO_APP_ID)
	assert(Settings.ad_unit(manager.configuration, "banner", false).ends_with("/2182990299"))
	assert(Settings.ad_unit(manager.configuration, "rewarded", false).ends_with("/3227856538"))
	assert(Settings.ad_unit(manager.configuration, "interstitial", false).is_empty())
	var configuration = manager.configuration.duplicate(true)
	configuration.android.interstitial_unit_id = "ca-app-pub-8683775581688444/1234567890"
	assert(Settings.ad_unit(configuration, "interstitial", false).ends_with("/1234567890"))
	configuration.android.interstitial_unit_id = Settings.DEMO_UNITS.interstitial
	assert(Settings.ad_unit(configuration, "interstitial", false).is_empty())

	if Engine.is_editor_hint():
		var exporter = load("res://addons/admob/internal/exporters/android/export_plugin.gd").new()
		var debug_manifest: String = exporter._get_android_manifest_application_element_contents(null, true)
		var release_manifest: String = exporter._get_android_manifest_application_element_contents(null, false)
		assert(debug_manifest.contains(Settings.DEMO_APP_ID))
		assert(not debug_manifest.contains(configuration.android.app_id))
		assert(release_manifest.contains(configuration.android.app_id))
		assert(not release_manifest.contains(Settings.DEMO_APP_ID))
		assert(exporter._get_enabled_libs_list() == ["ads"])
		exporter = null

	var adapter = FakeProvider.new()
	adapter.manager = manager
	manager.provider = adapter
	for level in range(3):
		manager.record_level_win(level)
	manager.session_age = 180
	assert(not manager.interstitial_due())
	for level in [3, 4, 5, 5]:
		manager.record_level_win(level)
	assert(manager.eligible_wins == 3)
	var resumed = [0]
	manager.continue_after_interstitial(5, func(): resumed[0] += 1)
	assert(adapter.shown == 1 and manager.presentation_active and resumed[0] == 0)
	manager.continue_after_interstitial(5, func(): resumed[0] += 1)
	assert(adapter.shown == 1)
	manager.interstitial_presented()
	manager.finish_interstitial()
	await process_frame
	assert(resumed[0] == 1 and not manager.presentation_active)
	manager.finish_interstitial()
	await process_frame
	assert(resumed[0] == 1)
	for level in [6, 7, 8]:
		manager.record_level_win(level)
	manager.session_age = 299
	assert(not manager.interstitial_due())
	manager.session_age = 301
	assert(manager.interstitial_due())
	adapter.ready_to_show = false
	manager.continue_after_interstitial(8, func(): resumed[0] += 1)
	assert(resumed[0] == 2 and not manager.interstitial_continuation.is_valid())
	adapter.free()

	# Exercise the real provider callbacks without making network ad requests.
	var provider = Provider.new()
	provider.manager = manager
	manager.provider = provider
	var ad = FakeInterstitial.new()
	provider.interstitial = ad
	manager.interstitial_continuation = func(): resumed[0] += 1
	assert(provider.show_interstitial())
	assert(manager.presentation_active and manager.eligible_wins == 0)
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content.call()
	await process_frame
	assert(ad.destroyed and resumed[0] == 3 and not manager.presentation_active)
	var failed = FakeInterstitial.new()
	provider.interstitial = failed
	manager.interstitial_continuation = func(): resumed[0] += 1
	assert(provider.show_interstitial())
	failed.full_screen_content_callback.on_ad_failed_to_show_full_screen_content.call(null)
	await process_frame
	assert(failed.destroyed and resumed[0] == 4)

	var earned = [0]
	manager.reward_earned.connect(func(_id): earned[0] += 1)
	var reward = FakeReward.new()
	provider.rewarded = reward
	var id = manager.begin_reward()
	provider.show_rewarded(id)
	assert(manager.presentation_active and earned[0] == 0)
	reward.listener.on_user_earned_reward.call(null)
	reward.listener.on_user_earned_reward.call(null)
	assert(earned[0] == 1)
	provider.finish_video(id, manager.Result.CANCELLED)
	assert(reward.destroyed and not manager.presentation_active and earned[0] == 1)
	reward = FakeReward.new()
	provider.rewarded = reward
	id = manager.begin_reward()
	provider.show_rewarded(id)
	provider.finish_video(id, manager.Result.CANCELLED)
	assert(earned[0] == 1 and manager.pending_id == -1)
	manager.provider = null
	provider.free()
	manager.free()
	print("PASS debug/release ID isolation, absent release interstitial, natural-break cadence/cooldown, unloaded/failure/dismissal continuations, reward-only-on-earned and duplicate protection")
	quit()
