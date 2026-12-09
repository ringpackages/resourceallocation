# Utility helpers for the Resource Allocation program (Ring + RingQt)
# - message boxes and file dialogs
# - RA_Val        (text -> number)
# - GridWidget    (table helper: AddItem, DeleteItem, cell, Value ...)

# QMessageBox buttons and icons
QMSG_OK = 1024
QMSG_SAVE = 2048
QMSG_DISCARD = 8388608
QMSG_CANCEL = 4194304
QMSG_QUESTION = 4
QMSG_YES = 16384
QMSG_NO = 65536
QMSG_INFORMATION = 1
QMSG_WARNING = 2
QMSG_CRITICAL = 3

# the answer of RA_Ask3 is forced to this value when it is not empty (used by the tests)
cRAAutoAnswer = ""

# the folder of the last file chosen in a file dialog
cRALastFolder = ""

# Qt::AlignLeft | Qt::AlignVCenter
QT_ALIGN_LEFT_VCENTER = 129

# QHeaderView resize modes
QHDR_STRETCH = 1
QHDR_FIXED = 2

# Question with the buttons Save / Discard / Cancel : returns "save", "discard" or "cancel"
func RA_Ask3 cText, cTitle
	if cRAAutoAnswer != ""
		return cRAAutoAnswer
	ok
	oBox = new qMessageBox(oMainWindow)
	oBox.setWindowTitle(cTitle)
	oBox.setText(cText)
	oBox.setIcon(QMSG_QUESTION)
	oBox.setStandardButtons(QMSG_SAVE + QMSG_DISCARD + QMSG_CANCEL)
	nAnswer = oBox.exec()
	if nAnswer = QMSG_SAVE
		return "save"
	but nAnswer = QMSG_DISCARD
		return "discard"
	ok
	return "cancel"

# Question with the buttons Yes / No : returns true for Yes
# (cRAAutoAnswer = "yes" / "no" answers it without a box, used by the tests)
func RA_AskYesNo cText, cTitle
	if cRAAutoAnswer = "yes"
		return true
	but cRAAutoAnswer = "no"
		return false
	ok
	oBox = new qMessageBox(oMainWindow)
	oBox.setWindowTitle(cTitle)
	oBox.setText(cText)
	oBox.setIcon(QMSG_QUESTION)
	oBox.setStandardButtons(QMSG_YES + QMSG_NO)
	return oBox.exec() = QMSG_YES

func RA_Msg cText, cTitle
	nIcon = QMSG_INFORMATION
	if substr(cTitle, "Sorry") > 0
		nIcon = QMSG_WARNING
	but substr(cTitle, "Error") > 0
		nIcon = QMSG_CRITICAL
	ok
	new qMessageBox(oMainWindow) {
		setWindowTitle(trim(cTitle))
		setText(cText)
		setIcon(nIcon)
		setStandardButtons(QMSG_OK)
		exec()
	}

# The folder where the file dialogs start : the last folder used, else the Database folder of the program
func RA_StartFolder
	if cRALastFolder != "" and direxists(cRALastFolder)
		return cRALastFolder
	ok
	cFolder = currentdir() + "/Database"
	if direxists(cFolder)
		return cFolder
	ok
	return currentdir()

# remember the folder of the file that the user chose
func RA_RememberFolder cFile
	for x = len(cFile) to 1 step -1
		if cFile[x] = "/" or cFile[x] = "\"
			cRALastFolder = left(cFile, x - 1)
			return
		ok
	next

func RA_GetOpenFile cTitle, cFilter
	oDlg = new qFileDialog(oMainWindow)
	cFile = oDlg.getOpenFileName(oMainWindow, cTitle, RA_StartFolder() + "/", cFilter)
	RA_RememberFolder(cFile)
	return cFile

# cSuggested : the file name proposed in the dialog (optional)
func RA_GetSaveFile cTitle, cFilter, cSuggested
	oDlg = new qFileDialog(oMainWindow)
	cStart = RA_StartFolder() + "/"
	if cSuggested != ""
		cStart += cSuggested
	ok
	cFile = oDlg.getSaveFileName(oMainWindow, cTitle, cStart, cFilter)
	RA_RememberFolder(cFile)
	return cFile

