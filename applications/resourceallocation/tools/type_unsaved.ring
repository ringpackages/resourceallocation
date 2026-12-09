# External script : answers the "Unsaved changes" question box of the program with real keys.
# Start it first (from the program folder), then run tools/test_unsaved.ring.
#
#   ring tools/type_unsaved.ring

load "tools/autotype.ring"

cTarget = sysget("TEMP") + "\ra_unsaved_test.dbf"
oTyper = new AutoTyper()

see "1) Escape = Cancel" + nl
if oTyper.waitWindow("Unsaved changes", 60000)
	oTyper.wait(600)
	oTyper.pressEscape()
ok

see "2) Enter = Save : type the file name in the save dialog" + nl
if oTyper.waitWindow("Unsaved changes", 60000)
	oTyper.wait(600)
	oTyper.pressEnter()
	if oTyper.waitWindow("Save data to database file", 10000)
		oTyper.wait(600)
		oTyper.typeText(cTarget)
		oTyper.pressEnter()
	ok
ok

see "3) Tab then Enter = Discard" + nl
if oTyper.waitWindow("Unsaved changes", 60000)
	oTyper.wait(600)
	oTyper.pressKey(VK_TAB)
	oTyper.wait(300)
	oTyper.pressEnter()
ok
see "done" + nl
