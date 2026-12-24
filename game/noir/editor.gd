extends LevelEditor
## Playtest the edited copy, including unsaved changes, under the correct case rules.
const Flow := preload("res://game/noir/flow.gd")


func playtest(walk: bool) -> void:
	for i in Flow.Book.STAGES.size():
		var row: Dictionary = Flow.Book.STAGES[i]
		if data.meta.get("id", "") != "noir_" + row.id:
			continue
		var issues := LevelValidator.check(data)
		if issues.any(func(issue: Dictionary) -> bool: return issue.level == "error"):
			EditorDialogs.validation(self, issues)
			return
		var stage := Flow.DAY if row.get("day", false) else Flow.NIGHT
		Game.goto(stage, {"index": i, "from_editor": true, "level": data.path,
			"level_data": data.duplicate_data(), "freeze_enemies": walk})
		return
	super.playtest(walk)
