# Witch dialogue and presentation polish

The lower speech bubble now always speaks in the witch's voice. Internal gameplay status strings remain stable for logic and debugging; WitchDialogue resolves them to short localized character lines.

- Routine move encouragement and drag counters are silent in the speech bubble.
- Normal lines last 2.8 seconds; essential or longer guidance lasts 3.8 seconds. Repeated lines are throttled and routine chatter has a five-second spacing.
- Hints retain their actual source/destination tube numbers. Costs, failed video notices and the two-move seal instruction remain informative in character.
- All lines, including reactions to tapping the witch, have translations for the nine interface locales. Text wraps within the existing bubble, with font fitting down to 14 when necessary.
- Combo presentation hides chatter, suppresses new cosmetic magic/taunts and defers gameplay spell starts. An eligible combo triggers a quiet 0.85-second glance rather than a staff strike.
- Normal surprise and mistake reactions use new 0.95/1.1-second poses; major spell, entry, loss and defeat sequences remain distinct. Final defeat is delayed until a current combo clears.
- Gameplay spell warnings pause their launch during combo presentation; existing seals still expire normally.

Checks: verify_witch_dialogue.gd, verify_witch_v2.gd, verify_combo_timeline.gd, verify_combo_gameplay.gd.
Three-star difficulty was audited separately in STAR_BALANCE_AUDIT.md; its rules were not made easier or harder here.

## Comic personality

Near victory, once per round, the witch wipes her brow and puts on a proud expression. After inactivity, waking makes her hat tilt and settle while her hand fixes it; the model root and scale stay fixed. Tapping just after the global wake-input event still delivers the sleeping excuse. The x10 comeback is held until the combo queue clears and is dropped on victory/loss. Seven new comic lines are translated into all nine locales. The existing staff/magic effects were not replaced with a misfire gag.
