# Input validation : the limits of every value the user can enter, and the
# functions that check them (used by the grids when a cell is edited, and by
# the program before an algorithm is started).

# limits : [min, max]
aLimitCPU = [0.1, 100]               # GHz
aLimitMemory = [0.1, 100000]         # GB
aLimitStorage = [0.1, 10000000]      # GB
aLimitBandwidth = [0.1, 1000000]     # MBps
aLimitCounter = [0, 100000]
aLimitVMs = [1, 100000]
aLimitHours = [1, 100000]
aLimitID = [1, 999999]
nMaxText = 50                        # the size of a field in the database file

# the columns of every table : [label, kind, min, max]
#   kinds : id, int, num, text, server, desc, dash
aRulesServers = [
	[ "ID", "id", aLimitID[1], aLimitID[2] ],
	[ "CPU", "num", aLimitCPU[1], aLimitCPU[2] ],
	[ "Memory", "num", aLimitMemory[1], aLimitMemory[2] ],
	[ "Storage", "num", aLimitStorage[1], aLimitStorage[2] ],
	[ "Bandwidth", "num", aLimitBandwidth[1], aLimitBandwidth[2] ],
	[ "VM Counter", "int", aLimitCounter[1], aLimitCounter[2] ]
]

aRulesSLA = [
	[ "ID", "id", aLimitID[1], aLimitID[2] ],
	[ "User Name", "text", 1, nMaxText ],
	[ "Max. VMs", "int", aLimitVMs[1], aLimitVMs[2] ],
	[ "Max. CPU", "num", aLimitCPU[1], aLimitCPU[2] ],
	[ "Max. Memory", "num", aLimitMemory[1], aLimitMemory[2] ],
	[ "Max. Storage", "num", aLimitStorage[1], aLimitStorage[2] ],
	[ "Max. Bandwidth", "num", aLimitBandwidth[1], aLimitBandwidth[2] ],
	[ "Max. Hours", "int", aLimitHours[1], aLimitHours[2] ]
]

aRulesVM = [
	[ "ID", "id", aLimitID[1], aLimitID[2] ],
	[ "Server ID", "server", aLimitID[1], aLimitID[2] ],
	[ "User ID", "text", 1, nMaxText ],
	[ "CPU", "num", aLimitCPU[1], aLimitCPU[2] ],
	[ "Memory", "num", aLimitMemory[1], aLimitMemory[2] ],
	[ "Storage", "num", aLimitStorage[1], aLimitStorage[2] ],
	[ "Bandwidth", "num", aLimitBandwidth[1], aLimitBandwidth[2] ],
	[ "Description", "desc", 1, nMaxText ]
]

aRequestTypes = [ "Create Request", "Update Request", "VM Usage" ]

# true when the text is a number : digits with at most one decimal point
func RA_IsNumber cText
	nDigits = 0
	nPoints = 0
	for x = 1 to len(cText)
		cChar = cText[x]
		if isdigit(cChar)
			nDigits++
		but cChar = "." and nPoints = 0
			nPoints++
		else
			return false
		ok
	next
	return nDigits > 0

# the number text without useless zeros (002.50 -> 2.5, 4.0 -> 4, .5 -> 0.5)
func RA_CleanNumber cText
	cText = trim("" + cText)
	nPoint = substr(cText, ".")
	if nPoint = 0
		cInt = cText
		cFrac = ""
	else
		cInt = left(cText, nPoint - 1)
		cFrac = substr(cText, nPoint + 1)
	ok
	while len(cInt) > 1 and left(cInt, 1) = "0"
		cInt = substr(cInt, 2)
	end
	if cInt = ""
		cInt = "0"
	ok
	while len(cFrac) > 0 and right(cFrac, 1) = "0"
		cFrac = left(cFrac, len(cFrac) - 1)
	end
	if cFrac = ""
		return cInt
	ok
	return cInt + "." + cFrac

# Checks one value.
# Returns [cError, cCleanText] : cError is "" when the value is valid.
func RA_CheckValue aRule, cText
	cLabel = aRule[1]
	cKind = aRule[2]
	nMin = aRule[3]
	nMax = aRule[4]
	cText = trim(cText)
	if cKind = "dash"
		return ["", cText]
	ok
	if cText = ""
		return [cLabel + " can't be empty", cText]
	ok
	switch cKind
	on "text"
		if len(cText) > nMax
			return [cLabel + " is too long (maximum " + nMax + " characters)", cText]
		ok
		return ["", cText]
	on "desc"
		for cType in aRequestTypes
			if cText = cType
				return ["", cText]
			ok
		next
		if left(cText, 10) = "Time spent" and len(cText) <= nMax
			return ["", cText]
		ok
		return [cLabel + " must be: Create Request, Update Request, VM Usage or Time spent ...", cText]
	on "server"
		if cText = "Not-Determined"
			return ["", cText]
		ok
		cKind = "id"
	off
	cText = substr(cText, ",", ".")
	if left(cText, 1) = "-"
		return [cLabel + " can't be negative", cText]
	ok
	if not RA_IsNumber(cText)
		return [cLabel + " must be a number", cText]
	ok
	cClean = RA_CleanNumber(cText)
	nValue = number(cClean)
	if cKind = "id" or cKind = "int"
		if nValue != floor(nValue)
			return [cLabel + " must be a whole number", cText]
		ok
	ok
	if nValue < nMin
		return [cLabel + " must be at least " + RA_CleanNumber(nMin), cText]
	ok
	if nValue > nMax
		return [cLabel + " must be at most " + RA_CleanNumber(nMax), cText]
	ok
	return ["", cClean]

