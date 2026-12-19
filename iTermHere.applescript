
on run
	tell application "Finder"
		if (count of Finder windows) is 0 then
			set currentFolder to (path to desktop folder) as alias
		else
			set currentFolder to (target of front Finder window) as alias
		end if
		
		set folderPath to POSIX path of currentFolder
	end tell
	
	set wasRunning to application "iTerm" is running
	
	tell application "iTerm"
		activate
		
		if wasRunning then
			set targetWindow to (create window with default profile)
		else
			set waited to 0
			repeat while (count of windows) is 0 and waited < 50
				delay 0.1
				set waited to waited + 1
			end repeat
			if (count of windows) is 0 then
				set targetWindow to (create window with default profile)
			else
				set targetWindow to current window
			end if
		end if
		
		set waited to 0
		repeat while waited < 50
			try
				set targetSession to current session of targetWindow
				exit repeat
			on error
				delay 0.1
				set waited to waited + 1
			end try
		end repeat
		
		tell current session of targetWindow
			write text "cd " & quoted form of folderPath
		end tell
		activate
	end tell
end run
