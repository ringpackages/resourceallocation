# Tests of the folder used by the file dialogs.  Run from the program folder :  ring tests/test_folders.ring

load "guilib.ring"
load "validate.ring"
load "util.ring"

nFailures = 0

check("starts in the Database folder of the program", right(RA_StartFolder(), 8) = "Database")
RA_RememberFolder("C:\Windows\x.dbf")
check("remembers the folder of the chosen file (backslashes)", cRALastFolder = "C:\Windows")
check("an existing remembered folder is used", RA_StartFolder() = "C:\Windows")
RA_RememberFolder("C:/Temp/y.dbf")
check("remembers the folder of the chosen file (slashes)", cRALastFolder = "C:/Temp")
cRALastFolder = "Z:\does\not\exist"
check("a missing folder is ignored", right(RA_StartFolder(), 8) = "Database")
see "FAILURES : " + nFailures + nl

func check cName, lOk
	if lOk
		see "PASS " + cName + nl
	else
		see "FAIL " + cName + nl
		nFailures++
	ok
