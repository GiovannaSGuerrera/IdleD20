extends RefCounted

const Expedition = preload("res://campaign/expedition.gd")
const MAX_SECONDS := 3600
const MAX_BATTLES := 100
const ROUND_MS := 650

static func simulate(run: Expedition, saved_at: int, now: int) -> Dictionary:
	var summary := {"wins": 0, "losses": 0, "items": 0}
	if saved_at <= 0 or now <= saved_at or run.active():
		return summary
	var cursor := maxi(saved_at, now - MAX_SECONDS) * 1000
	var end := now * 1000
	for index in MAX_BATTLES:
		cursor = maxi(cursor, run.recovery_until * 1000)
		if cursor + ROUND_MS > end:
			break
		var trial := Expedition.new()
		trial.restore(run.snapshot())
		trial.start(hash([saved_at, index, trial.stage]), cursor / 1000)
		while trial.active() and cursor + ROUND_MS <= end:
			cursor += ROUND_MS
			trial.tick(cursor / 1000)
		if trial.active():
			break
		run.restore(trial.snapshot())
		if trial.battle.result == Expedition.Battle.Result.VICTORY:
			summary.wins += 1
			summary.items += int(not trial.last_loot.is_empty())
		else:
			summary.losses += 1
	return summary
