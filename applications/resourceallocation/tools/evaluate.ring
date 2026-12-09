# Evaluates database files without the GUI : validation problems, then the
# result (physical servers / migrations) of every algorithm in every
# consolidation mode - the numbers shown in the All Results chart.
#
#   ring tools/evaluate.ring Database/test9.dbf [more files...]
#   ring tools/evaluate.ring            (all the files of the Database folder)
#   add the word  nolp  to skip the Linear Programming algorithm (it can be slow)

load "dbflib.ring"
load "validate.ring"
load "util.ring"
load "rabase.ring"
load "algwindow.ring"
load "lp.ring"
load "ffd.ring"
load "bfd.ring"
load "wfd.ring"
load "awfd.ring"

aFiles = []
lSkipLP = false
for x = 3 to len(sysargv)
	if lower(sysargv[x]) = "nolp"
		lSkipLP = true
	else
		aFiles + sysargv[x]
	ok
next
if len(aFiles) = 0
	for cName in dir("Database")
		if lower(right(cName[1], 4)) = ".dbf"
			aFiles + ("Database/" + cName[1])
		ok
	next
ok

for cFile in aFiles
	evaluateFile(cFile)
next

func evaluateFile cFile
	aServers = []
	aSLA = []
	aVM = []
	oDbf = new DBFFile
	oDbf.open(cFile)
	while not oDbf.isEof()
		aRow = []
		for x = 1 to 8
			if oDbf.findFieldIndex("F" + x) != 0
				aRow + trim(oDbf.fieldGet("F" + x))
			ok
		next
		switch number(oDbf.fieldGet("RecType"))
		on 1
			aServers + [aRow[1], aRow[2], aRow[3], aRow[4], aRow[5], aRow[6]]
		on 2
			aSLA + aRow
		on 3
			aVM + aRow
		off
		oDbf.skip(1)
	end
	oDbf.close()
	see nl + "=== " + cFile + " : " + len(aServers) + " servers, " + len(aSLA) + " users, " + len(aVM) + " VM requests" + nl
	nProblems = checkRows(aServers, aRulesServers, "server") + checkRows(aSLA, aRulesSLA, "user") + checkRows(aVM, aRulesVM, "vm")
	for aV in aVM
		lFound = false
		for aU in aSLA
			if aU[2] = aV[3]
				lFound = true
			ok
		next
		if not lFound and aV[3] != "---"
			see "  note: VM " + aV[1] + " belongs to '" + aV[3] + "' that is not in the users table" + nl
		ok
	next
	see "  validation problems : " + nProblems + nl
	aSlaList = RA_SlaProblems(aSLA, aVM)
	see "  SLA problems : " + len(aSlaList) + nl
	for x = 1 to min(len(aSlaList), 4)
		see "    " + aSlaList[x] + nl
	next
	aAlgs = [new LPClass, new FFDClass, new BFDClass, new WFDClass, new AWFDClass]
	aNames = ["LP ", "FFD", "BFD", "WFD", "AWFD"]
	see "  algorithm   static(srv/mig)   dynamic(srv/mig)   dyn.+control(srv/mig)   time" + nl
	for x = 1 to 5
		if x = 1 and lSkipLP
			loop
		ok
		cLine = "  " + aNames[x] + "         "
		cSolutions = ""
		nStart = clock()
		for nMode = 1 to 3
			o = aAlgs[x]
			o.aServers = aServers
			o.aSLA = aSLA
			o.aVM = aVM
			o.nConsolidation = nMode
			o.process()
			o.determineRightSolution()
			cLine += padNum(o.nRSPhysicalServers) + "/" + padNum(o.nRSMigrations) + "              "
			if x = 1
				cSolutions += " " + o.getSolutionsCount() + "(total " + len(o.aSolutions) + ")"
			ok
		next
		see cLine + ((clock() - nStart) / clockspersecond()) + " s"
		if x = 1
			see "   solutions:" + cSolutions
		ok
		see nl
	next

func padNum n
	return left("" + n + "   ", 3)

func checkRows aRows, aRules, cKind
	nCount = 0
	for r = 1 to len(aRows)
		for c = 1 to len(aRules)
			aR = RA_CheckValue(aRules[c], aRows[r][c])
			if aR[1] != "" and not (cKind = "vm" and left(aRows[r][8], 10) = "Time spent" and c < 8)
				see "  PROBLEM " + cKind + " row " + r + " : " + aR[1] + nl
				nCount++
			ok
		next
	next
	return nCount
