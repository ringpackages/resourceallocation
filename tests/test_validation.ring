# Tests of the input validation. Run from the program folder :  ring tests/test_validation.ring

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

see "--- RA_CheckValue ---" + nl
aCPU = aRulesServers[2]
expect(aCPU, "2.4", "")
expect(aCPU, " 3 ", "")
expect(aCPU, "2,5", "")
expect(aCPU, "", "can't be empty")
expect(aCPU, "   ", "can't be empty")
expect(aCPU, "abc", "must be a number")
expect(aCPU, "1.2.3", "must be a number")
expect(aCPU, "12abc", "must be a number")
expect(aCPU, "-5", "can't be negative")
expect(aCPU, "0", "at least")
expect(aCPU, "1000", "at most")
expect(aRulesServers[1], "3.5", "whole number")
expect(aRulesServers[1], "0", "at least")
expect(aRulesServers[6], "0", "")
expect(aRulesSLA[2], "", "can't be empty")
expect(aRulesSLA[2], copy("x", 51), "too long")
expect(aRulesSLA[2], copy("x", 50), "")
expect(aRulesVM[2], "Not-Determined", "")
expect(aRulesVM[2], "4", "")
expect(aRulesVM[2], "xyz", "must be a number")
expect(aRulesVM[8], "Create Request", "")
expect(aRulesVM[8], "Time spent (5) Mins", "")
expect(aRulesVM[8], "Hello", "must be")
aR = RA_CheckValue(aCPU, "002.50")
check("clean number 002.50 -> 2.5", aR[2] = "2.5")

see nl + "--- grid edits ---" + nl
oCloudApp.restoreFromFile("B:/newpro/new_resourceallocation2/Database/test9.dbf")
nBoxes = 0
check("sample data passes validateAll", oCloudApp.validateAll())
check("no message box for valid data", nBoxes = 0)

oG = oCloudApp.oGridServers
edit(oG, 1, 2, "abc")
check("text refused, old value kept", oG.cell(1, 2) = "2.4" or oG.cell(1, 2) = "9")
check("a message box was shown", nBoxes = 1)
cOld = oG.cell(1, 3)
edit(oG, 1, 3, "")
check("empty refused", oG.cell(1, 3) = cOld)
edit(oG, 1, 3, "-4")
check("negative refused", oG.cell(1, 3) = cOld)
edit(oG, 1, 3, "16,50")
check("16,50 accepted as 16.5", oG.cell(1, 3) = "16.5")
nBoxes = 0
edit(oG, 2, 1, oG.cell(3, 1))
check("duplicate server ID refused", nBoxes = 1)
edit(oG, 2, 1, "77")
check("new unique ID accepted", oG.cell(2, 1) = "77")

oV = oCloudApp.oGridVM
edit(oV, 1, 8, "Hello")
check("bad description refused", oV.cell(1, 8) = "Create Request" or oV.cell(1, 8) = "Update Request")
edit(oV, 1, 8, "Time spent")
check("can't turn a normal row into a time spent row", left(oV.cell(1, 8), 10) != "Time spent")
oCloudApp.timeSpent()
nLast = oV.itemCount()
nBoxes = 0
edit(oV, nLast, 4, "5")
check("time spent row numbers locked", oV.cell(nLast, 4) = "---" and nBoxes = 1)
check("data still valid with a time spent row", oCloudApp.validateAll())

see nl + "--- validateAll on bad data ---" + nl
oCloudApp.oGridServers.addItem(["99", "abc", "4", "120", "100", "0"])
nBoxes = 0
check("bad restored data blocks the run", not oCloudApp.validateAll())
check("a box listed the problems", nBoxes = 1)
oCloudApp.oGridServers.deleteItem(oCloudApp.oGridServers.itemCount())
oCloudApp.oGridVM.deleteAllItems()
nBoxes = 0
check("no VM requests blocks the run", not oCloudApp.validateAll())

oTimer.stop()
see nl + "FAILURES : " + nFailures + nl

func expect aRule, cText, cPart
	aR = RA_CheckValue(aRule, cText)
	if cPart = ""
		check("'" + cText + "' accepted for " + aRule[1], aR[1] = "")
	else
		check("'" + cText + "' refused for " + aRule[1] + " (" + aR[1] + ")", aR[1] != "" and substr(aR[1], cPart) > 0)
	ok

# the user types a new value in a cell
func edit oGrid, nRow, nCol, cText
	oGrid.oTable.setCurrentCell(nRow-1, nCol-1)
	oGrid.oTable.item(nRow-1, nCol-1).setText(cText)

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
