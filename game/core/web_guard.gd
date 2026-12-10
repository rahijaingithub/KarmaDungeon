class_name WebGuard
extends Node
## Keeps a child's saves safe in the web version (web test, 9 Dec 2026). Two things:
##
## 1. One tab saves. The browser keeps the game's files as one copy per tab; when two
##    tabs of the game were open, the last tab to save wiped the players the other tab
##    had made. The first tab to open owns the saves and says so every second in the
##    browser's local storage. A tab opened while another owns them saves nothing and
##    asks the child to close the other tab and try again. A tab that lost its place to
##    a newer tab (its heartbeat was held back while hidden) stops saving too.
## 2. A save the browser did not keep is not hidden. The browser's copy is written a
##    moment after each save; when that fails the engine writes "Failed to save IDB
##    file system" to the console and nothing else. The guard listens for that line,
##    tells the child once, and the Stop box no longer says the game is saved.
##
## Also: during a run the browser asks before leaving the page (Back button, closing
## the tab). The browser shows its own words; a page cannot choose them.
## The exe and the Mac version are not touched: every call is for the web only.

const POLL_SECONDS := 0.5

## Set by tests to act as a tab that may not save.
static var blocked_for_test := false

static var _started := false
static var _state := {"second": false, "lost": false, "failed": 0.0}

var _clock := 0.0
var _tab_box_shown := false
var _failed_seen := 0.0

const _INSTALL := """
(function () {
	if (window.kdGuard) { return 'again'; }
	var KEY = 'karma_dungeon_owner', FRESH = 5000;
	var g = {id: Date.now().toString(36) + Math.random().toString(36).slice(2),
		failed: 0, inRun: false, second: false, lost: false};
	window.kdGuard = g;
	function read() { try { return JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) { return null; } }
	function beat() { try { localStorage.setItem(KEY, JSON.stringify({id: g.id, t: Date.now()})); } catch (e) {} }
	var o = read();
	g.second = !!(o && o.id !== g.id && Date.now() - o.t < FRESH);
	if (!g.second) { beat(); }
	g.mine = function () {
		var o = read();
		if (!o) { if (!g.second && !g.lost) { beat(); return true; } return false; }
		return o.id === g.id;
	};
	g.check = function () {
		if (!g.second && !g.lost && !g.mine()) { g.lost = true; }
		return JSON.stringify({second: g.second, lost: g.lost, failed: g.failed});
	};
	setInterval(function () { if (!g.second && !g.lost && g.mine()) { beat(); } }, 1000);
	window.addEventListener('pagehide', function () {
		var o = read();
		if (o && o.id === g.id) { try { localStorage.removeItem(KEY); } catch (e) {} }
	});
	window.addEventListener('beforeunload', function (e) {
		if (g.inRun && !g.second && !g.lost) { e.preventDefault(); e.returnValue = ''; }
	});
	['error', 'warn', 'log'].forEach(function (k) {
		var f = console[k];
		console[k] = function () {
			try { if (String(arguments[0]).indexOf('Failed to save IDB') >= 0) { g.failed = Date.now(); } } catch (e) {}
			return f.apply(console, arguments);
		};
	});
	return 'ok';
})()
"""


static func on_web() -> bool:
	return OS.has_feature("web")


## Runs once, before anything is read or saved.
static func start() -> void:
	if _started or not on_web():
		return
	_started = true
	JavaScriptBridge.eval(_INSTALL, true)
	refresh()


## Reads the tab's state from the page.
static func refresh() -> void:
	if not _started:
		return
	_state = read_state(str(JavaScriptBridge.eval("window.kdGuard ? window.kdGuard.check() : ''", true)))


## The page's answer as a dictionary; anything unreadable counts as a tab that may save.
static func read_state(json: String) -> Dictionary:
	var out := {"second": false, "lost": false, "failed": 0.0}
	if json == "":
		return out
	var j := JSON.new()
	if j.parse(json) != OK:
		return out
	var d = j.data
	if d is Dictionary:
		out["second"] = bool(d.get("second", false))
		out["lost"] = bool(d.get("lost", false))
		out["failed"] = float(d.get("failed", 0.0))
	return out


## Whether this tab may write save files. Checked before every write.
static func may_save() -> bool:
	if blocked_for_test:
		return false
	if not on_web():
		return true
	refresh()
	return allowed(_state)


static func allowed(state: Dictionary) -> bool:
	return not bool(state.get("second", false)) and not bool(state.get("lost", false))


## Whether the browser has failed to keep a save in this visit.
static func save_failed() -> bool:
	return float(_state.get("failed", 0.0)) > 0.0


## The Stop box's words: it says the game is saved only when nothing says otherwise.
static func stop_words(t: Tables) -> String:
	if Session.pc_save_failed:
		return t.say("stop_text_unsaved_pc_claude")
	if save_failed() or (on_web() and not allowed(_state)):
		return t.say("stop_text_unsaved_claude")
	return t.say("stop_text")


func _process(delta: float) -> void:
	if not _started:
		return
	_clock += delta
	if _clock < POLL_SECONDS:
		return
	_clock = 0.0
	var main := Main.instance
	var in_run := main != null and main.world != null and is_instance_valid(main.world)
	JavaScriptBridge.eval("if (window.kdGuard) { window.kdGuard.inRun = %s; } 0" % ("true" if in_run else "false"), true)
	refresh()
	if not allowed(_state) and not _tab_box_shown:
		_tab_box_shown = true
		_show(Game.say("web_other_tab_claude"), Game.say("tie_again"), func() -> void:
			JavaScriptBridge.eval("location.reload()", true))
	elif save_failed() and _failed_seen == 0.0:
		_failed_seen = float(_state["failed"])
		_show(Game.say("web_save_failed_claude"), Game.say("card_go_claude"), func() -> void: pass)


func _show(text: String, button: String, on_ok: Callable) -> void:
	var parent: Node = get_tree().root
	if Main.instance != null and Main.instance.top != null:
		parent = Main.instance.top
	Dialogs.message(parent, [text], button, on_ok)
