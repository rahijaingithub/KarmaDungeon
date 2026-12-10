class_name Names
extends RefCounted
## Player names (REQ-START-26, -09; DEC-064, DEC-101, DEC-106, DEC-110, DEC-114).

const MAX_LETTERS := 12


static func allowed_char(c: String) -> bool:
	var u := c.unicode_at(0)
	return (u >= 65 and u <= 90) or (u >= 97 and u <= 122) or (u >= 48 and u <= 57) or u == 32


## Whether the text holds a letter a name cannot use (not A to Z, 0 to 9 or space).
static func has_unusable(raw: String) -> bool:
	for i in range(raw.length()):
		if not allowed_char(raw.substr(i, 1)):
			return true
	return false


## Keeps only allowed letters and at most 12 of them (what the name box lets through).
static func filter(raw: String) -> String:
	var out := ""
	for i in range(raw.length()):
		var c := raw.substr(i, 1)
		if allowed_char(c) and out.length() < MAX_LETTERS:
			out += c
	return out


static func key(name: String) -> String:
	return name.strip_edges().to_lower()


static func same(a: String, b: String) -> bool:
	return key(a) == key(b)


## "" when the name may be used; otherwise the text key of the message to show.
## taken: every name still taken on this computer (players, and removed players
## who keep a Hall of Fame place).
static func check(name: String, taken: Array) -> String:
	var n := name.strip_edges()
	if n == "":
		return "name_empty"
	if n.length() > MAX_LETTERS or filter(n) != n:
		return "name_empty"
	for other in taken:
		if same(n, String(other)):
			return "name_taken"
	return ""


## Search: every name containing the typed letters, ignoring capitals.
static func search(names: Array, query: String) -> Array[String]:
	var q := query.strip_edges().to_lower()
	var out: Array[String] = []
	for n in names:
		if q == "" or String(n).to_lower().contains(q):
			out.append(String(n))
	return out
