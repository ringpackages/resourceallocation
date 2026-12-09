# Resource Allocation - base class shared by all the algorithms
#
# Data layout (all lists are 1-based, values converted to numbers by PrepareData):
#   aServers[i] = [ID, CPU, Memory, Storage, Bandwidth, VMCounter]
#   aSLA[i]     = [ID, UserName, MaxVMs, MaxCPU, MaxMemory, MaxStorage, MaxBandwidth, MaxHours]
#   aVM[i]      = [ID, ServerID, UserID, CPU, Memory, Storage, Bandwidth, Description]

class RABaseClass

	aServers = []
	aSLA = []
	aVM = []

	S_ID = 0
	S_CPU = 0
	S_Memory = 0
	S_Storage = 0
	S_Bandwidth = 0
	S_Status = "OFF"
	S_Index = 0

	A_ID = 0
	A_UserName = ""
	A_VMs = 0
	A_CPU = 0
	A_Memory = 0
	A_Storage = 0
	A_Bandwidth = 0
	A_Hours = 0
	A_Index = 0

	VM_ID = 0
	VM_ServerID = 0
	VM_UserID = 0
	VM_CPU = 0
	VM_Memory = 0
	VM_Storage = 0
	VM_Bandwidth = 0
	VM_Description = 0
	VM_Index = 0

	aOLDServers = []
	aOLDSLA = []
	aOLDVM = []

	aSolutions = []
	nSolutionsStart = 1
	nMaxSolutions = 0          # 0 = no limit : the algorithm stops when it stores more solutions
	lTooMany = false           # true when the limit was reached (the results are then not valid)
	nPhysicalServersUsed = 0
	nMigrations = 0
	nRightSolution = 0
	nRSPhysicalServers = 0
	nRSMigrations = 0
	nOldMigrations = 0
	aActiveVM = []
	nPeakServers = 0           # most servers in use just before VMs expired (kept in every solution)
	aExpiry = []               # [row of the Time spent request, VM ID] : the VM is released at that row

	func loadServerData nIndex
		S_ID = aServers[nIndex][1]
		S_CPU = aServers[nIndex][2]
		S_Memory = aServers[nIndex][3]
		S_Storage = aServers[nIndex][4]
		S_Bandwidth = aServers[nIndex][5]
		S_Status = aServers[nIndex][6]
		S_Index = nIndex
		return 0

	func loadSLAData nIndex
		A_ID = aSLA[nIndex][1]
		A_UserName = aSLA[nIndex][2]
		A_VMs = aSLA[nIndex][3]
		A_CPU = aSLA[nIndex][4]
		A_Memory = aSLA[nIndex][5]
		A_Storage = aSLA[nIndex][6]
		A_Bandwidth = aSLA[nIndex][7]
		A_Hours = aSLA[nIndex][8]
		A_Index = nIndex
		return 0

	func loadVMData nIndex
		VM_ID = aVM[nIndex][1]
		VM_ServerID = aVM[nIndex][2]
		VM_UserID = aVM[nIndex][3]
		VM_CPU = aVM[nIndex][4]
		VM_Memory = aVM[nIndex][5]
		VM_Storage = aVM[nIndex][6]
		VM_Bandwidth = aVM[nIndex][7]
		VM_Description = aVM[nIndex][8]
		VM_Index = nIndex
		return 0

	# can the loaded VM be hosted by the loaded server ?
	func checkVMBind2Server
		lRet = true
		if VM_CPU > S_CPU
			lRet = false
		ok
		if VM_Memory > S_Memory
			lRet = false
		ok
		if VM_Storage > S_Storage
			lRet = false
		ok
		if VM_Bandwidth > S_Bandwidth
			lRet = false
		ok
		return lRet

	func vmBind2Server
		S_CPU = S_CPU - VM_CPU
		S_Memory = S_Memory - VM_Memory
		S_Storage = S_Storage - VM_Storage
		S_Bandwidth = S_Bandwidth - VM_Bandwidth
		S_Status = S_Status + 1
		VM_ServerID = S_ID
		return 0

	func updateServerData
		nIndex = S_Index
		aServers[nIndex][1] = S_ID
		aServers[nIndex][2] = S_CPU
		aServers[nIndex][3] = S_Memory
		aServers[nIndex][4] = S_Storage
		aServers[nIndex][5] = S_Bandwidth
		aServers[nIndex][6] = S_Status
		return 0

	func updateVMData
		nIndex = VM_Index
		aVM[nIndex][2] = VM_ServerID
		return 0

	# the grids contain text: convert the numeric columns to numbers
	func prepareData
		for x = 1 to len(aServers)
			for c = 2 to 6
				aServers[x][c] = RA_Val(aServers[x][c])
			next
		next
		for x = 1 to len(aVM)
			for c = 4 to 7
				aVM[x][c] = RA_Val(aVM[x][c])
			next
		next
		return 0

	func saveState
		aOLDServers = aServers
		aOLDSLA = aSLA
		aOLDVM = aVM
		return 0

	func restoreState
		aServers = aOLDServers
		aSLA = aOLDSLA
		aVM = aOLDVM
		return 0

	func saveSolution
		a1 = aServers
		a2 = aSLA
		a3 = aVM
		nCounter = max(serversInUse(), nPeakServers)
		aSolutions + [a1, a2, a3, nCounter, nMigrations, nPeakServers]
		return 0

	# the number of servers hosting at least one VM now
	func serversInUse
		nCounter = 0
		for x = 1 to len(aServers)
			if aServers[x][6] > 0
				nCounter++
			ok
		next
		return nCounter

	func startSolutions
		aSolutions = []
		lTooMany = false
		nRightSolution = 0
		nRSPhysicalServers = 0
		nRSMigrations = 0
		nMigrations = 0
		nPeakServers = 0
		saveSolution()
		return 0

	func loadSolution nIndex
		aServers = aSolutions[nIndex][1]
		aSLA = aSolutions[nIndex][2]
		aVM = aSolutions[nIndex][3]
		nPhysicalServersUsed = aSolutions[nIndex][4]
		nMigrations = aSolutions[nIndex][5]
		nPeakServers = aSolutions[nIndex][6]
		return 0

	func getSolutionsCount
		if lTooMany
			return 0
		ok
		return len(aSolutions) - nSolutionsStart + 1

	# true (and the algorithm must stop) when there are more solutions than the limit
	func limitReached
		if nMaxSolutions > 0 and len(aSolutions) > nMaxSolutions
			lTooMany = true
		ok
		return lTooMany

	func solutionsReport
		if getSolutionsCount() = 0
			return ""
		ok
		cNL = char(13) + char(10)
		cReport = ""
		for x = nSolutionsStart to len(aSolutions)
			cReport += cNL + "Solution [" + (x - nSolutionsStart + 1) + "]"
			a3 = aSolutions[x][3]
			for x2 = 1 to len(a3)
				cReport += cNL + "VM ID [" + a3[x2][1] + "]  ----" + a3[x2][8] +
						   "--- Binded to Server ID [ " + a3[x2][2] + "]"
			next
			cReport += cNL + "Number of physical servers used : " + aSolutions[x][4]
			cReport += cNL + "Number of migrations : " + aSolutions[x][5]
			cReport += cNL + "======================="
		next
		determineRightSolution()
		cReport += cNL + "The Right Solution "
		cReport += cNL + "Solution Number   " + (nRightSolution - nSolutionsStart + 1)
		cReport += cNL + "Number of Physical Servers used : " + nRSPhysicalServers
		cReport += cNL + "Number of Migrations : " + nRSMigrations
		cReport += cNL + "======================="
		return cReport

	# the right solution = fewest physical servers, then fewest migrations
	func determineRightSolution
		for x = nSolutionsStart to len(aSolutions)
			a4 = aSolutions[x][4]
			a5 = aSolutions[x][5]
			if nRightSolution = 0
				nRightSolution = x
				nRSPhysicalServers = a4
				nRSMigrations = a5
			else
				if a4 < nRSPhysicalServers
					nRightSolution = x
					nRSPhysicalServers = a4
					nRSMigrations = a5
				ok
				if a4 = nRSPhysicalServers and a5 < nRSMigrations
					nRightSolution = x
					nRSPhysicalServers = a4
					nRSMigrations = a5
				ok
			ok
		next
		return 0

	# static consolidation: a VM keeps the maximum of all its later update requests
	func prepareStaticConsolidation
		nMax = len(aVM)
		for x = 1 to nMax
			if aVM[x][8] = "Create Request"
				for x2 = x+1 to nMax
					if aVM[x][1] = aVM[x2][1]
						aVM[x][4] = max(aVM[x][4], aVM[x2][4])
						aVM[x][5] = max(aVM[x][5], aVM[x2][5])
						aVM[x][6] = max(aVM[x][6], aVM[x2][6])
						aVM[x][7] = max(aVM[x][7], aVM[x2][7])
					ok
				next
			ok
		next
		return 0

	# ---------------------------------------------------------- time
	# The time passes at the Time spent requests. A VM runs from its Create Request and is released when its
	# running time reaches the Max Hours of its user. aExpiry = [[row of the Time spent request, VM ID], ...]
	func prepareExpiry
		aExpiry = []
		nClock = 0
		aRunning = []      # [VM ID, start time, Max Hours]
		for x = 1 to len(aVM)
			if aVM[x][8] = "Create Request"
				nMaxHours = 0
				for x2 = 1 to len(aSLA)
					if aSLA[x2][2] = aVM[x][3]
						nMaxHours = RA_Val(aSLA[x2][8])
					ok
				next
				lKnown = false
				for x2 = 1 to len(aRunning)
					if aRunning[x2][1] = aVM[x][1]
						lKnown = true
					ok
				next
				if nMaxHours > 0 and not lKnown
					aRunning + [aVM[x][1], nClock, nMaxHours]
				ok
			but left(aVM[x][8], 10) = "Time spent"
				nStep = RA_TimeHours(aVM[x][8])
				if nStep > 0
					nClock += nStep
				ok
				x2 = 1
				while x2 <= len(aRunning)
					if nClock - aRunning[x2][2] >= aRunning[x2][3] - 0.000001
						aExpiry + [x, aRunning[x2][1]]
						del(aRunning, x2)
					else
						x2++
					ok
				end
			ok
		next
		return 0

	# has the VM expired before request number nRow ?
	func vmExpired cVMID, nRow
		for x = 1 to len(aExpiry)
			if aExpiry[x][1] < nRow and aExpiry[x][2] = cVMID
				return true
			ok
		next
		return false

	# the IDs of the VMs released at request number nRow
	func expiringAt nRow
		aIDs = []
		for x = 1 to len(aExpiry)
			if aExpiry[x][1] = nRow
				aIDs + aExpiry[x][2]
			ok
		next
		return aIDs

	# index of the request that holds the VM cVMID now (the latest Create/Update request before nRow), 0 = none
	func currentRequest cVMID, nRow
		for x = nRow - 1 to 1 step -1
			if aVM[x][1] = cVMID and (aVM[x][8] = "Create Request" or aVM[x][8] = "Update Request")
				return x
			ok
		next
		return 0

	# release the resources of VM number nIndex on the server hosting it
	func unBindVM nIndex
		nCPU = aVM[nIndex][4]
		nMemory = aVM[nIndex][5]
		nStorage = aVM[nIndex][6]
		nBandwidth = aVM[nIndex][7]
		cServerID = aVM[nIndex][2]
		nMax = len(aServers)
		x = 1
		for x = 1 to nMax
			if aServers[x][1] = cServerID
				aServers[x][2] = aServers[x][2] + nCPU
				aServers[x][3] = aServers[x][3] + nMemory
				aServers[x][4] = aServers[x][4] + nStorage
				aServers[x][5] = aServers[x][5] + nBandwidth
				aServers[x][6] = aServers[x][6] - 1
				exit
			ok
		next
		return x

	# latest request of every VM (aActiveVM[i][9] = true when the VM has one request only,
	# aActiveVM[i][10] = index of the request in aVM)
	func setActiveVMRequests
		aActiveVM = []
		for x = len(aVM) to 1 step -1
			a1 = aVM[x][1]
			a2 = aVM[x][2]
			a3 = aVM[x][3]
			a4 = aVM[x][4]
			a5 = aVM[x][5]
			a6 = aVM[x][6]
			a7 = aVM[x][7]
			a8 = aVM[x][8]
			lFound = false
			for x2 = 1 to len(aActiveVM)
				if aActiveVM[x2][1] = a1
					lFound = true
					aActiveVM[x2][9] = false
					exit
				ok
			next
			if lFound = false
				aActiveVM + [a1, a2, a3, a4, a5, a6, a7, a8, true, x]
			ok
		next
		return 0

	# Compares the resources (CPU, Memory, Storage, Bandwidth - in this order) of
	# server nA and server nB. Returns -1, 0 or 1.
	func compareServers nA, nB
		for c = 2 to 5
			if aServers[nA][c] < aServers[nB][c]
				return -1
			but aServers[nA][c] > aServers[nB][c]
				return 1
			ok
		next
		return 0

	# server (that can host the loaded VM) with the least free resources
	func findBestFit
		nServerIndex = 0
		for x = 1 to len(aServers)
			loadServerData(x)
			if checkVMBind2Server()
				if nServerIndex = 0
					nServerIndex = x
				but compareServers(x, nServerIndex) < 0
					nServerIndex = x
				ok
			ok
		next
		return nServerIndex

	# server (that can host the loaded VM) with the most free resources
	# nSkip : a server index that must be ignored (0 = none)
	func findWorstFit
		return findWorstFitExcept(0)

	func findWorstFitExcept nSkip
		nServerIndex = 0
		for x = 1 to len(aServers)
			if x = nSkip
				loop
			ok
			loadServerData(x)
			if checkVMBind2Server()
				if nServerIndex = 0
					nServerIndex = x
				but compareServers(x, nServerIndex) > 0
					nServerIndex = x
				ok
			ok
		next
		return nServerIndex

	# the second worst fit
	func findAlmostWorstFit
		nWorst = findWorstFit()
		nServerIndex = findWorstFitExcept(nWorst)
		if nServerIndex = 0
			nServerIndex = nWorst
		ok
		return nServerIndex
