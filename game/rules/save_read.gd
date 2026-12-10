class_name SaveRead
extends RefCounted
## Reads one value out of a save file, checking its kind first. A value of the wrong
## kind (a list where a number belongs, a word where a yes/no belongs) gives the
## fallback instead of a script error, so one damaged field cannot stop a player, or
## every player, from loading (code read of 9 Dec 2026: "made_order": {} in one file
## left the list of players empty).


static func is_number(v: Variant) -> bool:
	return v is int or v is float


## A whole number, or the fallback. Text that is a plain number counts.
static func int_of(v: Variant, fallback: int = 0) -> int:
	if v is int:
		return v
	if v is float:
		var f: float = v
		if is_finite(f) and absf(f) < 1.0e15:
			return int(f)
		return fallback
	if v is String and (v as String).is_valid_int():
		return (v as String).to_int()
	return fallback


## A number, or the fallback.
static func num(v: Variant, fallback: float = 0.0) -> float:
	if is_number(v):
		var f := float(v)
		return f if is_finite(f) else fallback
	if v is String and (v as String).is_valid_float():
		return (v as String).to_float()
	return fallback


## Yes or no: only a real true counts as yes.
static func flag(v: Variant, fallback: bool = false) -> bool:
	if v is bool:
		return v
	return fallback


## Plain text; a list, a table or nothing gives the fallback.
static func text(v: Variant, fallback: String = "") -> String:
	if v is String:
		return v
	if v is int:
		return str(v)
	if v is float and is_finite(v) and float(v) == floorf(v) and absf(v) < 1.0e12:
		return str(int(v))        # JSON reads 5 as 5.0
	return fallback


static func list(v: Variant) -> Array:
	return v if v is Array else []


static func table(v: Variant) -> Dictionary:
	return v if v is Dictionary else {}
