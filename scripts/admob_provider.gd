extends Node

var manager: Node
var banner: AdView
var rewarded: RewardedAd
var interstitial: InterstitialAd
var loading := false
var interstitial_loading := false
var active_id := -1
var sdk_ready := false
var interstitial_active := false
var load_callback: RewardedAdLoadCallback
var interstitial_callback: InterstitialAdLoadCallback
var reward_listener: OnUserEarnedRewardListener
var init_listener: OnInitializationCompleteListener
var consent_form: ConsentForm
var status := "Starting ads"
var reward_load_serial := 0
var interstitial_load_serial := 0

func _ready() -> void:
	if not Engine.has_singleton("PoingGodotAdMob"):
		status = "AdMob native SDK missing: rebuild with Gradle"
		push_warning(status)
		return
	if not Engine.has_singleton("PoingGodotAdMobConsentInformation"):
		status = "AdMob consent SDK missing"
		push_warning(status)
		return
	UserMessagingPlatform.consent_information.update(
		ConsentRequestParameters.new(), consent_updated, consent_failed
	)

func consent_updated() -> void:
	manager.privacy_options_changed.emit()
	var information = UserMessagingPlatform.consent_information
	if information.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED:
		if information.get_is_consent_form_available():
			UserMessagingPlatform.load_consent_form(
				func(form: ConsentForm):
					consent_form = form
					manager.set_full_screen_active(true)
					consent_form.show(func(_error):
						consent_form = null
						manager.set_full_screen_active(false)
						start_ads_if_allowed()
						manager.privacy_options_changed.emit()),
				consent_failed
			)
		return
	start_ads_if_allowed()

func consent_failed(error: FormError) -> void:
	status = "Consent: " + error.message
	start_ads_if_allowed()

func consent_allows_ads() -> bool:
	return UserMessagingPlatform.consent_information.get_consent_status() in [
		ConsentInformation.ConsentStatus.NOT_REQUIRED,
		ConsentInformation.ConsentStatus.OBTAINED,
	]

func start_ads_if_allowed() -> void:
	if not manager.is_enabled() or not consent_allows_ads():
		return
	if sdk_ready:
		load_banner()
		load_rewarded()
		load_interstitial()
		return
	if init_listener != null:
		return
	init_listener = OnInitializationCompleteListener.new()
	init_listener.on_initialization_complete = func(_result):
		sdk_ready = true
		load_banner()
		load_rewarded()
		load_interstitial()
	MobileAds.initialize(init_listener)

func privacy_options_required() -> bool:
	return UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED

func show_privacy_options() -> void:
	if manager.presentation_active or not privacy_options_required():
		return
	clear_ads()
	manager.set_full_screen_active(true)
	UserMessagingPlatform.show_privacy_options_form(func(_error):
		manager.set_full_screen_active(false)
		start_ads_if_allowed()
		manager.privacy_options_changed.emit())

func update_banner_visibility() -> void:
	if banner == null:
		return
	if manager.banner_hidden or manager.presentation_active:
		banner.hide()
	else:
		banner.show()

func load_banner() -> void:
	var unit: String = manager.get_ad_unit("banner")
	if not sdk_ready or not consent_allows_ads() or unit.is_empty() or banner != null:
		return
	banner = AdView.new(unit, AdSize.BANNER, AdPosition.BOTTOM)
	var requested_banner := banner
	banner.ad_listener.on_ad_loaded = func():
		if banner != requested_banner:
			return
		update_banner_visibility()
		manager.banner_height_pixels = maxi(0, banner.get_height_in_pixels())
		manager.banner_geometry_changed.emit()
		status = "Test banner ready" if manager.uses_test_ads() else "Banner ready"
	banner.ad_listener.on_ad_failed_to_load = func(error):
		if banner != requested_banner:
			return
		status = "Banner: " + error.message
		banner.destroy()
		banner = null
		get_tree().create_timer(30).timeout.connect(load_banner, CONNECT_ONE_SHOT)
	banner.load_ad(AdRequest.new())
	update_banner_visibility()

