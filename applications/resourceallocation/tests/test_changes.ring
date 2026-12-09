# Tests of the unsaved changes protection and of the LP solutions limit.
# Run from the program folder :  ring tests/test_changes.ring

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
cTemp = sysget("TEMP") + "\ra_changes_test"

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

see "--- unsaved changes ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
check("a freshly restored file is not modified", oCloudApp.lModified = false)
check("title has the file name, no star", left(oCloudApp.oWin.windowTitle(), 1) != "*" and substr(oCloudApp.oWin.windowTitle(), "demo_datacenter.dbf") > 0)

oCloudApp.addServer()
check("adding a server marks the data modified", oCloudApp.lModified)
check("title starts with a star", left(oCloudApp.oWin.windowTitle(), 1) = "*")

cRAAutoAnswer = "cancel"
nServers = oCloudApp.oGridServers.itemCount()
oCloudApp.restoreFromDatabase()
check("Cancel keeps the data (no file dialog opened)", oCloudApp.oGridServers.itemCount() = nServers and oCloudApp.lModified)

cRAAutoAnswer = "discard"
check("Discard lets the program continue", oCloudApp.confirmDiscard("testing"))

oCloudApp.saveToFile(cTemp)
check("saving clears the modified flag", oCloudApp.lModified = false)
check("title shows the saved file", substr(oCloudApp.oWin.windowTitle(), "ra_changes_test.dbf") > 0 and left(oCloudApp.oWin.windowTitle(), 1) != "*")

cRAAutoAnswer = "cancel"
check("nothing to save : no question asked", oCloudApp.confirmDiscard("testing"))

oCloudApp.deleteServer()
check("delete without selection does not modify", oCloudApp.lModified = false)
nBoxes = 0
oCloudApp.oGridServers.oTable.selectRow(0)
oCloudApp.deleteServer()
check("deleting a server marks modified", oCloudApp.lModified)

oCloudApp.restoreFromFile(cTemp + ".dbf")
check("restore clears the modified flag", oCloudApp.lModified = false)

see nl + "--- cell edits ---" + nl
oCloudApp.oGridServers.oTable.setCurrentCell(0, 1)
oCloudApp.oGridServers.oTable.item(0, 1).setText("abc")
check("an invalid edit is not a change", oCloudApp.lModified = false)
oCloudApp.oGridServers.oTable.item(0, 1).setText("12")
check("a valid edit is a change", oCloudApp.lModified)
oCloudApp.markModified()

see nl + "--- closing the window ---" + nl
cRAAutoAnswer = "cancel"
oCloudApp.oWin.close()
oApp.processEvents()
check("Cancel keeps the window open", oCloudApp.oWin.isVisible())
cRAAutoAnswer = "discard"
oCloudApp.oWin.close()
oApp.processEvents()
check("Discard closes the window", not oCloudApp.oWin.isVisible())
cRAAutoAnswer = ""
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")

see nl + "--- LP solutions limit ---" + nl
loadLP()
oLP.nMaxSolutions = 50
nStart = clock()
oLP.process()
oLP.determineRightSolution()
check("the algorithm stopped (too many)", oLP.lTooMany)
check("it reports no solutions", oLP.getSolutionsCount() = 0)
check("memory released", len(oLP.aSolutions) = 0)
check("it stopped quickly (< 3 s)", (clock() - nStart) / clockspersecond() < 3)
loadLP()
oLP.showWindow()
check("the window explains it", substr(oLP.oEdit.toPlainText(), "Too many solutions") > 0)
oLP.closeWindow()
oLP.nMaxSolutions = 100000
loadLP()
oLP.process()
check("with the normal limit LP finishes", oLP.lTooMany = false and oLP.getSolutionsCount() > 0)

oTimer.stop()
if fexists(cTemp + ".dbf")
	remove(cTemp + ".dbf")
ok
see nl + "FAILURES : " + nFailures + nl

# the program gives every run a fresh copy of the data
func loadLP
	oCloudApp.uI2Class()
	oLP.aServers = oCloudApp.aServers
	oLP.aSLA = oCloudApp.aSLA
	oLP.aVM = oCloudApp.aVM
	oLP.nConsolidation = 3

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
