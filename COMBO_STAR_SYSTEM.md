# Combo and star progress

This system replaces the central star/coin popup. The player's clarification takes precedence over the pasted design's references to points: combo units fill the three-star meter only. They are not currency and do not directly add leaderboard points.

- New matching merges that establish a fresh high-water mark in matching adjacencies count as Good Moves.
- An empty-tube transfer preserves the chain unless it separates a matching group or repeats an earlier board.
- Undo and regressions reset the chain, without restoring claimed milestones. Invalid actions never reach the combo evaluator.
- The chain stops at 10. Tiers 3/5/10 grant 2/3/5 star-progress units once each per round.
- Main progress contributes up to 20 units. Combo contributes up to 10. Thresholds default to 10/20/30 and are configurable on ComboProgress.
- Main progress measures improvement in matching adjacencies relative to the opening board, retaining its high-water mark. Witch interventions and Undo cannot repeatedly manufacture the same progress.
- A completed board has 20 main units. Three stars require all 10 combo units. Old saved ratings remain intact.
- Currency remains 15 coins for a first clear plus 5 per newly earned star, with the existing persistent per-level star ledger; three stars total 30 coins. No coins are awarded for the combo text itself.
- The leaderboard formula and score-v2 protocol remain unchanged. Final earned stars are supplied to the existing award formula. No database migration is needed.

Presentation uses one nonblocking queue, 1.2/1.5/1.8-second tier animations, a fixed pool of 35 particle descriptors, and six original sound cues. The x10 meow uses the existing licensed recordings. Star fills wait until the reward number lands; interrupted presentation never rolls back the independent gameplay model. Pause, audio suspension, navigation and Reduced Motion are handled explicitly. The target frame cap is 60; performance on actual devices still depends on their hardware.

Checks: scripts/verify_combo_rewards.gd, scripts/verify_combo_gameplay.gd, scripts/verify_compact_scoring.gd and scripts/verify_score_v2_client.gd.
