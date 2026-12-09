# One-off tool : makes the sample files respect the SLA rules (see RA_SlaProblems in validate.ring).
#  - duplicate user names get a number (Test, Test2, ...)
#  - the maximums of every user are raised to cover its VM requests (the server data and the VM
#    requests are not touched, so the algorithms give the same results)
# (One-off tool : the original copies were deleted, so it is kept only as a record of what was changed.)
#
#   ring tools/fix_samples.ring

load "dbflib.ring"
load "validate.ring"
load "util.ring"

for aFile in dir("Database")
	cName = aFile[1]
	if lower(right(cName, 4)) = ".dbf" and cName != "demo_datacenter.dbf"
		fixFile("Database/" + cName)
	ok
next

func fixFile cFile
	aServers = []
	aSLA = []
	aVM = []
	oDbf = new DBFFile
	oDbf.open(cFile)
	while not oDbf.isEof()
		aRow = []
		for x = 1 to 8
			aRow + trim(oDbf.fieldGet("F" + x))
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
	aBefore = RA_SlaProblems(aSLA, aVM)
	# unique user names : the 2nd, 3rd ... user with the same name gets a number
	aSeen = []
	for u = 1 to len(aSLA)
		cBase = aSLA[u][2]
		nTimes = 0
		for q = 1 to len(aSeen)
			if aSeen[q] = cBase
				nTimes++
			ok
		next
		aSeen + cBase
		if nTimes > 0
			aSLA[u][2] = cBase + (nTimes + 1)
		ok
	next
	# raise the maximums to cover the requests of every user
	for u = 1 to len(aSLA)
		nVMs = 0
		aIDs = []
		for r = 1 to len(aVM)
			if aVM[r][3] = aSLA[u][2] and left(aVM[r][8], 10) != "Time spent"
				for c = 1 to 4
					if RA_Val(aVM[r][3 + c]) > RA_Val(aSLA[u][3 + c])
						aSLA[u][3 + c] = RA_CleanNumber(aVM[r][3 + c])
					ok
				next
				if aVM[r][8] = "Create Request" and find(aIDs, aVM[r][1]) = 0
					aIDs + aVM[r][1]
				ok
			ok
		next
		if len(aIDs) > RA_Val(aSLA[u][3])
			aSLA[u][3] = "" + len(aIDs)
		ok
	next
	aAfter = RA_SlaProblems(aSLA, aVM)
	aStructure = [ ["RecType", "N", 3, 0] ]
	for x = 1 to 12
		aStructure + ["F" + x, "C", 50, 0]
	next
	remove(cFile)
	oDbf = new DBFFile
	oDbf.create(cFile, aStructure)
	addRows(oDbf, 1, aServers)
	addRows(oDbf, 2, aSLA)
	addRows(oDbf, 3, aVM)
	oDbf.close()
	see cFile + " : SLA problems " + len(aBefore) + " -> " + len(aAfter) + nl

func addRows oDbf, nRecType, aRows
	for aRow in aRows
		oDbf.append()
		oDbf.replace("RecType", nRecType)
		for x = 1 to len(aRow)
			oDbf.replace("F" + x, aRow[x])
		next
	next
