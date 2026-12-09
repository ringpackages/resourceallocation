# Utility helpers for the Resource Allocation program (Ring + RingQt)
# - message boxes and file dialogs (replace MiniGUI MSGBOX / GetFile / PutFile)
# - RA_Val        (Harbour VAL)
# - GridWidget    (replaces the MiniGUI GRID control: AddItem, DeleteItem, cell, Value ...)

# QMessageBox::Ok and the icons
QMSG_OK = 1024
QMSG_INFORMATION = 1
QMSG_WARNING = 2
QMSG_CRITICAL = 3

# Qt::AlignLeft | Qt::AlignVCenter
QT_ALIGN_LEFT_VCENTER = 129

# QHeaderView resize modes
QHDR_STRETCH = 1
QHDR_FIXED = 2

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

func RA_GetOpenFile cTitle, cFilter
	oDlg = new qFileDialog(oMainWindow)
	return oDlg.getOpenFileName(oMainWindow, cTitle, currentDir(), cFilter)

func RA_GetSaveFile cTitle, cFilter
	oDlg = new qFileDialog(oMainWindow)
	return oDlg.getSaveFileName(oMainWindow, cTitle, currentDir(), cFilter)

# Same as Harbour VAL(): text -> number, 0 when the text is not a number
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

# Wrapper around QTableWidget that offers the small API used by the original
# program: ItemCount, Cell(row,col), Value (selected row), AddItem, DeleteItem,
# DeleteAllItems and Item(row). All rows/columns are 1-based like in MiniGUI.
# The table is placed by a layout: use Widget() to add it to one.
class GridWidget

	oTable
	nCols = 0
	nCenterCol = 1        # column drawn centered (the ID)
	nStatusCol = 0        # column colored by aThemeRequestColors (0 = none)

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
		next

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
		oTable.removeRow(nRow-1)
		oTable.clearSelection()

	func deleteAllItems
		oTable.setRowCount(0)

	# the whole row as a list of strings
	func item nRow
		aRow = []
		for x = 1 to nCols
			aRow + cell(nRow, x)
		next
		return aRow
