# Tests of the pre-run data checks and of infeasible data.  Run from the program folder :  ring tests/test_review.ring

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

see "--- every database file of the Database folder is accepted ---" + nl
for aFile in dir("Database")
	if lower(right(aFile[1], 4)) = ".dbf"
		oCloudApp.restoreFromFile("Database/" + aFile[1])
		check(aFile[1] + " passes validateAll", oCloudApp.validateAll())
	ok
next

see nl + "--- bad requests ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
oCloudApp.oGridVM.addItem(["99", "Not-Determined", "Alice", "2", "8", "100", "50", "Update Request"])
nBoxes = 0
check("update without a create is refused", not oCloudApp.validateAll() and nBoxes = 1)
oCloudApp.oGridVM.deleteItem(oCloudApp.oGridVM.itemCount())
oCloudApp.oGridVM.addItem(["98", "Not-Determined", "Alice", "99", "8", "100", "50", "Create Request"])
nBoxes = 0
check("request bigger than every server is refused", not oCloudApp.validateAll() and nBoxes = 1)
oCloudApp.oGridVM.deleteItem(oCloudApp.oGridVM.itemCount())
check("data is accepted again", oCloudApp.validateAll())

see nl + "--- Update VM copies the selected request ---" + nl
oCloudApp.oGridVM.oTable.selectRow(3)
n = oCloudApp.oGridVM.itemCount()
oCloudApp.updateVM()
check("one row added", oCloudApp.oGridVM.itemCount() = n + 1)
check("same resources as the selected row", oCloudApp.oGridVM.cell(n+1, 4) = oCloudApp.oGridVM.cell(4, 4) and oCloudApp.oGridVM.cell(n+1, 5) = oCloudApp.oGridVM.cell(4, 5) and oCloudApp.oGridVM.cell(n+1, 6) = oCloudApp.oGridVM.cell(4, 6))
check("same VM ID", oCloudApp.oGridVM.cell(n+1, 1) = oCloudApp.oGridVM.cell(4, 1))

see nl + "--- infeasible capacity gives no stale result ---" + nl
oFFD.aServers = [["1","4","16","500","250","0"]]
oFFD.aSLA = [["1","A","2","4","16","500","250","100"]]
oFFD.aVM = [["1","Not-Determined","A","2","8","100","50","Create Request"], ["2","Not-Determined","A","2","8","100","50","Create Request"]]
oFFD.nConsolidation = 1
oFFD.process()
oFFD.determineRightSolution()
check("2 VMs fit one server", oFFD.nRSPhysicalServers = 1)
oFFD.aVM = [["1","Not-Determined","A","3","8","100","50","Create Request"], ["2","Not-Determined","A","3","8","100","50","Create Request"]]
oFFD.process()
oFFD.determineRightSolution()
check("no solution found", oFFD.getSolutionsCount() = 0)
check("result reset (not the previous 1 server)", oFFD.nRSPhysicalServers = 0)

oTimer.stop()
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
