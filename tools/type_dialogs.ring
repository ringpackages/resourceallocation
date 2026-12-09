# External script : types into the Open / Save file dialogs of the program.
# Run it from the program folder, in its own console, then use the program (Restore / Save buttons) or
# run tools/test_dialogs.ring.
#
#   ring tools/type_dialogs.ring

load "tools/autotype.ring"

cProgramDir = currentdir() + "\"
cSource = cProgramDir + "Database\test9.dbf"
cTarget = sysget("TEMP") + "\ra_dialog_test.dbf"

oTyper = new AutoTyper()

see "1) Restore dialog : type the file name" + nl
if oTyper.waitWindow("Restore data from database file", 60000)
	oTyper.wait(600)
	oTyper.typeText(cSource)
	oTyper.pressEnter()
	if oTyper.waitWindow("Ok", 10000)
		oTyper.wait(600)
		oTyper.pressEnter()
	ok
ok

see "2) Save dialog : type the file name" + nl
if oTyper.waitWindow("Save data to database file", 60000)
	oTyper.wait(600)
	oTyper.typeText(cTarget)
	oTyper.pressEnter()
	if oTyper.waitWindow("Ok", 10000)
		oTyper.wait(600)
		oTyper.pressEnter()
	ok
ok

see "3) Restore dialog : Escape (cancel)" + nl
if oTyper.waitWindow("Restore data from database file", 60000)
	oTyper.wait(600)
	oTyper.pressEscape()
ok

see "4) Restore dialog : type the file saved in step 2" + nl
if oTyper.waitWindow("Restore data from database file", 60000)
	oTyper.wait(600)
	oTyper.typeText(cTarget)
	oTyper.pressEnter()
	if oTyper.waitWindow("Ok", 10000)
		oTyper.wait(600)
		oTyper.pressEnter()
	ok
ok
see "done" + nl
