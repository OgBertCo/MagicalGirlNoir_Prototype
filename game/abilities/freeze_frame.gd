extends AbilityBase
## Each takedown feeds the next shot of slow motion.

func use() -> void:
	if ready_to_use() and player.reflex_enabled and player.gauge > 1:
		start_active()


func wants_reflex() -> bool:
	return active_left > 0.0


func on_kill(_enemy: Node) -> void:
	player.gauge = minf(player.gauge_max, player.gauge + 14.0)
	player.heal(5.0)