# The name of a file without its folder, and the extension of a file name (without the dot)
func RA_FileName cPath
	cNameOnly = cPath
	for nPos = len(cPath) to 1 step -1
		if cPath[nPos] = "/" or cPath[nPos] = "\"
			cNameOnly = substr(cPath, nPos + 1)
			exit
		ok
	next
	return cNameOnly

func RA_FileExtension cPath
	cNameOnly = RA_FileName(cPath)
	for nPos = len(cNameOnly) to 1 step -1
		if cNameOnly[nPos] = "."
			return substr(cNameOnly, nPos + 1)
		ok
	next
	return ""

# Splits a text at every cSeparator : "a|b||c" -> ["a", "b", "", "c"]
func RA_Split cText, cSeparator
	aParts = []
	nLen = len(cSeparator)
	while true
		nPos = substr(cText, cSeparator)
		if nPos = 0
			aParts + cText
			exit
		ok
		aParts + left(cText, nPos - 1)
		cText = substr(cText, nPos + nLen)
	end
	return aParts

# Text -> number, 0 when the text is not a number
# (Ring's number() raises an error for text like "---")
func RA_Val cText
	cText = trim("" + cText)
	if cText = ""
		return 0
	ok
	nValue = 0
	try
		nValue = number(cText)
	catch
		nValue = 0
	done
	return nValue

