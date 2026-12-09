# The program side of the dialog test : it only clicks the buttons.
# The typing is done by the external script tools/type_dialogs.ring
# (start it first, in another console).
#
#   ring tools/type_dialogs.ring
#   ring tools/test_dialogs.ring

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

cTarget = sysget("TEMP") + "\ra_dialog_test.dbf"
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
if fexists(cTarget)
	remove(cTarget)
ok

clickButton("restoreFromDatabase")
check("1 restore: 10 servers / 5 users / 5 VMs", rows() = "10/5/5")

clickButton("saveToDatabase")
check("2 save: file created", fexists(cTarget))

clickButton("restoreFromDatabase")
check("3 cancel: nothing changed", rows() = "10/5/5")

oCloudApp.oGridServers.deleteAllItems()
oCloudApp.oGridSLA.deleteAllItems()
oCloudApp.oGridVM.deleteAllItems()
clickButton("restoreFromDatabase")
check("4 the saved file restores 10/5/5", rows() = "10/5/5")

if fexists(cTarget)
	remove(cTarget)
ok
see "FAILURES : " + nFailures + nl

func rows
	return "" + oCloudApp.oGridServers.itemCount() + "/" + oCloudApp.oGridSLA.itemCount() + "/" + oCloudApp.oGridVM.itemCount()

func check cName, lOk
	if lOk
		see "PASS " + cName + nl
	else
		see "FAIL " + cName + nl
		nFailures++
	ok

func clickButton cMethod
	for aButton in oCloudApp.aButtons
		if aButton[1] = cMethod
			aButton[2].click()
			return
		ok
	next
