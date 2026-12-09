# Common code of the allocation algorithms: results window + the Process() method.
# The only difference between the algorithms is how the physical server is chosen for a VM.
# That choice is isolated here in candidateServers(), which every algorithm overrides:
#
#   LP    -> every server that can host the VM (all the solutions are explored)
#   FFD   -> the first server that can host the VM
#   BFD   -> the best fit  (least free resources)
#   WFD   -> the worst fit (most free resources)
#   AWFD  -> the almost worst fit (second worst)
#
# consolidation modes: 1 = static, 2 = dynamic, 3 = dynamic with migration control

# true while the All Results window runs the algorithms (the window stays responsive)
lAllResultsBusy = false

class AlgorithmWindow from RABaseClass

	# --- settings overridden by the algorithms ---
	cObjectName = ""          # name of the global variable holding the object (used by events)
	cWindowTitle = ""

	nConsolidation = 0

	aModeNames = ["No consolidation", "Static consolidation", "Dynamic consolidation",
				  "Dynamic consolidation with migration control"]

	oWin
	oEdit
	oChipSolutions
	oChipServers
	oChipMigrations

	# ---------------------------------------------------------------- window
	func modeName
		return aModeNames[nConsolidation + 1]

	func showWindow
		if isObject(oWin)
			if oWin.isVisible()
				oWin.raise()
				oWin.activateWindow()
				return 0
			ok
		ok
		oWin = new qWidget()
		oWin.setObjectName("window")
		oWin.setWindowTitle(cWindowTitle)
		oWin.setWindowIcon(RA_AppIcon())
		RA_Theme(oWin)
		oWin.resize(940, 700)
		oLay = new qVBoxLayout()
		oLay.setContentsMargins(0, 0, 0, 0)
		oLay.setSpacing(0)
		oWin.setLayout(oLay)

		# header band
		oHeader = new qWidget()
		oHeader.setObjectName("header")
		oHeader.setFixedHeight(78)
		oHeadLay = new qVBoxLayout()
		oHeadLay.setContentsMargins(26, 0, 26, 0)
		oHeadLay.setSpacing(0)
		oHeader.setLayout(oHeadLay)
		oHeadLay.addStretch(1)
		oHeadLay.addWidget(RA_Label(cWindowTitle, "appTitle"))
		oHeadLay.addWidget(RA_Label(modeName(), "appSub"))
		oHeadLay.addStretch(1)
		oLay.addWidget(oHeader)

		# body : chips, report and the close button
		oBody = new qWidget()
		oBodyLay = new qVBoxLayout()
		oBodyLay.setContentsMargins(22, 18, 22, 18)
		oBodyLay.setSpacing(14)
		oBody.setLayout(oBodyLay)

		oChipSolutions = RA_Tile("tileBlue", "Solutions explored")
		oChipServers = RA_Tile("tileGreen", "Physical servers (best solution)")
		oChipMigrations = RA_Tile("tileAmber", "Migrations (best solution)")
		oChips = new qHBoxLayout()
		oChips.setSpacing(14)
		oChips.addWidget(oChipSolutions.widget())
		oChips.addWidget(oChipServers.widget())
		oChips.addWidget(oChipMigrations.widget())
		oBodyLay.addLayout(oChips)

		oEdit = new qTextEdit(oWin)
		oEdit.setReadOnly(true)
		oEdit.setPlainText("Calculating the solutions, please wait...")
		oBodyLay.addWidget(oEdit)
		oBodyLay.setStretchFactor(oEdit, 1)

		oFooter = new qHBoxLayout()
		oFooter.addStretch(1)
		oBtnClose = RA_Button("Close", "primary", cObjectName + ".closeWindow()")
		oBtnClose.setMinimumSize(130, 38)
		oFooter.addWidget(oBtnClose)
		oBodyLay.addLayout(oFooter)
		oLay.addWidget(oBody)
		oLay.setStretchFactor(oBody, 1)

		oWin.move(60, 50)
		oWin.show()
		if isObject(oApp)
			oApp.processEvents()
		ok
		onInitWindow()
		return 0

	func onInitWindow
		showProcess()

	func closeWindow
		oWin.close()
		return 0

	func printMsg cMessage
		cText = oEdit.toPlainText()
		if cText != ""
			cText = cText + char(13) + char(10)
		ok
		oEdit.setPlainText(cText + cMessage)
		return 0

	func tooManyMessage
		return "Too many solutions." + char(13) + char(10) + char(13) + char(10) +
			"This algorithm explores every possible placement and stopped after storing more than " +
			nMaxSolutions + " solutions, to keep the program responsive." + char(13) + char(10) +
			"Use fewer servers or VM requests, or choose the FFD, BFD, WFD or AWFD algorithm."

	func showProcess
		process()
		oEdit.setPlainText("")
		if lTooMany
			printMsg(tooManyMessage())
			oChipSolutions.setValue("> " + nMaxSolutions)
			oChipServers.setValue("-")
			oChipMigrations.setValue("-")
			return 0
		ok
		if getSolutionsCount() = 0
			printMsg("No feasible solution." + char(13) + char(10) + char(13) + char(10) +
				"At some point a VM request could not be placed : no server has enough free CPU, " +
				"memory, storage or bandwidth left for it." + char(13) + char(10) +
				"Add servers, reduce the requests, or use a different consolidation policy.")
			oChipSolutions.setValue("0")
			oChipServers.setValue("-")
			oChipMigrations.setValue("-")
			return 0
		ok
		cReport = solutionsReport()
		printMsg("Solutions Count " + getSolutionsCount())
		printMsg(cReport)
		oChipSolutions.setValue("" + getSolutionsCount())
		oChipServers.setValue("" + nRSPhysicalServers)
		oChipMigrations.setValue("" + nRSMigrations)
		return 0

	# ------------------------------------------------------------- algorithm
	# Servers (indexes) on which the currently loaded VM request will be placed,
	# one new solution is created for each of them. Default = first fit.
	func candidateServers
		for x2 = 1 to len(aServers)
			loadServerData(x2)
			if checkVMBind2Server()
				return [x2]
			ok
		next
		return []

	# place the loaded VM (VM_*) on server nServer and store the resulting solution
	func placeVMAndSave nServer
		loadServerData(nServer)
		saveState()
		vmBind2Server()
		updateServerData()
		updateVMData()
		saveSolution()
		restoreState()

	func process
		prepareData()
		if nConsolidation = 1
			prepareStaticConsolidation()
		ok
		prepareExpiry()
		startSolutions()
		nVMMax = len(aVM)
		nSolutionsStart = 1
		for x = 1 to nVMMax
			if limitReached()
				exit
			ok
			# keep the window of All Results alive while it runs all the algorithms
			if lAllResultsBusy
				oApp.processEvents()
			ok
			loadVMData(x)

			# ---------------- new VM request: bind it to a server
			if VM_Description = "Create Request"
				nSolutionsMax = len(aSolutions)
				if nSolutionsStart <= nSolutionsMax
					for x3 = nSolutionsStart to nSolutionsMax
						if limitReached()
							exit
						ok
						loadSolution(x3)
						aCandidates = candidateServers()
						for x2 in aCandidates
							placeVMAndSave(x2)
						next
					next
					nSolutionsStart = nSolutionsMax + 1
				ok
			ok

			# ---------------- time passes : the VMs that reached the Max Hours of their user are released
			if left(VM_Description, 10) = "Time spent"
				aExpired = expiringAt(x)
				nSolutionsMax = len(aSolutions)
				if len(aExpired) > 0 and nSolutionsStart <= nSolutionsMax
					for x3 = nSolutionsStart to nSolutionsMax
						if limitReached()
							exit
						ok
						loadSolution(x3)
						for cExpiredID in aExpired
							x2 = currentRequest(cExpiredID, x)
							if x2 > 0
								nPeakServers = max(nPeakServers, serversInUse())
								unBindVM(x2)
								aVM[x2][2] = "Released"
							ok
						next
						saveSolution()
					next
					nSolutionsStart = nSolutionsMax + 1
				ok
			ok

			# ---------------- dynamic consolidation: update request of an existing VM
			if nConsolidation = 2 or nConsolidation = 3
				if VM_Description = "Update Request" and not vmExpired(VM_ID, x)

					# (1) free the resources used by the old request of the same VM
					nSolutionsMax = len(aSolutions)
					aOldServerID = []
					if nSolutionsStart <= nSolutionsMax
						for x3 = nSolutionsStart to nSolutionsMax
							if limitReached()
								exit
							ok
							loadSolution(x3)
							x2 = currentRequest(VM_ID, x)
							if x2 > 0
								aOldServerID + aVM[x2][2]
								unBindVM(x2)
							ok
							saveSolution()
						next
						nSolutionsStart = nSolutionsMax + 1
					ok

					# (2) bind the updated request (count a migration when the server changes)
					nSolutionsMax = len(aSolutions)
					if nSolutionsStart <= nSolutionsMax
						for x3 = nSolutionsStart to nSolutionsMax
							if limitReached()
								exit
							ok
							loadSolution(x3)
							nOldIndex = x3 - nSolutionsStart + 1
							if nOldIndex <= len(aOldServerID)
								cOldServerID = aOldServerID[nOldIndex]
							else
								cOldServerID = ""
							ok
							aCandidates = candidateServers()
							for x2 in aCandidates
								loadServerData(x2)
								saveState()
								vmBind2Server()
								updateServerData()
								updateVMData()
								lMigCounter = false
								if not (aVM[x][2] = cOldServerID)
									nMigrations = nMigrations + 1
									lMigCounter = true
								ok
								saveSolution()
								restoreState()
								if lMigCounter = true
									nMigrations = nMigrations - 1
								ok
							next
						next
						nSolutionsStart = nSolutionsMax + 1
					ok

					# (3) consolidation: try to empty servers by migrating their VMs
					nSolutionsMax = len(aSolutions)
					if nSolutionsStart <= nSolutionsMax
						for x3 = nSolutionsStart to nSolutionsMax
							if limitReached()
								exit
							ok
							loadSolution(x3)
							saveState()
							setActiveVMRequests()
							nServersMax = len(aServers)
							for x2 = 1 to nServersMax
								if aServers[x2][6] > 0
									nMaxActiveVM = len(aActiveVM)
									lMigrationSuccess = true
									for x4 = 1 to nMaxActiveVM
										if aActiveVM[x4][2] = aServers[x2][1]
											if aActiveVM[x4][9] = true and nConsolidation = 3
												lMigrationSuccess = false
												exit
											ok
											unBindVM(aActiveVM[x4][10])
											loadVMData(aActiveVM[x4][10])
											lFound = false
											for x5 = 1 to nServersMax
												if x5 = x2 or aServers[x5][6] = 0
													loop
												ok
												loadServerData(x5)
												if checkVMBind2Server()
													vmBind2Server()
													updateServerData()
													updateVMData()
													lFound = true
													nMigrations = nMigrations + 1
													setActiveVMRequests()
													exit
												ok
											next
											if lFound = false
												lMigrationSuccess = false
												exit
											ok
										ok
									next
									if lMigrationSuccess = true
										saveState()
									else
										restoreState()
									ok
								ok
							next
							saveSolution()
						next
						nSolutionsStart = nSolutionsMax + 1
					ok
				ok
			ok
		next
		if lTooMany
			aSolutions = []
		ok
		return 0
