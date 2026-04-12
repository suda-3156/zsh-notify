#!/usr/bin/osascript -ss

on run ttyName
	try
		set ttyName to first item of ttyName
	on error
		set ttyName to ""
	end try

	if ttyName is equal to "" then error "Usage: is-ghostty-active.applescript TTY"

	tell application id "com.mitchellh.ghostty"
		if frontmost is not true then error "Ghostty is not the frontmost application"

		-- Ghostty has AppleScript support as of v1.3.0, but TTY information
		-- is not directly exposed via the AppleScript dictionary.
		-- The 'name' property might contain TTY info, but we'll use working directory
		-- matching as a heuristic to identify the correct terminal.
		-- For now, we just verify that Ghostty is frontmost, similar to early Terminal.app

		-- Get the focused terminal of the selected tab in the front window
		try
			set currentTerm to focused terminal of selected tab of front window
			-- If we reach here, there is an active terminal
			-- Since we can't reliably match TTY, we accept if Ghostty is frontmost
		on error errMsg
			error "Cannot find active terminal: " & errMsg
		end try
	end tell

	return

end run
