# Tests of the SLA limits enforcement.  Run from the program folder :  ring tests/test_sla.ring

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

see "--- RA_SlaProblems ---" + nl
aU = [["1","Ann","2","4","16","100","50","10"], ["2","Bob","1","8","32","200","100","10"]]
aV = [["1","Not-Determined","Ann","4","16","100","50","Create Request"],
	  ["2","Not-Determined","Ann","2","8","50","20","Create Request"]]
check("a request inside the limits is fine", len(RA_SlaProblems(aU, aV)) = 0)
aV2 = [["1","Not-Determined","Ann","5","16","100","50","Create Request"]]
aP = RA_SlaProblems(aU, aV2)
check("CPU above the maximum is reported", len(aP) = 1 and substr(aP[1], "CPU") > 0 and substr(aP[1], "4 GHz") > 0)
aV3 = [["1","Not-Determined","Ann","1","17","101","51","Update Request"]]
check("memory, storage, bandwidth are checked too (updates included)", len(RA_SlaProblems(aU, aV3)) = 3)
aV4 = aV
aV4 + ["3","Not-Determined","Ann","1","1","1","1","Create Request"]
aP = RA_SlaProblems(aU, aV4)
check("more VMs than Max VMs is reported", len(aP) = 1 and substr(aP[1], "3 virtual machines") > 0)
aV5 = aV
aV5 + ["1","Not-Determined","Ann","3","8","50","20","Update Request"]
check("updates of the same VM are not new VMs", len(RA_SlaProblems(aU, aV5)) = 0)
aV6 = [["1","Not-Determined","Zed","1","1","1","1","Create Request"]]
aP = RA_SlaProblems(aU, aV6)
check("unknown user is reported", len(aP) = 1 and substr(aP[1], "not in the Users table") > 0)
aV7 = [["---","---","---","---","---","---","---","Time spent (1) Mins"]]
check("time spent rows are ignored", len(RA_SlaProblems(aU, aV7)) = 0)
check("time units : secs, mins, hours, days", RA_TimeHours("Time spent (90) Mins") = 1.5 and RA_TimeHours("Time spent (2) Hours") = 2 and RA_TimeHours("Time spent (1) Days") = 24 and RA_TimeHours("Time spent (36) Secs") = 0.01)
check("bad time texts give -1", RA_TimeHours("Time spent") = -1 and RA_TimeHours("Time spent (x) Mins") = -1 and RA_TimeHours("Time spent (5) Weeks") = -1)
aT1 = [["1","Not-Determined","Ann","1","1","1","1","Create Request"], ["---","---","---","---","---","---","---","Time spent (6) Hours"]]
check("time within Max Hours is fine", len(RA_SlaProblems(aU, aT1)) = 0)
aT2 = aT1
aT2 + ["---","---","---","---","---","---","---","Time spent (300) Mins"]
aP = RA_SlaProblems(aU, aT2)
check("11 hours above Max Hours 10 is reported", len(aP) = 1 and substr(aP[1], "11 hours") > 0 and substr(aP[1], "maximum is 10 hours") > 0)
aT3 = [["---","---","---","---","---","---","---","Time spent (50) Hours"], ["1","Not-Determined","Ann","1","1","1","1","Create Request"]]
check("time before the first request of the user does not count", len(RA_SlaProblems(aU, aT3)) = 0)
aT4 = [["1","Not-Determined","Ann","1","1","1","1","Create Request"], ["---","---","---","---","---","---","---","Time spent (5) Weeks"]]
aP = RA_SlaProblems(aU, aT4)
check("invalid time text is reported", len(aP) = 1 and substr(aP[1], "not valid") > 0)
aU2 = [["1","Ann","2","4","16","100","50","10"], ["2","Ann","1","8","32","200","100","10"]]
check("duplicate user names are reported", len(RA_SlaProblems(aU2, [])) = 1)

see nl + "--- in the program ---" + nl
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

oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
check("SLA enforcement is on by default", oCloudApp.lEnforceSLA)
check("the demo data respects the SLA", oCloudApp.validateAll())

