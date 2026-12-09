# The program side of the "Unsaved changes" test (the keys are sent by tools/type_unsaved.ring,
# start that one first).
#
#   ring tools/type_unsaved.ring
#   ring tools/test_unsaved.ring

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

cTarget = sysget("TEMP") + "\ra_unsaved_test.dbf"
nFailures = 0
if fexists(cTarget)
	remove(cTarget)
ok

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
oCloudApp.restoreFromFile("Database/demo_datacenter.dbf")
oCloudApp.addServer()

check("1 Escape : the question is cancelled", oCloudApp.confirmDiscard("testing") = false)
check("1 the data is still modified", oCloudApp.lModified)
check("2 Enter : Save + file name -> continue", oCloudApp.confirmDiscard("testing"))
check("2 the file was written", fexists(cTarget))
check("2 the data is not modified any more", oCloudApp.lModified = false)
oCloudApp.addServer()
check("3 Tab+Enter : Discard -> continue", oCloudApp.confirmDiscard("testing"))
if fexists(cTarget)
	remove(cTarget)
ok
see "FAILURES : " + nFailures + nl

func check cName, lOk
	if lOk
		see "PASS " + cName + nl
	else
		see "FAIL " + cName + nl
		nFailures++
	ok
