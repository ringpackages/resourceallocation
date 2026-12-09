# Tests of Undo / Redo.  Run from the program folder :  ring tests/test_undo.ring

load "guilib.ring"
load "validate.ring"
load "theme.ring"
load "util.ring"
load "dbflib.ring"
load "rabase.ring"
load "algwindow.ring"
load "lp.ring"
load "ffd.ring"
load "bfd.ring"
load "wfd.ring"
load "awfd.ring"
load "all.ring"
load "cloudapp.ring"

nFailures = 0
nBoxes = 0
cTemp = sysget("TEMP") + "\ra_undo_test"

see "--- RA_Split ---" + nl
aP = RA_Split("a|b||c", "|")
check("splits with empty parts", len(aP) = 4 and aP[1] = "a" and aP[3] = "" and aP[4] = "c")
aP = RA_Split("", "|")
check("an empty text gives one empty part", len(aP) = 1 and aP[1] = "")
aP = RA_Split("x", "|")
check("a text without separator", len(aP) = 1 and aP[1] = "x")
aP = RA_Split("a" + char(2) + "b", char(2))
check("control characters as separators", len(aP) = 2 and aP[2] = "b")

oApp = new qApp
RA_ApplyTheme(oApp)
oLP = new LPClass
oFFD = new FFDClass
oBFD = new BFDClass
oWFD = new WFDClass
oAWFD = new AWFDClass
oAll = new AllClass
oCloudApp = new CloudApp
oCloudApp.showWindow()
oApp.processEvents()
oTimer = new qTimer(oCloudApp.oWin)
oTimer.setInterval(50)
oTimer.setTimeoutEvent("closeBoxes()")
oTimer.start()

see nl + "--- one step ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
nServers = oCloudApp.oGridServers.itemCount()
check("nothing to undo after a restore", len(oCloudApp.aUndo) = 0)
oCloudApp.addServer()
check("a step is recorded", len(oCloudApp.aUndo) = 1 and oCloudApp.oGridServers.itemCount() = nServers + 1)
check("the menu shows what can be undone", oCloudApp.oActionUndo.text() = "Undo add server")
oCloudApp.undo()
check("undo removes the server", oCloudApp.oGridServers.itemCount() = nServers)
check("back to the saved state : not modified", oCloudApp.lModified = false)
check("redo is possible", len(oCloudApp.aRedo) = 1 and oCloudApp.oActionRedo.text() = "Redo add server")
oCloudApp.redo()
check("redo puts the server back", oCloudApp.oGridServers.itemCount() = nServers + 1 and oCloudApp.lModified)

see nl + "--- several steps ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
cStart = oCloudApp.takeSnapshot()
oCloudApp.addServer()
oCloudApp.addSLA()
oCloudApp.oGridSLA.oTable.selectRow(0)
oCloudApp.createVM()
cEnd = oCloudApp.takeSnapshot()
check("3 steps recorded", len(oCloudApp.aUndo) = 3)
oCloudApp.undo()
oCloudApp.undo()
oCloudApp.undo()
check("3 undos give the starting state exactly", oCloudApp.takeSnapshot() = cStart and oCloudApp.lModified = false)
oCloudApp.undo()
check("undo with nothing to undo does nothing", oCloudApp.takeSnapshot() = cStart)
oCloudApp.redo()
oCloudApp.redo()
oCloudApp.redo()
check("3 redos give the final state exactly", oCloudApp.takeSnapshot() = cEnd)

see nl + "--- a new change clears redo ---" + nl
oCloudApp.undo()
check("one step can be redone", len(oCloudApp.aRedo) = 1)
oCloudApp.addServer()
check("redo is cleared by a new change", len(oCloudApp.aRedo) = 0 and oCloudApp.oActionRedo.text() = "Redo")

see nl + "--- cell edits ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
cBefore = oCloudApp.oGridServers.cell(1, 2)
oCloudApp.oGridServers.oTable.setCurrentCell(0, 1)
oCloudApp.oGridServers.oTable.item(0, 1).setText("abc")
check("an invalid edit is not a step", len(oCloudApp.aUndo) = 0)
oCloudApp.oGridServers.oTable.item(0, 1).setText("12")
check("a valid edit is a step", len(oCloudApp.aUndo) = 1 and oCloudApp.oActionUndo.text() = "Undo edit")
oCloudApp.undo()
check("undo restores the old value", oCloudApp.oGridServers.cell(1, 2) = cBefore)
check("the restored table is still validated", oCloudApp.validateAll())

see nl + "--- delete user with its requests = one step ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
cStart = oCloudApp.takeSnapshot()
cRAAutoAnswer = "yes"
oCloudApp.oGridSLA.oTable.selectRow(1)
oCloudApp.deleteSLA()
check("one step", len(oCloudApp.aUndo) = 1)
oCloudApp.undo()
cRAAutoAnswer = ""
check("the user and its requests are back", oCloudApp.takeSnapshot() = cStart)

see nl + "--- saving ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
oCloudApp.addServer()
oCloudApp.saveToFile(cTemp)
check("saved : not modified", oCloudApp.lModified = false)
oCloudApp.undo()
check("undo after a save : modified again", oCloudApp.lModified)
oCloudApp.redo()
check("redo back to the saved state : not modified", oCloudApp.lModified = false)

see nl + "--- a restore clears the history ---" + nl
oCloudApp.addServer()
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
check("no undo, no redo", len(oCloudApp.aUndo) = 0 and len(oCloudApp.aRedo) = 0 and oCloudApp.oActionUndo.text() = "Undo")

see nl + "--- the history is limited to 100 steps ---" + nl
for x = 1 to 105
	oCloudApp.addServer()
next
check("100 steps kept", len(oCloudApp.aUndo) = 100)

oTimer.stop()
if fexists(cTemp + ".dbf")
	remove(cTemp + ".dbf")
ok
see nl + "FAILURES : " + nFailures + nl

func closeBoxes
	oW = oApp.activeModalWidget()
	if not isNull(oW)
		nBoxes++
		oW.close()
	ok

func check cName, lOk
	if lOk
		see "PASS " + cName + nl
	else
		see "FAIL " + cName + nl
		nFailures++
	ok
