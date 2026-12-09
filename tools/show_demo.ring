# Opens the demo data file and shows All Results.  Run :  ring tools/show_demo.ring (from the program folder)
# Written in Ring + RingQt.
#

load "guilib.ring"
load "reportlib.ring"

load "theme.ring"
load "validate.ring"
load "util.ring"
load "dbflib.ring"
load "rabase.ring"
load "algwindow.ring"
load "lp.ring"
load "ffd.ring"
load "bfd.ring"
load "wfd.ring"
load "awfd.ring"
load "export.ring"
load "all.ring"
load "cloudapp.ring"

# the objects are global because the Qt events refer to them by name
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
oStartTimer = new qTimer(oApp) {
	setInterval(800)
	setTimeoutEvent("StartAllResults()")
	start()
}
oApp.exec()

func StartAllResults
	oStartTimer.stop()
	oCloudApp.allResults()
