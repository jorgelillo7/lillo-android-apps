## The `--name=value` options after `--` on a game's command line (`godot ... -- --lang=es`), the
## way screenshots and checks ask for a language, a palette or a screen. `args` defaults to the
## process's own.
class_name LilloArgs
extends RefCounted


## What follows the first `=` of the last `<name>=...` in `args`, or `fallback` without one.
static func value(name: String, fallback := "", args := OS.get_cmdline_user_args()) -> String:
	var found := fallback
	for arg in args:
		if arg.begins_with(name + "="):
			found = arg.trim_prefix(name + "=")
	return found


## True when `args` has a `<name>=...` option (a bare `<name>` flag is not one).
static func has(name: String, args := OS.get_cmdline_user_args()) -> bool:
	for arg in args:
		if arg.begins_with(name + "="):
			return true
	return false