# Farid (max CPU 4) asks for 6 GHz
nRow = findUserRow("Farid")
oCloudApp.oGridVM.addItem(["99", "Not-Determined", "Farid", "6", "12", "100", "80", "Update Request"])
nBoxes = 0
check("a request above the SLA blocks the run", not oCloudApp.validateAll() and nBoxes = 1)
oCloudApp.oActionSLA.setChecked(false)
oCloudApp.toggleSLA()
check("the option can be switched off", oCloudApp.lEnforceSLA = false)
oCloudApp.oGridVM.deleteItem(oCloudApp.oGridVM.itemCount())
oCloudApp.oGridVM.addItem(["6", "Not-Determined", "Farid", "6", "12", "100", "80", "Update Request"])
nBoxes = 0
check("with the option off the same data is accepted", oCloudApp.validateAll() and nBoxes = 0)
oCloudApp.oActionSLA.setChecked(true)
oCloudApp.toggleSLA()
check("switched on again", oCloudApp.lEnforceSLA)
nBoxes = 0
check("and refused again", not oCloudApp.validateAll())
oCloudApp.oGridVM.deleteItem(oCloudApp.oGridVM.itemCount())
check("valid after removing the request", oCloudApp.validateAll())

see nl + "--- defaults of a new VM follow the SLA ---" + nl
oCloudApp.oGridSLA.addItem(["9", "Tiny", "2", "1", "2", "10", "10", "10"])
oCloudApp.oGridSLA.oTable.selectRow(oCloudApp.oGridSLA.itemCount() - 1)
n = oCloudApp.oGridVM.itemCount()
oCloudApp.createVM()
check("a VM was created", oCloudApp.oGridVM.itemCount() = n + 1)
check("CPU 1, memory 2, storage 10, bandwidth 10", oCloudApp.oGridVM.cell(n + 1, 4) = "1" and
	oCloudApp.oGridVM.cell(n + 1, 5) = "2" and oCloudApp.oGridVM.cell(n + 1, 6) = "10" and oCloudApp.oGridVM.cell(n + 1, 7) = "10")
check("the new VM respects the SLA", oCloudApp.validateAll())

see nl + "--- edits are checked against the SLA ---" + nl
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
nF = findUserRow("Farid")
nVm = findVMRow("Farid")
check("start : not modified", oCloudApp.lModified = false)
nBoxes = 0
edit(oCloudApp.oGridVM, nVm, 4, "9")
check("CPU above the user's maximum is refused", oCloudApp.oGridVM.cell(nVm, 4) = "2" and nBoxes = 1)
check("... and it is not a change", oCloudApp.lModified = false)
edit(oCloudApp.oGridVM, nVm, 4, "3")
check("CPU inside the maximum is accepted", oCloudApp.oGridVM.cell(nVm, 4) = "3" and oCloudApp.lModified)
oCloudApp.lModified = false
nBoxes = 0
edit(oCloudApp.oGridVM, nVm, 3, "Nobody")
check("a VM can't move to an unknown user", oCloudApp.oGridVM.cell(nVm, 3) = "Farid" and nBoxes = 1)
nAlice = findUserRow("Alice")
edit(oCloudApp.oGridVM, nVm, 3, "Alice")
check("a VM can move to a user whose limits allow it", oCloudApp.oGridVM.cell(nVm, 3) = "Alice")
edit(oCloudApp.oGridVM, nVm, 3, "Farid")
nBoxes = 0
edit(oCloudApp.oGridSLA, nF, 4, "1")
check("a user maximum below an existing request is refused", oCloudApp.oGridSLA.cell(nF, 4) = "4" and nBoxes = 1)
edit(oCloudApp.oGridSLA, nF, 4, "8")
check("a higher maximum is accepted", oCloudApp.oGridSLA.cell(nF, 4) = "8")
nBoxes = 0
edit(oCloudApp.oGridSLA, nF, 2, "Renamed")
check("renaming a user that owns VMs is refused", oCloudApp.oGridSLA.cell(nF, 2) = "Farid" and nBoxes = 1)
edit(oCloudApp.oGridSLA, nF, 3, "1")
check("Max VMs equal to the VMs of the user is accepted", oCloudApp.oGridSLA.cell(nF, 3) = "1")
oCloudApp.oActionSLA.setChecked(false)
oCloudApp.toggleSLA()
nBoxes = 0
edit(oCloudApp.oGridVM, nVm, 4, "9")
check("with the option off the same edit is accepted", oCloudApp.oGridVM.cell(nVm, 4) = "9" and nBoxes = 0)

oTimer.stop()
see nl + "FAILURES : " + nFailures + nl

func findUserRow cName
	for x = 1 to oCloudApp.oGridSLA.itemCount()
		if oCloudApp.oGridSLA.cell(x, 2) = cName
			return x
		ok
	next
	return 0

func findVMRow cUser
	for x = 1 to oCloudApp.oGridVM.itemCount()
		if oCloudApp.oGridVM.cell(x, 3) = cUser
			return x
		ok
	next
	return 0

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
