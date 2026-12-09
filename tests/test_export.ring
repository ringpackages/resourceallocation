# Tests of the export of the results (ReportLib).  Run from the program folder :  ring tests/test_export.ring

load "guilib.ring"
load "reportlib.ring"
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
load "export.ring"
load "all.ring"
load "cloudapp.ring"

nFailures = 0
cTestBase = sysget("TEMP") + "/ra_export_test"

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
oAll.showWindow()

check("results are ready", not oAll.lBusy)
aBest = oAll.bestLines()
check("3 best lines", len(aBest) = 3)
see aBest[1] + nl + aBest[2] + nl + aBest[3] + nl
check("best static is 3 servers", substr(aBest[1], "3 servers") > 0)
check("servers rows", len(oAll.gridRows(1)) = 5)
check("users rows", len(oAll.gridRows(2)) = 6)
check("vm rows", len(oAll.gridRows(3)) = 10)
check("server row has 6 cells", len(oAll.gridRows(1)[1]) = 6)
check("vm row has 8 cells", len(oAll.gridRows(3)[1]) = 8)

for cExt in ["pdf", "html", "csv"]
	cTestFile = cTestBase + "." + cExt
	if fexists(cTestFile)
		remove(cTestFile)
	ok
	check(cExt + " is created", oAll.writeReport(cExt, cTestFile))
	nTestSize = 0
	if fexists(cTestFile)
		nTestSize = len(read(cTestFile))
	ok
	see cTestFile + " " + nTestSize + nl
	check(cExt + " file exists and is not empty", nTestSize > 200)
next
cHtml = read(cTestBase + ".html")
check("html has the title", substr(cHtml, "Resource Allocation Report") > 0)
check("html has an algorithm row", substr(cHtml, "First-Fit Decreasing") > 0)
check("html has a user", substr(cHtml, "Grace") > 0)
check("html has the chart title", substr(cHtml, "Physical servers used") > 0 or substr(cHtml, "<img") > 0)

see nl + "FAILURES : " + nFailures + nl

func check cName, lOk
	if lOk
		see "PASS  " + cName + nl
	else
		see "FAIL  " + cName + nl
		nFailures++
	ok
