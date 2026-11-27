# Direct AdMob configuration

The project uses Poing AdMob 5.1.0 with Google's Mobile Ads SDK directly. No Appodeal integration or dependency was found in this checkout.

## Enter production IDs

Edit assets/admob_config.json under android.

- app_id is the AdMob App ID containing a tilde.
- banner_unit_id is the banner ad unit ID.
- interstitial_unit_id is the interstitial ad unit ID. It is currently empty.
- rewarded_unit_id is the rewarded ad unit ID used for extra tubes and extra Undo moves.

The existing owner-supplied App, banner and rewarded IDs are retained. An empty or malformed production unit ID disables that format. There is no production fallback to a demo ID.

## Debug and Release

Godot's Debug build automatically selects Google's fixed demo IDs for all three formats. The Android exporter also selects Google's demo App ID. There is no manual test_mode switch.

For a Release export, turn off Export With Debug. Ad units and the manifest App ID are read from android in assets/admob_config.json. Re-export after changing IDs.

Development on a physical phone should also use a Debug export. A Release build on a personal phone requests real ads.

The existing plugin Android exporter has a project-specific change to select the App ID from the JSON configuration for each build. Preserve this customization when updating the vendor plugin.

## Placement and rewards

The bottom banner uses the existing reserved space. Rewarded ads remain opt-in through Tube and Undo after three free undos. Rewards are issued only by the SDK's earned callback.

An interstitial is considered when the user presses Next Level on the results screen. The first three campaign levels are excluded. Three distinct eligible wins per session and at least 120 seconds since session start or the previous fullscreen ad/form are required. The first possible placement is after level 6. Duplicate wins in one session do not increase the counter. When an ad is unavailable, Next Level proceeds immediately. Ads are never shown later merely because an asynchronous load completes.

A shown interstitial resets the eligible-win counter. Closing or failing to show continues once. Banner visibility follows story/fullscreen visibility. Audio and gameplay pause during fullscreen ads/forms.

## Consent

The native provider updates UMP consent at startup before loading ads. Configure and publish the appropriate message for this app in AdMob Privacy & messaging. When UMP requires privacy options, Settings exposes Privacy choices. The consent status uses the API exposed by the installed plugin.

## Verification

scripts/verify_admob_flow.gd checks build ID routing, interstitial timing, unloaded ads, failure/dismissal continuation and duplicate reward protection using SDK test doubles. Running it with --editor also checks generated Debug and Release manifest snippets.

scripts/verify_paid_undo.gd checks the existing three free undos, rewards, cancellation and the temporary disabled-ad path.

These checks do not demonstrate live delivery on Android. A Debug export still needs an on-device check of the Google test banner, interstitial dismissal, and rewarded completion/cancellation.

Official references
- https://developers.google.com/admob/android/test-ads
- https://developers.google.com/admob/android/next-gen/interstitial
- https://developers.google.com/admob/android/next-gen/privacy
