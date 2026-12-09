# Main window of the program

# the main window is global: message boxes, file dialogs and the UI helpers use it as the parent
oMainWindow = NULL

class CloudApp

	aServers = []
	aSLA = []
	aVM = []

	oWin
	oStatus
	oGridServers
	oGridSLA
	oGridVM
	oListAlgorithm
	oListConsolidation
	oLblDate
	oLblClock
	oTimer
	oTileServers
	oTileUsers
	oTileVMs
	oTileCPU
	aButtons = []     # [method name, button] (used by the tests)
	lModified = false      # the data has unsaved changes
	cCurrentFile = ""      # the database file used by the last Save / Restore
	oCloseFilter
	lEnforceSLA = true     # the requests must respect the maximums of their users
	oActionSLA
	oActionUndo
	oActionRedo
	aUndo = []             # [state before a change, label of the change]
	aRedo = []
	cState = ""            # the current state of the three tables (see takeSnapshot)
	cSavedState = ""       # the state when the data was last saved / restored

	# ------------------------------------------------------------------ UI
	func showWindow
		if isObject(oWin)
			if oWin.isVisible()
				return 0
			ok
		ok

		oWin = new qMainWindow()
		oMainWindow = oWin
		oWin.setWindowTitle("Resource Allocation for Cloud Applications")
		oWin.setWindowIcon(RA_AppIcon())
		RA_Theme(oWin)
		oWin.resize(1360, 820)
		# closing the window asks about the unsaved changes
		oCloseFilter = new qAllEvents(oWin)
		oCloseFilter.setCloseEvent("oCloudApp.onCloseRequest()")
		oWin.installEventFilter(oCloseFilter)

		buildMenu()
		oStatus = new qStatusBar(oWin)
		oStatus.showMessage("Ready", 0)
		oWin.setStatusBar(oStatus)

		oRoot = new qWidget()
		oRoot.setObjectName("root")
		oRootLay = new qVBoxLayout()
		oRootLay.setContentsMargins(0, 0, 0, 0)
		oRootLay.setSpacing(0)
		oRoot.setLayout(oRootLay)
		oRootLay.addWidget(buildHeader())
		oBody = buildBody()
		oRootLay.addWidget(oBody)
		oRootLay.setStretchFactor(oBody, 1)
		oWin.setCentralWidget(oRoot)

		updateClock()
		oTimer = new qTimer(oWin)
		oTimer.setInterval(1000)
		oTimer.setTimeoutEvent("oCloudApp.updateClock()")
		oTimer.start()

		resetHistory()
		oWin.showMaximized()
		return 0

	func buildMenu
		oMenuBar = new qMenuBar(oWin)
		oMenuFile = oMenuBar.addMenu("File")
		addMenuAction(oMenuFile, "Save data to database file...", "oCloudApp.saveToDatabase()")
		addMenuAction(oMenuFile, "Restore data from database file...", "oCloudApp.restoreFromDatabase()")
		oMenuFile.addSeparator()
		addMenuAction(oMenuFile, "Exit", "oCloudApp.closeWindow()")
		oMenuEdit = oMenuBar.addMenu("Edit")
		oActionUndo = new qAction(oWin)
		oActionUndo.setText("Undo")
		oActionUndo.setShortcut(new qKeySequence("Ctrl+Z"))
		oActionUndo.setClickEvent("oCloudApp.undo()")
		oActionUndo.setEnabled(false)
		oMenuEdit.addAction(oActionUndo)
		oActionRedo = new qAction(oWin)
		oActionRedo.setText("Redo")
		oActionRedo.setShortcut(new qKeySequence("Ctrl+Y"))
		oActionRedo.setClickEvent("oCloudApp.redo()")
		oActionRedo.setEnabled(false)
		oMenuEdit.addAction(oActionRedo)
		oMenuOptions = oMenuBar.addMenu("Options")
		oActionSLA = new qAction(oWin)
		oActionSLA.setText("Enforce SLA limits")
		oActionSLA.setCheckable(true)
		oActionSLA.setChecked(lEnforceSLA)
		oActionSLA.setClickEvent("oCloudApp.toggleSLA()")
		oMenuOptions.addAction(oActionSLA)
		oMenuHelp = oMenuBar.addMenu("Help")
		addMenuAction(oMenuHelp, "About", "oCloudApp.about()")
		oWin.setMenuBar(oMenuBar)

	func addMenuAction oMenu, cText, cEvent
		oAction = new qAction(oWin)
		oAction.setText(cText)
		oAction.setClickEvent(cEvent)
		oMenu.addAction(oAction)

	# dark gradient band : logo, title and the date / clock
	func buildHeader
		oHeader = new qWidget()
		oHeader.setObjectName("header")
		oHeader.setFixedHeight(84)
		oLay = new qHBoxLayout()
		oLay.setContentsMargins(28, 0, 28, 0)
		oLay.setSpacing(24)
		oHeader.setLayout(oLay)

		oLogo = new qLabel(oWin)
		oLogo.setPixmap(RA_LogoPixmap(52))
		oLay.addWidget(oLogo)

		oTexts = new qVBoxLayout()
		oTexts.setSpacing(0)
		oTexts.addWidget(RA_Label("Resource Allocation for Cloud Applications", "appTitle"))
		oTexts.addWidget(RA_Label("Virtual machine placement and server consolidation", "appSub"))
		oLay.addLayout(oTexts)
		oLay.addStretch(1)

		# statistics
		oTileServers = RA_HeaderStat("Physical servers")
		oTileUsers = RA_HeaderStat("Users")
		oTileVMs = RA_HeaderStat("VM requests")
		oTileCPU = RA_HeaderStat("CPU capacity (GHz)")
		aStats = [oTileServers, oTileUsers, oTileVMs, oTileCPU]
		for x = 1 to 4
			if x > 1
				oLine = new qFrame(oWin, 0)
				oLine.setObjectName("statSeparator")
				oLine.setFixedSize(1, 38)
				oLay.addWidget(oLine)
			ok
			oLay.addWidget(aStats[x].widget())
		next
		oLay.addSpacing(10)

		oTime = new qVBoxLayout()
		oTime.setSpacing(0)
		oLblClock = RA_Label("", "clock")
		oLblClock.setAlignment(130)
		oLblDate = RA_Label("", "date")
		oLblDate.setAlignment(130)
		oTime.addWidget(oLblClock)
		oTime.addWidget(oLblDate)
		oLay.addLayout(oTime)
		return oHeader

	func buildBody
		oBody = new qWidget()
		oBodyLay = new qVBoxLayout()
		oBodyLay.setContentsMargins(24, 18, 24, 12)
		oBodyLay.setSpacing(16)
		oBody.setLayout(oBodyLay)

		# data on the left, allocation controls on the right
		oMainHost = new qWidget()
		oMainLay = new qHBoxLayout()
		oMainLay.setContentsMargins(0, 0, 0, 0)
		oMainLay.setSpacing(16)
		oMainHost.setLayout(oMainLay)
		oLeft = buildDataPanel()
		oRight = buildRunPanel()
		oMainLay.addWidget(oLeft)
		oMainLay.setStretchFactor(oLeft, 1)
		oMainLay.addWidget(oRight)
		oBodyLay.addWidget(oMainHost)
		oBodyLay.setStretchFactor(oMainHost, 1)
		return oBody

	# the three grids, each one inside a card
	func buildDataPanel
		oHost = new qWidget()
		oLay = new qVBoxLayout()
		oLay.setContentsMargins(0, 0, 0, 0)
		oLay.setSpacing(16)
		oHost.setLayout(oLay)

		oCard1 = new Card("Physical servers", "CPU in GHz - memory and storage in GB - bandwidth in MBps")
		oCard1.addButton(newButton("+ Add Server", "primary", "addServer"))
		oCard1.addButton(newButton("Delete", "danger", "deleteServer"))
		oGridServers = new GridWidget(
			["ID", "CPU (GHz)", "Memory (GB)", "Storage (GB)", "Bandwidth (MBps)", "VM Counter"], 0)
		oCard1.addBody(oGridServers.widget())

		oCard2 = new Card("Users", "Service level agreements : the maximum resources of every user")
		oCard2.addButton(newButton("+ Add User", "primary", "addSLA"))
		oCard2.addButton(newButton("Delete", "danger", "deleteSLA"))
		oGridSLA = new GridWidget(
			["ID", "User Name", "Max. VMs", "Max. CPU (GHz)", "Max. Memory (GB)", "Max. Storage (GB)",
			 "Max. Bandwidth (MBps)", "Max. Hours"], 0)
		oCard2.addBody(oGridSLA.widget())

		oCard3 = new Card("Virtual machines", "Select the user in the Users table before creating a VM")
		oCard3.addButton(newButton("+ Create VM", "primary", "createVM"))
		oCard3.addButton(newButton("Update VM", "", "updateVM"))
		oCard3.addButton(newButton("VM Usage", "", "vmUsage"))
		oBtnTime = newButton("Time Spent", "", "timeSpent")
		oBtnTime.setToolTip("Adds a Time spent row : time passes at this point of the list." + nl +
			"Edit the text, for example  Time spent (90) Mins  -  the unit is Secs, Mins, Hours or Days." + nl +
			"A VM is released when its running time (since its Create Request) reaches the Max Hours of its user," + nl +
			"so the requests after that point can use the freed server. Update and Usage requests of a released VM are ignored.")
		oCard3.addButton(oBtnTime)
		oCard3.addButton(newButton("Delete", "danger", "deleteVM"))
		oGridVM = new GridWidget(
			["ID", "Server ID", "User ID", "CPU (GHz)", "Memory (GB)", "Storage (GB)", "Bandwidth (MBps)",
			 "Description"], 8)
		oCard3.addBody(oGridVM.widget())

		oGridServers.setRules(aRulesServers, "Servers", "oCloudApp.cellChanged(1)", true)
		oGridSLA.setRules(aRulesSLA, "Users", "oCloudApp.cellChanged(2)", true)
		oGridVM.setRules(aRulesVM, "Virtual machines", "oCloudApp.cellChanged(3)", false)

		oLay.addWidget(oCard1.widget())
		oLay.addWidget(oCard2.widget())
		oLay.addWidget(oCard3.widget())
		oLay.setStretchFactor(oCard1.widget(), 2)
		oLay.setStretchFactor(oCard2.widget(), 2)
		oLay.setStretchFactor(oCard3.widget(), 3)
		return oHost

	# algorithm / consolidation lists, the run buttons and the database buttons
	func buildRunPanel
		oHost = new qWidget()
		oHost.setFixedWidth(400)
		oLay = new qVBoxLayout()
		oLay.setContentsMargins(0, 0, 0, 0)
		oLay.setSpacing(16)
		oHost.setLayout(oLay)

		oRun = new Card("Resource allocation", "Choose an algorithm and a consolidation policy")
		oBox = new qVBoxLayout()
		oBox.setSpacing(6)

		oBox.addWidget(RA_Label("ALGORITHM", "fieldLabel"))
		oListAlgorithm = newList(["Linear Programming", "First-fit decreasing (FFD)",
			"Best-fit decreasing (BFD)", "Worst-fit decreasing (WFD)",
			"Almost worst-fit decreasing (AWFD)"], 216)
		oBox.addWidget(oListAlgorithm)
		oBox.addSpacing(6)

		oBox.addWidget(RA_Label("CONSOLIDATION", "fieldLabel"))
		oListConsolidation = newList(["Static consolidation", "Dynamic consolidation",
			"Dynamic consolidation with migration control"], 132)
		oBox.addWidget(oListConsolidation)
		oBox.addSpacing(10)

		oBtnRun = newButton("Run Algorithm", "primary", "runAlgorithm")
		oBtnRun.setMinimumHeight(40)
		oBtnAll = newButton("All Results", "", "allResults")
		oBtnAll.setMinimumHeight(40)
		oBox.addWidget(oBtnRun)
		oBox.addWidget(oBtnAll)
		oRun.addLayoutBody(oBox)

		oData = new Card("Database file", "Keep the servers, users and VMs in a .dbf file")
		oBox2 = new qVBoxLayout()
		oBox2.setSpacing(8)
		oBtnSave = newButton("Save data to database file", "", "saveToDatabase")
		oBtnRestore = newButton("Restore data from database file", "", "restoreFromDatabase")
		oBtnSave.setMinimumHeight(38)
		oBtnRestore.setMinimumHeight(38)
		oBox2.addWidget(oBtnSave)
		oBox2.addWidget(oBtnRestore)
		oData.addLayoutBody(oBox2)

		oLay.addWidget(oRun.widget())
		oLay.addWidget(oData.widget())
		oLay.addStretch(1)
		return oHost

	func newList aItems, nHeight
		oList = new qListWidget(oWin)
		for cItem in aItems
			oList.addItem(cItem)
		next
		oList.setCurrentRow(0, 3)
		oList.setFixedHeight(nHeight)
		oList.setWordWrap(true)
		return oList

	# the event calls the method named cMethod of the global object oCloudApp
	func newButton cText, cName, cMethod
		oButton = RA_Button(cText, cName, "oCloudApp." + cMethod + "()")
		oButton.setMinimumHeight(34)
		aButtons + [cMethod, oButton]
		return oButton

	func showStatus cMessage
		if isObject(oStatus)
			oStatus.showMessage(cMessage, 5000)
		ok
		refreshStats()

	func closeWindow
		oWin.close()
		return 0

	func about
		RA_Msg("Resource Allocation for Cloud Applications" + nl +
			   "Places virtual machines on physical servers and compares the" + nl +
			   "LP, FFD, BFD, WFD and AWFD algorithms with three consolidation policies." + nl + nl +
			   "Time spent rows make time pass : a VM is released when it reaches the" + nl +
			   "Max Hours of its user.", "About")
		return 0

	func updateClock
		oLblDate.setText(date())
		oLblClock.setText(time())
		refreshStats()
		return 0

	# the numbers of the tiles at the top of the window
	func refreshStats
		if not isObject(oGridServers)
			return 0
		ok
		oTileServers.setValue("" + oGridServers.itemCount())
		oTileUsers.setValue("" + oGridSLA.itemCount())
		oTileVMs.setValue("" + oGridVM.itemCount())
		nCPU = 0
		for x = 1 to oGridServers.itemCount()
			nCPU += RA_Val(oGridServers.cell(x, 2))
		next
		if nCPU = floor(nCPU)
			oTileCPU.setValue("" + floor(nCPU))
		else
			oTileCPU.setValue("" + nCPU)
		ok
		return 0

	# ---------------------------------------------------------- validation
	# a cell was edited by the user (1 = servers, 2 = users, 3 = virtual machines)
	func cellChanged nGrid
		lAccepted = false
		switch nGrid
		on 1
			lAccepted = oGridServers.cellChanged()
		on 2
			cOld = oldValue(2)
			lAccepted = oGridSLA.cellChanged()
			if lAccepted
				lAccepted = slaCheckEdit(2, cOld)
			ok
		on 3
			cOld = oldValue(3)
			lAccepted = oGridVM.cellChanged()
			if lAccepted
				lAccepted = slaCheckEdit(3, cOld)
			ok
		off
		if lAccepted
			markModifiedAs("edit")
		ok
		return 0

	# the grids are used by number (1 = servers, 2 = users, 3 = virtual machines) :
	# a grid object must not be passed to a function (Ring copies it)
	func gridRow nGrid
		switch nGrid
		on 2
			return oGridSLA.oTable.currentRow() + 1
		on 3
			return oGridVM.oTable.currentRow() + 1
		off
		return 0

	func gridCol nGrid
		switch nGrid
		on 2
			return oGridSLA.oTable.currentColumn() + 1
		on 3
			return oGridVM.oTable.currentColumn() + 1
		off
		return 0

	func gridCached nGrid, nRow, nCol
		switch nGrid
		on 2
			if nRow >= 1 and nCol >= 1 and nRow <= len(oGridSLA.aCache) and nCol <= len(oGridSLA.aRules)
				return oGridSLA.aCache[nRow][nCol]
			ok
		on 3
			if nRow >= 1 and nCol >= 1 and nRow <= len(oGridVM.aCache) and nCol <= len(oGridVM.aRules)
				return oGridVM.aCache[nRow][nCol]
			ok
		off
		return ""

	func gridRestore nGrid, nRow, nCol, cText
		switch nGrid
		on 2
			oGridSLA.restoreCell(nRow, nCol, cText)
		on 3
			oGridVM.restoreCell(nRow, nCol, cText)
		off
		return 0

	# the last valid value of the cell that the user is editing
	func oldValue nGrid
		return gridCached(nGrid, gridRow(nGrid), gridCol(nGrid))

	# SLA check of an edit that was accepted by the basic validation : an edit that makes the
	# data break the SLA (a bigger request, another user, a lower maximum ...) is refused
	# and the old value is restored. Returns true when the edit is kept.
	func slaCheckEdit nGrid, cOld
		if not lEnforceSLA
			return true
		ok
		nRow = gridRow(nGrid)
		nCol = gridCol(nGrid)
		cNew = gridCached(nGrid, nRow, nCol)
		if cNew = cOld
			return true
		ok
		uI2Class()
		aAfter = RA_SlaProblems(aSLA, aVM)
		if nGrid = 2
			aSLA[nRow][nCol] = cOld
		else
			aVM[nRow][nCol] = cOld
		ok
		aBefore = RA_SlaProblems(aSLA, aVM)
		aNew = []
		for cProblem in aAfter
			if find(aBefore, cProblem) = 0
				aNew + cProblem
			ok
		next
		if len(aNew) = 0
			return true
		ok
		gridRestore(nGrid, nRow, nCol, cOld)
		cText = "This change breaks the SLA :" + nl + nl
		for x = 1 to min(len(aNew), 4)
			cText += "- " + aNew[x] + nl
		next
		cText += nl + "The old value is kept." + nl + "(Options > Enforce SLA limits switches this check off)"
		RA_Msg(cText, "Sorry - SLA limit")
		return false

	# ------------------------------------------------------ unsaved changes
	func markModified
		return markModifiedAs("change")

	# a change was made by the user : the state before it can be restored by Undo
	func markModifiedAs cLabel
		lModified = true
		cNow = takeSnapshot()
		if cNow != cState
			aUndo + [cState, cLabel]
			if len(aUndo) > 100
				del(aUndo, 1)
			ok
			aRedo = []
			cState = cNow
		ok
		refreshUndoMenu()
		updateTitle()
		return 0

	# ------------------------------------------------------------ undo / redo
	# the three tables as one text : cells are separated by char(1), rows by char(2), tables by char(3)
	func takeSnapshot
		cText = ""
		for nGrid = 1 to 3
			if nGrid > 1
				cText += char(3)
			ok
			nRows = gridItemCount(nGrid)
			for nRow = 1 to nRows
				if nRow > 1
					cText += char(2)
				ok
				cText += gridItemText(nGrid, nRow)
			next
		next
		return cText

	func gridItemCount nGrid
		switch nGrid
		on 1
			return oGridServers.itemCount()
		on 2
			return oGridSLA.itemCount()
		on 3
			return oGridVM.itemCount()
		off
		return 0

	# the cells of a row joined by char(1)
	func gridItemText nGrid, nRow
		switch nGrid
		on 1
			aRow = oGridServers.item(nRow)
		on 2
			aRow = oGridSLA.item(nRow)
		on 3
			aRow = oGridVM.item(nRow)
		off
		cText = ""
		for x = 1 to len(aRow)
			if x > 1
				cText += char(1)
			ok
			cText += aRow[x]
		next
		return cText

	func gridAddRow nGrid, aRow
		switch nGrid
		on 1
			oGridServers.addItem(aRow)
		on 2
			oGridSLA.addItem(aRow)
		on 3
			oGridVM.addItem(aRow)
		off
		return 0

	func gridClear nGrid
		switch nGrid
		on 1
			oGridServers.deleteAllItems()
		on 2
			oGridSLA.deleteAllItems()
		on 3
			oGridVM.deleteAllItems()
		off
		return 0

	# puts the tables back in the state of a snapshot
	func applySnapshot cSnapshot
		aTables = RA_Split(cSnapshot, char(3))
		for nGrid = 1 to 3
			gridClear(nGrid)
			if nGrid <= len(aTables) and aTables[nGrid] != ""
				for cRow in RA_Split(aTables[nGrid], char(2))
					gridAddRow(nGrid, RA_Split(cRow, char(1)))
				next
			ok
		next
		return 0

	# new data : there is nothing to undo
	func resetHistory
		aUndo = []
		aRedo = []
		cState = takeSnapshot()
		cSavedState = cState
		refreshUndoMenu()
		return 0

	func undo
		if len(aUndo) = 0
			return 0
		ok
		aStep = aUndo[len(aUndo)]
		del(aUndo, len(aUndo))
		aRedo + [cState, aStep[2]]
		cState = aStep[1]
		applySnapshot(cState)
		lModified = (cState != cSavedState)
		refreshUndoMenu()
		updateTitle()
		showStatus("Undone : " + aStep[2])
		return 0

	func redo
		if len(aRedo) = 0
			return 0
		ok
		aStep = aRedo[len(aRedo)]
		del(aRedo, len(aRedo))
		aUndo + [cState, aStep[2]]
		cState = aStep[1]
		applySnapshot(cState)
		lModified = (cState != cSavedState)
		refreshUndoMenu()
		updateTitle()
		showStatus("Redone : " + aStep[2])
		return 0

	func refreshUndoMenu
		if not isObject(oActionUndo)
			return 0
		ok
		if len(aUndo) > 0
			oActionUndo.setText("Undo " + aUndo[len(aUndo)][2])
			oActionUndo.setEnabled(true)
		else
			oActionUndo.setText("Undo")
			oActionUndo.setEnabled(false)
		ok
		if len(aRedo) > 0
			oActionRedo.setText("Redo " + aRedo[len(aRedo)][2])
			oActionRedo.setEnabled(true)
		else
			oActionRedo.setText("Redo")
			oActionRedo.setEnabled(false)
		ok
		return 0

	func updateTitle
		cTitle = "Resource Allocation for Cloud Applications"
		if cCurrentFile != ""
			cName = cCurrentFile
			for x = len(cCurrentFile) to 1 step -1
				if cCurrentFile[x] = "/" or cCurrentFile[x] = "\"
					cName = substr(cCurrentFile, x + 1)
					exit
				ok
			next
			cTitle = cName + " - " + cTitle
		ok
		if lModified
			cTitle = "* " + cTitle
		ok
		if isObject(oWin)
			oWin.setWindowTitle(cTitle)
		ok
		return 0

	# true when the program can go on : there is nothing to save, the changes were saved
	# or the user chose to discard them
	func confirmDiscard cAction
		if not lModified
			return true
		ok
		cAnswer = RA_Ask3("The data has unsaved changes." + nl + nl + "Do you want to save them before " +
						  cAction + " ?", "Unsaved changes")
		switch cAnswer
		on "save"
			return saveToDatabase()
		on "discard"
			return true
		off
		return false

	# Options > Enforce SLA limits
	func toggleSLA
		lEnforceSLA = oActionSLA.isChecked()
		if lEnforceSLA
			showStatus("SLA limits are enforced : the requests must respect the maximums of their users")
		else
			showStatus("SLA limits are NOT enforced")
		ok
		return 0

	# the maximum of a user (nIndex 1..4 = CPU, memory, storage, bandwidth), -1 when unknown
	func userMax cUser, nIndex
		for x = 1 to oGridSLA.itemCount()
			if oGridSLA.cell(x, 2) = cUser
				return RA_Val(oGridSLA.cell(x, 3 + nIndex))
			ok
		next
		return -1

	# default resources of a new request : the usual values, reduced to the maximums of the user
	func defaultResources cUser
		aResources = [2.4, 4, 20, 100]
		for x = 1 to 4
			nMax = userMax(cUser, x)
			if lEnforceSLA and nMax > 0 and nMax < aResources[x]
				aResources[x] = nMax
			ok
			aResources[x] = RA_CleanNumber(aResources[x])
		next
		return aResources

	# the user closes the main window
	func onCloseRequest
		if confirmDiscard("closing the program")
			oCloseFilter.accept()
		else
			oCloseFilter.ignore()
		ok
		return 0

	# checks all the data before it is used by an algorithm
	# returns true when the data is valid, otherwise shows the problems
	func validateAll
		aProblems = []
		if oGridServers.itemCount() = 0
			aProblems + "There are no servers (add at least one server)"
		ok
		if oGridSLA.itemCount() = 0
			aProblems + "There are no users (add at least one user)"
		ok
		hasRequest = false
		for x = 1 to oGridVM.itemCount()
			if oGridVM.cell(x, 8) = "Create Request"
				hasRequest = true
			ok
		next
		if not hasRequest
			aProblems + "There is no VM creation request (use Create VM)"
		ok
		for cProblem in requestProblems()
			aProblems + cProblem
		next
		lSlaProblems = false
		if lEnforceSLA
			uI2Class()
			for cProblem in RA_SlaProblems(aSLA, aVM)
				aProblems + cProblem
				lSlaProblems = true
			next
		ok
		for aList in [oGridServers.problems(), oGridSLA.problems(), oGridVM.problems()]
			for cProblem in aList
				aProblems + cProblem
			next
		next
		if len(aProblems) = 0
			return true
		ok
		cText = "The data can't be used until these problems are fixed :" + nl + nl
		for x = 1 to min(len(aProblems), 12)
			cText += "- " + aProblems[x] + nl
		next
		if len(aProblems) > 12
			cText += "... and " + (len(aProblems) - 12) + " more" + nl
		ok
		if lSlaProblems
			cText += nl + "(Options > Enforce SLA limits switches this check off)"
		ok
		RA_Msg(cText, "Sorry - invalid data")
		return false

	# problems of the VM requests that make a solution impossible
	#  - an Update Request / VM Usage needs an earlier Create Request of the same VM
	#  - a request must fit at least one server (the servers when they are empty)
	func requestProblems
		aList = []
		nMax = oGridVM.itemCount()
		for x = 1 to nMax
			cDesc = oGridVM.cell(x, 8)
			if cDesc = "Update Request" or cDesc = "VM Usage"
				lCreated = false
				for y = 1 to x - 1
					if oGridVM.cell(y, 1) = oGridVM.cell(x, 1) and oGridVM.cell(y, 8) = "Create Request"
						lCreated = true
					ok
				next
				if not lCreated
					aList + ("Virtual machines - row " + x + " : " + cDesc + " of VM " + oGridVM.cell(x, 1) +
							 " has no earlier Create Request")
				ok
			ok
			if cDesc = "Create Request" or cDesc = "Update Request"
				lFits = false
				for s = 1 to oGridServers.itemCount()
					if RA_Val(oGridVM.cell(x, 4)) <= RA_Val(oGridServers.cell(s, 2)) and
					   RA_Val(oGridVM.cell(x, 5)) <= RA_Val(oGridServers.cell(s, 3)) and
					   RA_Val(oGridVM.cell(x, 6)) <= RA_Val(oGridServers.cell(s, 4)) and
					   RA_Val(oGridVM.cell(x, 7)) <= RA_Val(oGridServers.cell(s, 5))
						lFits = true
					ok
				next
				if not lFits and oGridServers.itemCount() > 0
					aList + ("Virtual machines - row " + x + " : VM " + oGridVM.cell(x, 1) +
							 " needs more resources than any server has")
				ok
			ok
		next
		return aList

	# ------------------------------------------------------------- servers
	# next ID = the biggest ID used (or the number of rows) + 1
	func nextID oGrid
		nMax = oGrid.itemCount()
		nNewMax = nMax
		for x = 1 to nMax
			nNewValue = RA_Val(oGrid.cell(x, 1))
			if nNewValue > nNewMax
				nNewMax = nNewValue
			ok
		next
		nNewMax = nNewMax + 1
		return trim("" + nNewMax)

	func addServer
		cMax = nextID(oGridServers)
		oGridServers.addItem([cMax, "2.4", "4", "120", "100", "0"])
		markModifiedAs("add server")
		showStatus("Server " + cMax + " added")
		return 0

	func deleteServer
		nValue = oGridServers.value()
		if nValue > 0
			cServerID = oGridServers.cell(nValue, 1)
			oGridServers.deleteItem(nValue)
			# the VM rows that point to this server are free again
			for x = 1 to oGridVM.itemCount()
				if oGridVM.cell(x, 2) = cServerID
					oGridVM.restoreCell(x, 2, "Not-Determined")
				ok
			next
			markModifiedAs("delete server")
			showStatus("Server deleted")
		else
			RA_Msg("No server is selected to be deleted ", "Sorry ")
		ok
		return 0

	# ----------------------------------------------------------------- SLA
	func addSLA
		cMax = nextID(oGridSLA)
		oGridSLA.addItem([cMax, "Test", "10", "2.4", "4", "50", "100", "240"])
		markModifiedAs("add user")
		showStatus("User " + cMax + " added")
		return 0

	func deleteSLA
		nValue = oGridSLA.value()
		if nValue > 0
			cUserName = oGridSLA.cell(nValue, 2)
			# the requests of the user can't stay without it
			nRequests = 0
			aIDs = []
			for x = 1 to oGridVM.itemCount()
				if oGridVM.cell(x, 3) = cUserName
					nRequests++
					if find(aIDs, oGridVM.cell(x, 1)) = 0
						aIDs + oGridVM.cell(x, 1)
					ok
				ok
			next
			if nRequests > 0
				if not RA_AskYesNo("The user " + cUserName + " owns " + len(aIDs) + " virtual machine(s) with " +
						nRequests + " request(s)." + nl + nl +
						"Delete the user together with these requests ?", "Delete user")
					return 0
				ok
				for x = oGridVM.itemCount() to 1 step -1
					if oGridVM.cell(x, 3) = cUserName
						oGridVM.deleteItem(x)
					ok
				next
			ok
			oGridSLA.deleteItem(nValue)
			markModifiedAs("delete user")
			if nRequests > 0
				showStatus("User " + cUserName + " deleted with " + nRequests + " request(s)")
			else
				showStatus("User " + cUserName + " deleted")
			ok
		else
			RA_Msg("No SLA is selected to be deleted ", "Sorry ")
		ok
		return 0

	# ------------------------------------------------------ virtual machines
	func createVM
		nValue = oGridSLA.value()
		if nValue = 0
			RA_Msg("You must select the user first ", "Sorry ")
			return 0
		ok
		cUserName = oGridSLA.cell(nValue, 2)
		cMax = nextID(oGridVM)
		aRes = defaultResources(cUserName)
		oGridVM.addItem([cMax, "Not-Determined", cUserName, aRes[1], aRes[2], aRes[3], aRes[4], "Create Request"])
		markModifiedAs("create VM")
		showStatus("VM " + cMax + " created for " + cUserName)
		return 0

	func deleteVM
		nValue = oGridVM.value()
		if nValue > 0
			oGridVM.deleteItem(nValue)
			markModifiedAs("delete request")
			showStatus("Request deleted")
		else
			RA_Msg("No request is selected to be deleted ", "Sorry ")
		ok
		return 0

	# add a new request (same VM ID) for the selected VM
	func addVMRequest cDescription, cNoSelectionMsg
		nValue = oGridVM.value()
		if nValue > 0
			cID = oGridVM.cell(nValue, 1)
			cUserName = oGridVM.cell(nValue, 3)
			# the new request starts from the resources of the selected request
			aResources = defaultResources(cUserName)
			if RA_IsNumber(oGridVM.cell(nValue, 4))
				for x = 1 to 4
					aResources[x] = oGridVM.cell(nValue, 3 + x)
				next
			ok
			oGridVM.addItem([cID, "Not-Determined", cUserName, aResources[1], aResources[2], aResources[3],
							 aResources[4], cDescription])
			markModifiedAs(lower(cDescription))
			showStatus(cDescription + " added for VM " + cID)
		else
			RA_Msg(cNoSelectionMsg, "Sorry ")
		ok
		return 0

	func updateVM
		return addVMRequest("Update Request", "No request is selected to be updated ")

	func vmUsage
		return addVMRequest("VM Usage", "No VM request is selected to be used ")

	func timeSpent
		oGridVM.addItem(["---", "---", "---", "---", "---", "---", "---", "Time spent (1) Mins"])
		markModifiedAs("add time spent")
		showStatus("Time spent row added - edit its text, for example Time spent (2) Hours")
		return 0

	# --------------------------------------------------------- database file
	# The data is stored with DBFLib in one DBF table :
	#   RecType N(3)  (1 = server, 2 = user, 3 = VM request)  +  F1..F12 C(50)
	func saveGridToDbf oDbf, nRecType, oGrid
		nMax = oGrid.itemCount()
		for x = 1 to nMax
			aRow = oGrid.item(x)
			oDbf.append()
			oDbf.replace("RecType", nRecType)
			for nField = 1 to len(aRow)
				oDbf.replace("F" + nField, aRow[nField])
			next
		next

	func saveToDatabase
		# the dialog proposes the file that was last saved or restored
		cSuggested = ""
		if cCurrentFile != ""
			RA_RememberFolder(cCurrentFile)
			cSuggested = substr(cCurrentFile, len(RA_StartFolder()) + 2)
		ok
		cFile = RA_GetSaveFile("Save data to database file", "Database (*.dbf)", cSuggested)
		if cFile = ""
			return false
		ok
		return saveToFile(cFile)

	func saveToFile cFile
		if not (lower(right(cFile, 4)) = ".dbf")
			cFile += ".dbf"
		ok
		aStructure = [ ["RecType", "N", 3, 0] ]
		for x = 1 to 12
			aStructure + ["F" + x, "C", 50, 0]
		next
		oDbf = new DBFFile
		try
			oDbf.create(cFile, aStructure)
			saveGridToDbf(oDbf, 1, oGridServers)
			saveGridToDbf(oDbf, 2, oGridSLA)
			saveGridToDbf(oDbf, 3, oGridVM)
			oDbf.close()
		catch
			RA_Msg("Can't write the file " + cFile + nl + cCatchError, "Error")
			return false
		done
		lModified = false
		cCurrentFile = cFile
		cState = takeSnapshot()
		cSavedState = cState
		updateTitle()
		showStatus("Data saved to " + cFile)
		return true

	func restoreFromDatabase
		if not confirmDiscard("restoring another file")
			return 0
		ok
		cFile = RA_GetOpenFile("Restore data from database file", "Database (*.dbf)")
		if cFile = ""
			return 0
		ok
		return restoreFromFile(cFile)

	func restoreFromFile cFile
		if not fexists(cFile)
			return 0
		ok
		oDbf = new DBFFile
		try
			oDbf.open(cFile)
		catch
			RA_Msg("Can't read the file " + cFile + nl + cCatchError, "Error")
			return 0
		done
		if oDbf.findFieldIndex("RecType") = 0 or oDbf.findFieldIndex("F1") = 0
			oDbf.close()
			RA_Msg("The file " + cFile + " is not a valid program data file", "Error")
			return 0
		ok
		oGridServers.deleteAllItems()
		oGridSLA.deleteAllItems()
		oGridVM.deleteAllItems()
		while not oDbf.isEof()
			if not oDbf.isDeleted()
				aValues = []
				for x = 1 to 8
					if oDbf.findFieldIndex("F" + x) != 0
						aValues + trim(oDbf.fieldGet("F" + x))
					else
						aValues + ""
					ok
				next
				switch RA_Val(oDbf.fieldGet("RecType"))
				on 1
					aServer = []
					for x = 1 to 6
						aServer + aValues[x]
					next
					oGridServers.addItem(aServer)
				on 2
					oGridSLA.addItem(aValues)
				on 3
					oGridVM.addItem(aValues)
				off
			ok
			oDbf.skip(1)
		end
		oDbf.close()
		lModified = false
		cCurrentFile = cFile
		resetHistory()
		updateTitle()
		showStatus("Data restored from " + cFile)
		return 0

	# ------------------------------------------------------------ algorithms
	# copy the grids content to the lists used by the algorithms
	func uI2Class
		aServers = []
		aSLA = []
		aVM = []
		for x = 1 to oGridServers.itemCount()
			aServers + oGridServers.item(x)
		next
		for x = 1 to oGridSLA.itemCount()
			aSLA + oGridSLA.item(x)
		next
		for x = 1 to oGridVM.itemCount()
			aVM + oGridVM.item(x)
		next
		return 0

	func runAlgorithm
		if not validateAll()
			return 0
		ok
		nAlgorithm = oListAlgorithm.currentRow() + 1
		nConsolidation = oListConsolidation.currentRow() + 1
		uI2Class()
		switch nAlgorithm
		on 1
			startAlgorithm(oLP, nConsolidation)
		on 2
			startAlgorithm(oFFD, nConsolidation)
		on 3
			startAlgorithm(oBFD, nConsolidation)
		on 4
			startAlgorithm(oWFD, nConsolidation)
		on 5
			startAlgorithm(oAWFD, nConsolidation)
		off
		return 0

	func startAlgorithm oAlg, nConsolidation
		oAlg.aServers = aServers
		oAlg.aSLA = aSLA
		oAlg.aVM = aVM
		oAlg.nConsolidation = nConsolidation
		oAlg.showWindow()
		return 0

	func allResults
		if not validateAll()
			return 0
		ok
		oAll.showWindow()
		return 0