# SLA enforcement : the problems of the VM requests against the maximums of their users.
#   aSLA : [ID, UserName, MaxVMs, MaxCPU, MaxMemory, MaxStorage, MaxBandwidth, MaxHours]
#   aVM  : [ID, ServerID, UserID(name), CPU, Memory, Storage, Bandwidth, Description]
# Rules : every request must stay within the Max CPU / Memory / Storage / Bandwidth of its user,
# a user can't have more virtual machines than Max VMs, and the user of a VM must exist.
# Max Hours : the VMs of a user run from the first request of the user to the end of the list, the sum of the
# Time spent rows after that request can't be more than the Max Hours of the user.
# Returns a list of messages, empty when everything respects the SLA.
func RA_SlaProblems aSLA, aVM
	aList = []
	# the users must be unique
	for x = 1 to len(aSLA)
		for y = x + 1 to len(aSLA)
			if aSLA[x][2] = aSLA[y][2]
				aList + ("Users - the name '" + aSLA[x][2] + "' is used by more than one user")
			ok
		next
	next
	aLabels = ["CPU", "Memory", "Storage", "Bandwidth"]
	aUnits = ["GHz", "GB", "GB", "MBps"]
	aCounted = []      # [user, VM id] already counted for Max VMs
	for r = 1 to len(aVM)
		cUser = aVM[r][3]
		if left(aVM[r][8], 10) = "Time spent"
			if RA_TimeHours(aVM[r][8]) < 0
				aList + ("Virtual machines - row " + r + " : the time '" + aVM[r][8] +
						 "' is not valid, use the form Time spent (5) Mins - the unit is Secs, Mins, Hours or Days")
			ok
			loop
		ok
		nUser = 0
		for u = 1 to len(aSLA)
			if aSLA[u][2] = cUser
				nUser = u
				exit
			ok
		next
		if nUser = 0
			aList + ("Virtual machines - row " + r + " : the user '" + cUser + "' of VM " + aVM[r][1] +
					 " is not in the Users table")
			loop
		ok
		for c = 1 to 4
			nValue = RA_Val(aVM[r][3 + c])
			nMax = RA_Val(aSLA[nUser][3 + c])
			if nValue > nMax
				aList + ("Virtual machines - row " + r + " : VM " + aVM[r][1] + " requests " +
						 RA_CleanNumber(nValue) + " " + aUnits[c] + " of " + aLabels[c] + ", but the maximum of " +
						 cUser + " is " + RA_CleanNumber(nMax) + " " + aUnits[c])
			ok
		next
		if aVM[r][8] = "Create Request"
			lCounted = false
			for q = 1 to len(aCounted)
				if aCounted[q][1] = cUser and aCounted[q][2] = aVM[r][1]
					lCounted = true
				ok
			next
			if not lCounted
				aCounted + [cUser, aVM[r][1]]
			ok
		ok
	next
	for u = 1 to len(aSLA)
		nVMs = 0
		for q = 1 to len(aCounted)
			if aCounted[q][1] = aSLA[u][2]
				nVMs++
			ok
		next
		if nVMs > RA_Val(aSLA[u][3])
			aList + ("Users - " + aSLA[u][2] + " has " + nVMs + " virtual machines, but the maximum is " +
					 RA_CleanNumber(RA_Val(aSLA[u][3])))
		ok
	next
	# Max Hours
	for nHoursUser = 1 to len(aSLA)
		nHoursFirst = 0
		for nHoursRow = 1 to len(aVM)
			if left(aVM[nHoursRow][8], 10) != "Time spent" and aVM[nHoursRow][3] = aSLA[nHoursUser][2]
				nHoursFirst = nHoursRow
				exit
			ok
		next
		if nHoursFirst = 0
			loop
		ok
		nHoursTotal = 0
		for nHoursRow = nHoursFirst + 1 to len(aVM)
			if left(aVM[nHoursRow][8], 10) = "Time spent"
				nHoursOne = RA_TimeHours(aVM[nHoursRow][8])
				if nHoursOne > 0
					nHoursTotal += nHoursOne
				ok
			ok
		next
		nHoursMax = RA_Val(aSLA[nHoursUser][8])
		if nHoursTotal > nHoursMax + 0.000001
			aList + ("Users - the VMs of " + aSLA[nHoursUser][2] + " run for " + RA_CleanNumber(nHoursTotal) +
					 " hours (from request " + nHoursFirst + " to the end), but the maximum is " +
					 RA_CleanNumber(nHoursMax) + " hours")
		ok
	next
	return aList

# The hours of a Time spent text like "Time spent (90) Mins" : -1 when the text is not valid
func RA_TimeHours cTimeText
	nOpen = substr(cTimeText, "(")
	nClose = substr(cTimeText, ")")
	if nOpen = 0 or nClose < nOpen + 2
		return -1
	ok
	cAmount = trim(substr(cTimeText, nOpen + 1, nClose - nOpen - 1))
	if not RA_IsNumber(cAmount)
		return -1
	ok
	nAmount = number(cAmount)
	if nAmount < 0
		return -1
	ok
	cUnit = lower(trim(substr(cTimeText, nClose + 1)))
	if cUnit = "secs" or cUnit = "sec"
		return nAmount / 3600
	but cUnit = "mins" or cUnit = "min"
		return nAmount / 60
	but cUnit = "hours" or cUnit = "hour" or cUnit = "hrs"
		return nAmount
	but cUnit = "days" or cUnit = "day"
		return nAmount * 24
	ok
	return -1