func load_rewarded() -> void:
	var unit: String = manager.get_ad_unit("rewarded")
	if not sdk_ready or not consent_allows_ads() or unit.is_empty() or loading or rewarded != null:
		return
	loading = true
	reward_load_serial += 1
	var serial := reward_load_serial
	load_callback = RewardedAdLoadCallback.new()
	load_callback.on_ad_loaded = func(ad):
		if serial != reward_load_serial:
			ad.destroy()
			return
		loading = false
		rewarded = ad
	load_callback.on_ad_failed_to_load = func(error):
		if serial != reward_load_serial:
			return
		loading = false
		status = "Rewarded: " + error.message
		get_tree().create_timer(30).timeout.connect(load_rewarded, CONNECT_ONE_SHOT)
	RewardedAdLoader.new().load(unit, AdRequest.new(), load_callback)
	get_tree().create_timer(35).timeout.connect(func():
		if loading and serial == reward_load_serial:
			loading = false
			reward_load_serial += 1
			get_tree().create_timer(30).timeout.connect(load_rewarded, CONNECT_ONE_SHOT),
		CONNECT_ONE_SHOT)

func show_rewarded(id: int) -> void:
	if rewarded == null or active_id >= 0 or manager.presentation_active:
		manager.finish_reward(id, manager.Result.UNAVAILABLE)
		load_rewarded()
		return
	active_id = id
	manager.set_full_screen_active(true)
	reward_listener = OnUserEarnedRewardListener.new()
	reward_listener.on_user_earned_reward = func(_item):
		if active_id == id:
			manager.finish_reward(id, manager.Result.COMPLETED)
	rewarded.full_screen_content_callback.on_ad_showed_full_screen_content = func():
		if active_id == id:
			manager.mark_presented(id)
	rewarded.full_screen_content_callback.on_ad_dismissed_full_screen_content = func():
		finish_video.call_deferred(id, manager.Result.CANCELLED)
	rewarded.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_error):
		finish_video(id, manager.Result.UNAVAILABLE)
	rewarded.show(reward_listener)

func finish_video(id: int, result: int) -> void:
	if active_id != id:
		return
	active_id = -1
	manager.set_full_screen_active(false)
	manager.finish_reward(id, result)
	if rewarded != null:
		rewarded.destroy()
	rewarded = null
	load_rewarded()

func load_interstitial() -> void:
	var unit: String = manager.get_ad_unit("interstitial")
	if not sdk_ready or not consent_allows_ads() or unit.is_empty() or interstitial_loading or interstitial != null:
		return
	interstitial_loading = true
	interstitial_load_serial += 1
	var serial := interstitial_load_serial
	interstitial_callback = InterstitialAdLoadCallback.new()
	interstitial_callback.on_ad_loaded = func(ad):
		if serial != interstitial_load_serial:
			ad.destroy()
			return
		interstitial_loading = false
		interstitial = ad
	interstitial_callback.on_ad_failed_to_load = func(error):
		if serial != interstitial_load_serial:
			return
		interstitial_loading = false
		status = "Interstitial: " + error.message
		get_tree().create_timer(30).timeout.connect(load_interstitial, CONNECT_ONE_SHOT)
	InterstitialAdLoader.new().load(unit, AdRequest.new(), interstitial_callback)
	get_tree().create_timer(35).timeout.connect(func():
		if interstitial_loading and serial == interstitial_load_serial:
			interstitial_loading = false
			interstitial_load_serial += 1
			get_tree().create_timer(30).timeout.connect(load_interstitial, CONNECT_ONE_SHOT),
		CONNECT_ONE_SHOT)

func show_interstitial() -> bool:
	if interstitial == null or manager.presentation_active or manager.pending_id >= 0:
		load_interstitial()
		return false
	interstitial_active = true
	interstitial.full_screen_content_callback.on_ad_showed_full_screen_content = func():
		manager.interstitial_presented()
	interstitial.full_screen_content_callback.on_ad_dismissed_full_screen_content = finish_interstitial
	interstitial.full_screen_content_callback.on_ad_failed_to_show_full_screen_content = func(_error):
		finish_interstitial()
	manager.set_full_screen_active(true)
	interstitial.show()
	return true

func finish_interstitial() -> void:
	if not interstitial_active:
		return
	interstitial_active = false
	if interstitial != null:
		interstitial.destroy()
	interstitial = null
	manager.finish_interstitial()
	load_interstitial()

func clear_ads() -> void:
	reward_load_serial += 1
	interstitial_load_serial += 1
	loading = false
	interstitial_loading = false
	if banner != null:
		banner.destroy()
		banner = null
	if rewarded != null:
		rewarded.destroy()
		rewarded = null
	if interstitial != null:
		interstitial.destroy()
		interstitial = null

func _exit_tree() -> void:
	clear_ads()
