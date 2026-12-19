on run
	set folderPath to my resolveFolderPath()
	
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

on resolveFolderPath()
	set desktopPath to POSIX path of ((path to desktop folder) as alias)
	
	tell application "Finder"
		set selectedItems to selection as list
	end tell
	
	if (count of selectedItems) > 0 then
		set resolvedPaths to {}
		repeat with i from 1 to count of selectedItems
			set itemPath to my resolveSelectedItem(item i of selectedItems)
			if itemPath is missing value then
				return my fallbackFolderPath(desktopPath)
			end if
			set end of resolvedPaths to my stripTrailingSlash(itemPath)
		end repeat
		
		set firstPath to item 1 of resolvedPaths
		repeat with resolvedPath in resolvedPaths
			if (resolvedPath as text) is not firstPath then
				return my fallbackFolderPath(desktopPath)
			end if
		end repeat
		return firstPath
	end if
	
	return my fallbackFolderPath(desktopPath)
end resolveFolderPath

on fallbackFolderPath(desktopPath)
	tell application "Finder"
		if (count of Finder windows) is 0 then
			return desktopPath
		end if
		try
			set currentFolder to (target of front Finder window) as alias
			return POSIX path of currentFolder
		on error
			return desktopPath
		end try
	end tell
end fallbackFolderPath

on resolveSelectedItem(selectedItem)
	tell application "Finder"
		set currentItem to selectedItem
		repeat 20 times
			try
				if class of currentItem is alias file then
					set currentItem to original item of currentItem
				else
					exit repeat
				end if
			on error
				return missing value
			end try
		end repeat
		
		try
			if class of currentItem is alias file then
				return missing value
			end if
			set posixPath to POSIX path of (currentItem as alias)
		on error
			return missing value
		end try
	end tell
	
	try
		set resolvedPath to do shell script "/bin/realpath " & quoted form of posixPath
	on error
		return missing value
	end try
	
	try
		set pathKind to do shell script "[ -d " & quoted form of resolvedPath & " ] && echo dir || echo file"
	on error
		return missing value
	end try
	
	if pathKind is "dir" then
		return resolvedPath
	end if
	
	try
		return do shell script "/usr/bin/dirname " & quoted form of resolvedPath
	on error
		return missing value
	end try
end resolveSelectedItem

on stripTrailingSlash(posixPath)
	if posixPath is not "/" and posixPath ends with "/" then
		return text 1 thru -2 of posixPath
	end if
	return posixPath
end stripTrailingSlash
