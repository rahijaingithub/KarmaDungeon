class_name Fonts
extends RefCounted
## The game's lettering: Selawik, Microsoft's free look-alike of Segoe UI, the font
## of the samples behind the approved video (owner, 2026-12-06: "Yes, use
## Selawik"). Files in assets/fonts, with their licence (SIL Open Font License
## 1.1, SELAWIK_LICENCE.txt), which goes into the Licences file
## (core/make_licences.gd). Weights as in the samples: 300, 400, 600, 700, and 800
## and 900 made from the bold one. A letter Selawik lacks (only the minus sign "−"
## today) is taken from Godot's own font.

const FILES := {300: "selawkl", 400: "selawk", 600: "selawksb", 700: "selawkb"}
## Extra weight drawn onto the bold file for the samples' heaviest words.
const EXTRA := {800: 0.35, 900: 0.7}

static var _made: Dictionary = {}


static func weight(w: int = 600) -> Font:
	if _made.has(w):
		return _made[w]
	var key := 700
	if w <= 300:
		key = 300
	elif w < 600:
		key = 400
	elif w < 700:
		key = 600
	var f := FontVariation.new()
	var base: FontFile = load("res://assets/fonts/%s.ttf" % FILES[key])
	base.fallbacks = [ThemeDB.fallback_font]
	f.base_font = base
	f.variation_embolden = float(EXTRA.get(w, 0.0)) if w > 700 else 0.0
	_made[w] = f
	return f
