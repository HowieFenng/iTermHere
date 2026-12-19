
on run
	tell application "Finder"
		if (count of Finder windows) is 0 then
			set currentFolder to (path to desktop folder) as alias
		else
			set currentFolder to (target of front Finder window) as alias
		end if
		
		set folderPath to POSIX path of currentFolder
	end tell
	
	tell application "iTerm"
		activate
		set newWindow to (create window with default profile)
		tell current session of newWindow
			write text "cd " & quoted form of folderPath
		end tell
	end tell
end run

