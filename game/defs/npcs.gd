extends RefCounted
## Non-player characters. "social" ones show on the relationships page.
## Models come from game/tools/noir_cast.gd and game/tools/gen_assets.gd.

const NPCS := {
	"lark": {"name": "Mr. Lark", "model": "lark", "rig": "chibi.rig.json"},
	"pipette": {"name": "Pia", "model": "pipette", "rig": "chibi.rig.json"},
	"velvet": {"name": "Velvet", "model": "velvet", "rig": "chibi.rig.json"},
	"rina_day": {"name": "Rina", "model": "rina_day", "rig": "chibi.rig.json"},
	"sumi_day": {"name": "Sumi", "model": "sumi_day", "rig": "chibi.rig.json"},
	"momo_day": {"name": "Momo", "model": "momo_day", "rig": "chibi.rig.json"},
	"director": {"name": "Director Hale", "model": "director", "rig": "realistic.rig.json", "color": "#ffc94a",
		"dialogue": "director", "social": true},
	"bram": {"name": "Bram", "model": "bram", "rig": "chibi.rig.json", "color": "#ff9a3d",
		"dialogue": "bram", "social": true, "shop": "commissary"},
	"osei": {"name": "Dr. Osei", "model": "osei", "rig": "realistic.rig.json", "color": "#8cf0c8",
		"dialogue": "osei", "social": true},
	"tink": {"name": "Tink", "model": "tink", "rig": "chibi.rig.json", "color": "#b080ff",
		"dialogue": "tink", "social": true, "wander": true},
	"scientist": {"name": "Researcher", "model": "osei", "rig": "realistic.rig.json", "color": "#d0e0ff",
		"tint": "#c8d0e8", "hp": 70.0, "freed_line": "You came for us! Lead the way, I'll keep my head down."},
	"control": {"name": "Control", "color": "#3de0ff"},
}