# Wrapper around QTableWidget that offers a small API: ItemCount, Cell(row,col), Value (selected row), AddItem, DeleteItem,
# DeleteAllItems and Item(row). All rows/columns are 1-based.
# The table is placed by a layout: use Widget() to add it to one.
class GridWidget

	oTable
	nCols = 0
	nCenterCol = 1        # column drawn centered (the ID)
	nStatusCol = 0        # column colored by aThemeRequestColors (0 = none)
	aRules = []           # validation rule of every column (see validate.ring)
	aCache = []           # the last valid text of every cell
	lBusy = false         # true while the program (not the user) changes the cells
	lUniqueID = false     # the ID column can't contain the same value twice
	cTitle = ""

	func init aHeaders, nStatusColumn
		nCols = len(aHeaders)
		nStatusCol = nStatusColumn
		oTable = new qTableWidget(oMainWindow)
		oTable.setColumnCount(nCols)
		oTable.setRowCount(0)
		for x = 1 to nCols
			oTable.setHorizontalHeaderItem(x-1, new qTableWidgetItem(aHeaders[x]))
		next
		oHeader = oTable.horizontalHeader()
		oHeader.setSectionResizeMode(QHDR_STRETCH)
		oHeader.setSectionResizeMode_2(0, QHDR_FIXED)
		oHeader.setHighlightSections(false)
		oHeader.setDefaultAlignment(QT_ALIGN_LEFT_VCENTER)
		oTable.setColumnWidth(0, 70)
		oTable.verticalHeader().hide()
		oTable.verticalHeader().setDefaultSectionSize(32)
		oTable.setSelectionBehavior(QAbstractItemView_SelectRows)
		oTable.setSelectionMode(QAbstractItemView_SingleSelection)
		oTable.setAlternatingRowColors(true)
		oTable.setShowGrid(false)
		oTable.setMinimumHeight(110)

	func widget
		return oTable

	func itemCount
		return oTable.rowCount()

	# value of a cell (1-based) as a string
	func cell nRow, nCol
		oItem = oTable.item(nRow-1, nCol-1)
		return oItem.text()

	# selected row (1-based), 0 when nothing is selected
	func value
		nRow = oTable.currentRow()
		if nRow < 0
			return 0
		ok
		oItem = oTable.item(nRow, 0)
		if oItem.isSelected()
			return nRow + 1
		ok
		return 0

	func addItem aValues
		lBusy = true
		aLine = []
		nRow = oTable.rowCount()
		oTable.insertRow(nRow)
		for x = 1 to nCols
			if x <= len(aValues)
				cText = "" + aValues[x]
			else
				cText = ""
			ok
			oItem = new qTableWidgetItem(cText)
			if x = nCenterCol
				oItem.setTextAlignment(132)
			ok
			if x = nStatusCol
				paintStatus(oItem, cText)
			ok
			oTable.setItem(nRow, x-1, oItem)
			aLine + cText
		next
		aCache + aLine
		lBusy = false

	# color (and bold) the text of a request type
	func paintStatus oItem, cText
		for aRule in aThemeRequestColors
			if left(cText, len(aRule[1])) = aRule[1]
				oItem.setForeground(RA_Brush(aRule[2]))
				oItem.setFont(RA_Font("Segoe UI", 10, true))
				exit
			ok
		next

	func deleteItem nRow
		lBusy = true
		oTable.removeRow(nRow-1)
		del(aCache, nRow)
		oTable.clearSelection()
		lBusy = false

	func deleteAllItems
		lBusy = true
		oTable.setRowCount(0)
		aCache = []
		lBusy = false

	# ---------------------------------------------------------- validation
	# rules : see validate.ring, cEvent : the code executed when a cell is edited
	func setRules aColumnRules, cTableTitle, cEvent, lUnique
		aRules = aColumnRules
		cTitle = cTableTitle
		lUniqueID = lUnique
		oTable.setcellChangedEvent(cEvent)

	# called when the user edits a cell : an invalid value is refused
	# and the old value is restored
	func cellChanged
		if lBusy or len(aRules) = 0
			return false
		ok
		nRow = oTable.currentRow() + 1
		nCol = oTable.currentColumn() + 1
		if nRow < 1 or nCol < 1 or nRow > len(aCache) or nCol > len(aRules)
			return false
		ok
		cError = checkCell(nRow, nCol, oTable.item(nRow-1, nCol-1).text())
		if cError = ""
			return true
		ok
		lBusy = true
		oTable.item(nRow-1, nCol-1).setText(aCache[nRow][nCol])
		lBusy = false
		RA_Msg(cError + nl + "The old value is kept.", "Sorry - invalid value")
		return false

	# puts a value back in a cell (and in the cache) without any check
	func restoreCell nRow, nCol, cText
		lBusy = true
		oTable.item(nRow-1, nCol-1).setText(cText)
		lBusy = false
		aCache[nRow][nCol] = cText
		if nCol = nStatusCol
			paintStatus(oTable.item(nRow-1, nCol-1), cText)
		ok
		return 0

	# checks (and cleans) the value of a cell, returns the error message or ""
	# the clean value is saved in the cell and in the cache
	func checkCell nRow, nCol, cText
		aRule = aRules[nCol]
		if rowIsTimeSpent(nRow) and nCol < nCols
			if cText != "---"
				return aRule[1] + " of a Time spent row can't be changed"
			ok
			return ""
		ok
		aResult = RA_CheckValue(aRule, cText)
		if aResult[1] != ""
			return aResult[1]
		ok
		if nCol = 1 and lUniqueID
			for x = 1 to len(aCache)
				if x != nRow and aCache[x][1] = aResult[2]
					return "The ID " + aResult[2] + " is already used in " + cTitle
				ok
			next
		ok
		if nCol = nStatusCol
			if (left(aResult[2], 10) = "Time spent") != rowIsTimeSpent(nRow)
				return "Use the Time Spent button to add a Time spent row (and delete it to remove it)"
			ok
		ok
		aCache[nRow][nCol] = aResult[2]
		if aResult[2] != cText
			lBusy = true
			oTable.item(nRow-1, nCol-1).setText(aResult[2])
			lBusy = false
		ok
		if nCol = nStatusCol
			paintStatus(oTable.item(nRow-1, nCol-1), aResult[2])
		ok
		return ""

	func rowIsTimeSpent nRow
		return nStatusCol > 0 and left(aCache[nRow][nStatusCol], 10) = "Time spent"

	# checks every cell of the table : returns a list of messages
	func problems
		aList = []
		nRowsMax = itemCount()
		nColsMax = len(aRules)
		for nRowCheck = 1 to nRowsMax
			for nColCheck = 1 to nColsMax
				cError = checkCell(nRowCheck, nColCheck, cell(nRowCheck, nColCheck))
				if cError != ""
					aList + (cTitle + " - row " + nRowCheck + " : " + cError)
				ok
			next
		next
		return aList

	# the whole row as a list of strings
	func item nRow
		aRow = []
		for x = 1 to nCols
			aRow + cell(nRow, x)
		next
		return aRow
