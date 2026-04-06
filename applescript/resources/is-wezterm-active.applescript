#!/usr/bin/osascript -ss

on run ttyName
	try
		set ttyName to first item of ttyName
	on error
		set ttyName to ""
	end try

	if ttyName is equal to "" then error "Usage: is-wezterm-active.applescript TTY"

	tell application "System Events"
		tell item 1 of (application processes whose bundle identifier is "com.github.wez.wezterm")
			if frontmost is not true then error "WezTerm is not the frontmost application"
		end tell
	end tell

	-- Note: WezTerm does not expose TTY information via AppleScript
	-- We can only verify that WezTerm is frontmost

end run
