extends AbilityBase
## A flash pulse burns the emulsion off nearby film creatures.

func use() -> void:
	if not ready_to_use():
		return
	start_cooldown()
	Sfx.play_at("noir/overexpose", player.global_position)
	Fx.ring(world(), player.global_position + Vector3.UP * 0.4, 12.0, Color("#89ffff"))
	for target in player.get_tree().get_nodes_in_group("enemy"):
		if target is Enemy and target.is_alive() and player.global_position.distance_to(target.global_position) <= 12.0:
			target.emp(2.6)
			Fx.sparks(world(), target.aim_point(), Vector3.UP)
