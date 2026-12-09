# Opens the ReportLib preview window for a second and takes a picture of it.
# Run from the program folder :  ring tests/test_export_preview.ring

load "guilib.ring"
load "reportlib.ring"
load "export.ring"

oApp = new qApp
aTable = [["Linear Programming (LP)", "3", "0", "3", "1", "3", "0"], ["First-Fit Decreasing (FFD)", "3", "0", "3", "6", "3", "4"]]
aBars = [["LP", 3, 3, 3], ["FFD", 3, 3, 3]]
aServerRows = [["1", "16", "64", "2000", "1000", "0"]]
aUserRows = [["1", "Grace", "2", "16", "32", "800", "400", "720"]]
aVMRows = [["1", "Not-Determined", "Grace", "12", "24", "400", "300", "Create Request"]]
RA_ExportReport("preview", "", "Data file : test", aTable, aBars, ["Best Static : 3 servers (LP, FFD)"], aServerRows, aUserRows, aVMRows)
oPreviewTimer = new qTimer(oApp) {
	setInterval(1500)
	setTimeoutEvent("PreviewShot()")
	start()
}
oApp.exec()

func PreviewShot
	oShotWin = oApp.activeWindow()
	see "active window : " + oShotWin.windowTitle() + " " + oShotWin.width() + "x" + oShotWin.height() + nl
	oApp.quit()
