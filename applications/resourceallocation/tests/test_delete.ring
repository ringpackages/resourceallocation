# Tests of the deletion of users and servers.  Run from the program folder :  ring tests/test_delete.ring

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

oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
nUsers = oCloudApp.oGridSLA.itemCount()
nVMs = oCloudApp.oGridVM.itemCount()
nAliceRows = countRows("Alice")
check("Alice owns 2 request rows in the demo", nAliceRows = 2)

see "--- No keeps everything ---" + nl
cRAAutoAnswer = "no"
oCloudApp.oGridSLA.oTable.selectRow(findUser("Alice") - 1)
oCloudApp.deleteSLA()
check("the user is still there", oCloudApp.oGridSLA.itemCount() = nUsers)
check("the requests are still there", oCloudApp.oGridVM.itemCount() = nVMs)
check("nothing was modified", oCloudApp.lModified = false)

see nl + "--- Yes deletes the user and the requests ---" + nl
cRAAutoAnswer = "yes"
oCloudApp.oGridSLA.oTable.selectRow(findUser("Alice") - 1)
oCloudApp.deleteSLA()
check("the user is deleted", oCloudApp.oGridSLA.itemCount() = nUsers - 1 and findUser("Alice") = 0)
check("its requests are deleted", oCloudApp.oGridVM.itemCount() = nVMs - nAliceRows and countRows("Alice") = 0)
check("the data is modified", oCloudApp.lModified)
check("the data still respects the SLA (no orphan VM)", oCloudApp.validateAll())

see nl + "--- a user without requests is deleted at once ---" + nl
oCloudApp.oGridSLA.addItem(["20", "Lonely", "1", "4", "8", "50", "50", "10"])
cRAAutoAnswer = "no"
oCloudApp.oGridSLA.oTable.selectRow(oCloudApp.oGridSLA.itemCount() - 1)
nBefore = oCloudApp.oGridSLA.itemCount()
oCloudApp.deleteSLA()
check("no question, the user is deleted", oCloudApp.oGridSLA.itemCount() = nBefore - 1)

see nl + "--- deleting a server frees its VM rows ---" + nl
oCloudApp.oGridVM.restoreCell(1, 2, "3")
oCloudApp.oGridServers.oTable.selectRow(2)
check("server 3 is selected", oCloudApp.oGridServers.cell(3, 1) = "3")
oCloudApp.deleteServer()
check("the VM row points to nothing", oCloudApp.oGridVM.cell(1, 2) = "Not-Determined")
check("data is valid", oCloudApp.validateAll())
cRAAutoAnswer = ""

see nl + "FAILURES : " + nFailures + nl

func findUser cName
	for x = 1 to oCloudApp.oGridSLA.itemCount()
		if oCloudApp.oGridSLA.cell(x, 2) = cName
			return x
		ok
	next
	return 0

func countRows cName
	nCount = 0
	for x = 1 to oCloudApp.oGridVM.itemCount()
		if oCloudApp.oGridVM.cell(x, 3) = cName
			nCount++
		ok
	next
	return nCount

func check cName, lOk
	if lOk
		see "PASS " + cName + nl
	else
		see "FAIL " + cName + nl
		nFailures++
	ok
