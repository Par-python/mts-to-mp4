-- MTS to MP4: drop .mts files (or folders) on the app, or double-click it to pick files.

on run
	set picked to choose file with prompt "Pick .MTS files to convert to .MP4" with multiple selections allowed
	convertAll(picked)
end run

on open droppedItems
	convertAll(droppedItems)
end open

on convertAll(itemList)
	set mtsFiles to {}
	repeat with f in itemList
		set p to POSIX path of f
		if p ends with "/" then
			set found to paragraphs of (do shell script "find " & quoted form of p & " -type f \\( -iname '*.mts' -o -iname '*.m2ts' \\) | sort")
			repeat with x in found
				if x as text is not "" then set end of mtsFiles to x as text
			end repeat
		else
			set lp to do shell script "echo " & quoted form of p & " | tr '[:upper:]' '[:lower:]'"
			if lp ends with ".mts" or lp ends with ".m2ts" then set end of mtsFiles to p
		end if
	end repeat

	set total to count of mtsFiles
	if total is 0 then
		display dialog "No .MTS files found." buttons {"OK"} default button 1 with icon caution
		return
	end if

	set scriptPath to POSIX path of (path to resource "convert.sh")
	set progress total steps to total
	set progress completed steps to 0
	set progress description to "Converting to MP4…"

	set okCount to 0
	set failures to {}
	repeat with i from 1 to total
		set p to item i of mtsFiles
		set progress additional description to "(" & i & " of " & total & ") " & (do shell script "basename " & quoted form of p)
		try
			do shell script "/bin/bash " & quoted form of scriptPath & " " & quoted form of p
			set okCount to okCount + 1
		on error errMsg
			set end of failures to (do shell script "basename " & quoted form of p) & ": " & errMsg
		end try
		set progress completed steps to i
	end repeat

	if (count of failures) is 0 then
		display notification (okCount as text) & " file(s) converted — saved next to the originals." with title "MTS to MP4"
		display dialog "Done! Converted " & okCount & " file(s).
The .mp4 files are saved next to the originals." buttons {"OK"} default button 1 with title "MTS to MP4"
	else
		set AppleScript's text item delimiters to return
		display dialog "Converted " & okCount & " of " & total & ". These failed:
" & (failures as text) buttons {"OK"} default button 1 with icon caution with title "MTS to MP4"
	end if
end convertAll
