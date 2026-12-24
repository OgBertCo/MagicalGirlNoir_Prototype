extends RefCounted
## One local checkpoint. Replays and diagnostic launches never overwrite it.
const Book := preload("res://game/defs/casebook.gd")
const DAY := "res://game/scenes/investigation.tscn"
const NIGHT := "res://game/scenes/shootout.tscn"
const CARD := "res://game/scenes/case_card.tscn"

static var save_path := "user://missing_minutes.cfg"


static func checkpoint() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return -1
	return clampi(int(cfg.get_value("case", "next", -1)), -1, Book.STAGES.size())


static func save_progress(index: int) -> void:
	if not Game.params.get("campaign", false) or Game.flag("autoshot"):
		return
	var cfg := ConfigFile.new()
	cfg.set_value("case", "next", index)
	if cfg.save(save_path) != OK:
		push_warning("Could not write case checkpoint.")


static func path(index: int) -> String:
	return "res://game/levels/noir_%s.txt" % Book.STAGES[index].id


static func open(index: int, campaign: bool, play := false) -> void:
	var p := {"index": index, "campaign": campaign}
	if index < Book.STAGES.size():
		p.level = path(index)
		p.runner = Book.STAGES[index].lead
		if play:
			Game.goto(DAY if Book.STAGES[index].get("day", false) else NIGHT, p)
			return
	Game.goto(CARD, p)


static func advance(index: int) -> void:
	if Game.params.get("from_editor", false):
		leave()
		return
	save_progress(index + 1)
	open(index + 1, Game.params.get("campaign", false))


static func leave() -> void:
	if Game.params.get("from_editor", false):
		LevelEditor.back_from_playtest(Game.params)
	else:
		Game.goto_menu()


static func current(fallback: int) -> int:
	return Game.params.get("index", fallback)
