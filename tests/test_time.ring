# Tests of the Time spent requests (the VMs are released at the Max Hours of their user).
# Run from the program folder :  ring tests/test_time.ring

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
aAlgs = [new LPClass, new FFDClass, new BFDClass, new WFDClass, new AWFDClass]
aAlgNames = ["LP", "FFD", "BFD", "WFD", "AWFD"]
aModeNames = ["static", "dynamic", "dynamic+control"]

# one server of 4 GHz ; Ann may keep a VM for 2 hours, Bob for 100 hours
aOne = [["1","4","16","500","250","0"]]
aTwo = [["1","4","16","500","250","0"], ["2","4","16","500","250","0"]]
aUsers = [["1","Ann","3","4","16","500","250","2"], ["2","Bob","3","4","16","500","250","100"]]

see "--- the VM of Ann is released after 2 hours, the server is free for Bob ---" + nl
aVMs = [vmRow("1","Ann","3","Create Request"), timeRow("(2) Hours"), vmRow("2","Bob","3","Create Request")]
for nA = 1 to 5
	for nM = 1 to 3
		aR = runCase(aAlgs[nA], nM, aOne, aUsers, aVMs)
		check(aAlgNames[nA] + " " + aModeNames[nM] + " : feasible with 1 server", aR[1] = 1)
	next
next

see nl + "--- after only 1 hour nothing is released ---" + nl
aVMs = [vmRow("1","Ann","3","Create Request"), timeRow("(1) Hours"), vmRow("2","Bob","3","Create Request")]
for nA = 1 to 5
	for nM = 1 to 3
		aR = runCase(aAlgs[nA], nM, aOne, aUsers, aVMs)
		check(aAlgNames[nA] + " " + aModeNames[nM] + " : no feasible solution", aR[1] = 0)
	next
next

see nl + "--- the time adds up over several rows (90 + 90 mins = 3 hours) ---" + nl
aVMs = [vmRow("1","Ann","3","Create Request"), timeRow("(90) Mins"), vmRow("2","Bob","3","Create Request")]
aR = runCase(aAlgs[2], 1, aOne, aUsers, aVMs)
check("Bob after 1.5 hours : no room yet", aR[1] = 0)
aVMs = [vmRow("1","Ann","3","Create Request"), timeRow("(90) Mins"), timeRow("(90) Mins"), vmRow("2","Bob","3","Create Request")]
aR = runCase(aAlgs[2], 1, aOne, aUsers, aVMs)
check("Bob after 3 hours : the VM of Ann is gone", aR[1] = 1)

see nl + "--- the clock starts at the Create Request of every VM ---" + nl
aVMs = [timeRow("(5) Hours"), vmRow("1","Ann","3","Create Request"), timeRow("(1) Hours"), vmRow("2","Bob","3","Create Request")]
aR = runCase(aAlgs[2], 1, aOne, aUsers, aVMs)
check("time before the Create Request does not count", aR[1] = 0)

see nl + "--- the servers used are counted before the VMs are released ---" + nl
aVMs = [vmRow("1","Ann","3","Create Request"), vmRow("2","Bob","3","Create Request"), timeRow("(2) Hours")]
for nM = 1 to 3
	aR = runCase(aAlgs[2], nM, aTwo, aUsers, aVMs)
	check("FFD " + aModeNames[nM] + " : 2 servers were needed (peak), not 1", aR[1] = 2)
next

see nl + "--- Max Hours of 100 : nothing expires, the same result as without time ---" + nl
aVMs = [vmRow("1","Bob","3","Create Request"), timeRow("(2) Hours"), vmRow("2","Bob","3","Create Request")]
aR = runCase(aAlgs[2], 1, aOne, aUsers, aVMs)
check("no room for the second VM of Bob", aR[1] = 0)
aVMs = [vmRow("1","Bob","2","Create Request"), vmRow("2","Bob","1","Create Request"), timeRow("(2) Hours")]
aR = runCase(aAlgs[2], 1, aOne, aUsers, aVMs)
aR2 = runCase(aAlgs[2], 1, aOne, aUsers, [aVMs[1], aVMs[2]])
check("a Time spent row alone changes nothing", aR[1] = aR2[1] and aR[1] = 1)

see nl + "--- requests of a released VM are ignored ---" + nl
aVMs = [vmRow("1","Ann","3","Create Request"), timeRow("(2) Hours"), vmRow("1","Ann","4","Update Request"),
		vmRow("2","Bob","3","Create Request")]
for nM = 2 to 3
	for nA = 1 to 5
		aR = runCase(aAlgs[nA], nM, aOne, aUsers, aVMs)
		check(aAlgNames[nA] + " " + aModeNames[nM] + " : update after the release is ignored", aR[1] = 1 and aR[2] = 0)
	next
next

see nl + "--- the released VM is shown in the solution ---" + nl
aVMs = [vmRow("1","Ann","3","Create Request"), timeRow("(2) Hours"), vmRow("2","Bob","3","Create Request")]
runCase(aAlgs[2], 1, aOne, aUsers, aVMs)
check("the solution says Released", aAlgs[2].aSolutions[len(aAlgs[2].aSolutions)][3][1][2] = "Released")
check("the report mentions it", substr(aAlgs[2].solutionsReport(), "Released") > 0)

see nl + "--- an update of a live VM is not affected ---" + nl
aVMs = [vmRow("1","Bob","2","Create Request"), vmRow("1","Bob","3","Update Request"), timeRow("(2) Hours"),
		vmRow("2","Ann","1","Create Request")]
aR = runCase(aAlgs[2], 2, aTwo, aUsers, aVMs)
check("dynamic with update and time works", aR[1] >= 1)

see nl + "FAILURES : " + nFailures + nl

# runs one algorithm : returns [physical servers (0 = no solution), migrations]
func runCase oAlg, nMode, aS, aU, aV
	oAlg.aServers = aS
	oAlg.aSLA = aU
	oAlg.aVM = aV
	oAlg.nConsolidation = nMode
	oAlg.process()
	oAlg.determineRightSolution()
	if oAlg.getSolutionsCount() = 0
		return [0, 0]
	ok
	return [oAlg.nRSPhysicalServers, oAlg.nRSMigrations]

func timeRow cText
	return ["---","---","---","---","---","---","---","Time spent " + cText]

func vmRow cID, cUser, cCPU, cType
	return [cID, "Not-Determined", cUser, cCPU, "4", "10", "10", cType]

func check cName, lOk
	if lOk
		see "PASS " + cName + nl
	else
		see "FAIL " + cName + nl
		nFailures++
	ok
