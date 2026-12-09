# "All Results" window
# Runs every algorithm with every consolidation mode on the data of the main window and shows:
#   - a summary table (the best value of every column is highlighted)
#   - the "Server Consolidation" bar chart
#   - the detailed text of the results

class AllClass

	oWin
	oEdit
	oSummary
	oChartLabel
	oTabs
	oBestTiles = []
	oProgress
	lBusy = false     # true while the algorithms are running

	aAlgorithmNames = ["LP", "FFD", "BFD", "WFD", "AWFD"]
	aModeShort = ["Static", "Dynamic", "Dynamic + control"]
	aModeNames = ["Static Consolidation", "Dynamic Consolidation",
				  "Dynamic Consolidation with Migrations Control"]

	# the number of physical servers of every algorithm: [static, dynamic, dynamic with migration control]
	aStaticConData = []
	aDynamicConData = []
	aDynamicConWMCData = []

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
		oWin.setWindowTitle("Results")
		oWin.setWindowIcon(RA_AppIcon())
		RA_Theme(oWin)
		oWin.resize(1260, 820)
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
		oHeadLay.addWidget(RA_Label("Results of all the algorithms", "appTitle"))
		oHeadLay.addWidget(RA_Label("Every algorithm with static, dynamic and dynamic with migration control consolidation", "appSub"))
		oHeadLay.addStretch(1)
		oLay.addWidget(oHeader)

		oBody = new qWidget()
		oBodyLay = new qVBoxLayout()
		oBodyLay.setContentsMargins(22, 10, 22, 18)
		oBodyLay.setSpacing(12)
		oBody.setLayout(oBodyLay)

		oTabs = new qTabWidget(oWin)
		oTabs.addTab(buildSummaryTab(), "Summary")
		oTabs.addTab(buildChartTab(), "Chart")
		oTabs.addTab(buildDetailsTab(), "Details")
		oBodyLay.addWidget(oTabs)
		oBodyLay.setStretchFactor(oTabs, 1)

		oFooter = new qHBoxLayout()
		oProgress = new qLabel(oWin)
		oProgress.setStyleSheet("color: #5B6785; font-size: 13px;")
		oFooter.addWidget(oProgress)
		oFooter.addStretch(1)
		oBtnPreview = RA_Button("Preview / Print", "", "oAll.exportReport(:preview)")
		oBtnPreview.setMinimumSize(130, 38)
		oFooter.addWidget(oBtnPreview)
		oBtnExport = RA_Button("Export report...", "", "oAll.exportReport(:file)")
		oBtnExport.setMinimumSize(130, 38)
		oFooter.addWidget(oBtnExport)
		oBtnClose = RA_Button("Close", "primary", "oAll.closeWindow()")
		oBtnClose.setMinimumSize(130, 38)
		oFooter.addWidget(oBtnClose)
		oBodyLay.addLayout(oFooter)
		oLay.addWidget(oBody)
		oLay.setStretchFactor(oBody, 1)

		oWin.move(50, 40)
		oWin.show()
		if isObject(oApp)
			oApp.processEvents()
		ok
		process()
		return 0

	func buildSummaryTab
		oPage = new qWidget()
		oPageLay = new qVBoxLayout()
		oPageLay.setContentsMargins(0, 14, 0, 0)
		oPage.setLayout(oPageLay)
		# the best number of servers of every consolidation policy
		oBest = new qHBoxLayout()
		oBest.setSpacing(14)
		oBestTiles = [RA_Tile("tileBlue", "Static consolidation"),
					  RA_Tile("tileGreen", "Dynamic consolidation"),
					  RA_Tile("tileAmber", "Dynamic consolidation with migration control")]
		for oTile in oBestTiles
			oBest.addWidget(oTile.widget())
		next
		oPageLay.addLayout(oBest)

		oCard = new Card("Physical servers and migrations",
			"The best (lowest) number of servers of every policy is highlighted - control = migration control")
		oSummary = new GridWidget(["Algorithm", "Static servers", "Static migr.",
			"Dynamic servers", "Dynamic migr.", "Control servers", "Control migr."], 0)
		oSummary.nCenterCol = 0
		oSummary.oTable.setColumnWidth(0, 300)
		oSummary.oTable.setSelectionMode(QAbstractItemView_NoSelection)
		oCard.addBody(oSummary.widget())
		oPageLay.addWidget(oCard.widget())
		oPageLay.setStretchFactor(oCard.widget(), 1)
		return oPage

	func buildChartTab
		oPage = new qWidget()
		oPageLay = new qVBoxLayout()
		oPageLay.setContentsMargins(0, 14, 0, 0)
		oPage.setLayout(oPageLay)
		oCard = new Card("Server consolidation",
			"Physical servers used in the best solution, by algorithm and consolidation policy")
		oChartLabel = new qLabel(oWin)
		oChartLabel.setAlignment(132)
		oCard.addBody(oChartLabel)
		oPageLay.addWidget(oCard.widget())
		return oPage

	func buildDetailsTab
		oPage = new qWidget()
		oPageLay = new qVBoxLayout()
		oPageLay.setContentsMargins(0, 14, 0, 0)
		oPage.setLayout(oPageLay)
		oEdit = new qTextEdit(oWin)
		oEdit.setReadOnly(true)
		oPageLay.addWidget(oEdit)
		return oPage

	# ------------------------------------------------------------ the report (PDF, HTML, CSV or preview)
	# the lines of the report with the best results of every policy
	func bestLines
		aLines = []
		aPolicies = [["Static", aStaticConData], ["Dynamic", aDynamicConData], ["Dynamic with migration control", aDynamicConWMCData]]
		for aPolicy in aPolicies
			nBest = 0
			for nValue in aPolicy[2]
				if isNumber(nValue) and nValue > 0 and (nBest = 0 or nValue < nBest)
					nBest = nValue
				ok
			next
			cNames = ""
			for nAlg = 1 to len(aPolicy[2])
				if aPolicy[2][nAlg] = nBest and nBest > 0
					if cNames != ""
						cNames += ", "
					ok
					cNames += aAlgorithmNames[nAlg]
				ok
			next
			if nBest = 0
				aLines + ("Best " + aPolicy[1] + " : no feasible solution")
			else
				aLines + ("Best " + aPolicy[1] + " : " + nBest + " servers (" + cNames + ")")
			ok
		next
		return aLines

	# the rows of a grid of the main window as lists of texts
	func gridRows nGridNumber
		aRows = []
		for nGridRow = 1 to oCloudApp.gridItemCount(nGridNumber)
			aRows + RA_Split(oCloudApp.gridItemText(nGridNumber, nGridRow), char(1))
		next
		return aRows

	func exportReport cKind
		if lBusy
			RA_Msg("Please wait until all the algorithms are finished.", "Export")
			return 0
		ok
		cFile = ""
		cMode = "preview"
		if cKind = :file
			cFile = RA_GetSaveFile("Export report", "PDF document (*.pdf);;Web page (*.html);;Table (*.csv)", "resource_allocation_report.pdf")
			if cFile = ""
				return 0
			ok
			cMode = lower(RA_FileExtension(cFile))
			if cMode != "pdf" and cMode != "html" and cMode != "csv"
				cFile += ".pdf"
				cMode = "pdf"
			ok
		ok
		lOk = writeReport(cMode, cFile)
		if cMode = "preview"
			return 0
		ok
		if lOk
			oProgress.setText("Report saved : " + cFile)
		else
			RA_Msg("The report could not be created :" + nl + cFile, "Sorry - export")
		ok
		return 0

	# creates the report from the current results (cMode : pdf, html, csv or preview)
	func writeReport cMode, cFile
		aTable = []
		for nSumRow = 0 to len(aAlgorithmNames) - 1
			aLine = []
			for nSumCol = 0 to 6
				aLine + oSummary.oTable.item(nSumRow, nSumCol).text()
			next
			aTable + aLine
		next
		aBars = []
		for nAlg = 1 to len(aAlgorithmNames)
			aBar = [aAlgorithmNames[nAlg]]
			for aData in [aStaticConData, aDynamicConData, aDynamicConWMCData]
				if isNumber(aData[nAlg])
					aBar + aData[nAlg]
				else
					aBar + 0
				ok
			next
			aBars + aBar
		next
		cInfo = "Data file : "
		if oCloudApp.cCurrentFile != ""
			cInfo += RA_FileName(oCloudApp.cCurrentFile)
		else
			cInfo += "(not saved)"
		ok
		aServerRows = gridRows(1)
		aUserRows = gridRows(2)
		aVMRows = gridRows(3)
		cInfo += "   -   " + len(aServerRows) + " servers, " + len(aUserRows) + " users, " + len(aVMRows) + " VM requests"
		return RA_ExportReport(cMode, cFile, cInfo, aTable, aBars, bestLines(), aServerRows, aUserRows, aVMRows)

	func closeWindow
		if lBusy
			return 0
		ok
		oWin.close()
		return 0

	func printMsg cMsg
		cText = oEdit.toPlainText()
		if cText != ""
			cText = cText + char(13) + char(10)
		ok
		oEdit.setPlainText(cText + cMsg)
		return 0

	# run one algorithm in one consolidation mode, print the result and return [servers, migrations]
	func runAlgorithm oAlg, cAlgName, nMode
		oAlg.aServers = oCloudApp.aServers
		oAlg.aSLA = oCloudApp.aSLA
		oAlg.aVM = oCloudApp.aVM
		oAlg.nConsolidation = nMode
		oAlg.process()
		oAlg.determineRightSolution()
		printMsg(cAlgName + " - " + aModeNames[nMode] + " ")
		if oAlg.lTooMany
			printMsg("Too many solutions (more than " + oAlg.nMaxSolutions + "), the algorithm was stopped")
			printMsg("============================================================= ")
			return [0, 0, "too many"]
		ok
		if oAlg.getSolutionsCount() = 0
			printMsg("No feasible solution (a VM request could not be placed)")
			printMsg("============================================================= ")
			return [0, 0, "none"]
		ok
		printMsg("Physical Servers : " + oAlg.nRSPhysicalServers)
		printMsg("Migrations : " + oAlg.nRSMigrations)
		printMsg("============================================================= ")
		return [oAlg.nRSPhysicalServers, oAlg.nRSMigrations]

	# the 3 modes of one algorithm -> fills one row of the summary table
	func runAllModes oAlg, cAlgName, cShortName, nRow
		aServersOfModes = []
		for nMode = 1 to 3
			oProgress.setText("Calculating : " + cShortName + " - " + aModeShort[nMode] + " ...")
			if isObject(oApp)
				oApp.processEvents()
			ok
			aResult = runAlgorithm(oAlg, cAlgName, nMode)
			nCol = 2 * nMode - 1
			if aResult[1] = 0
				oSummary.oTable.item(nRow - 1, nCol).setText(aResult[3])
				oSummary.oTable.item(nRow - 1, nCol + 1).setText("-")
			else
				oSummary.oTable.item(nRow - 1, nCol).setText("" + aResult[1])
				oSummary.oTable.item(nRow - 1, nCol + 1).setText("" + aResult[2])
			ok
			aServersOfModes + aResult[1]
			if isObject(oApp)
				oApp.processEvents()
			ok
		next
		return aServersOfModes

	func process
		lBusy = true
		lAllResultsBusy = true
		oEdit.setPlainText("")
		oSummary.deleteAllItems()
		oCloudApp.uI2Class()
		# the rows are created first, the results are filled as soon as they are known
		aTitles = ["Linear Programming (LP)", "First-Fit Decreasing (FFD)", "Best-Fit Decreasing (BFD)",
				   "Worst-Fit Decreasing (WFD)", "Almost-Worst-Fit Decreasing (AWFD)"]
		for cTitle in aTitles
			oSummary.addItem([cTitle, "...", "...", "...", "...", "...", "..."])
			nRow = oSummary.itemCount() - 1
			for nCol = 1 to 6
				oSummary.oTable.item(nRow, nCol).setTextAlignment(132)
			next
		next
		oTabs.setCurrentIndex(0)
		# the fast algorithms first, the Linear Programming (the slowest) last
		aFFD = runAllModes(oFFD, "First-Fit Decreasing (FFD)", "FFD", 2)
		aBFD = runAllModes(oBFD, "Best-Fit Decreasing (BFD)", "BFD", 3)
		aWFD = runAllModes(oWFD, "Worst-Fit Decreasing (WFD)", "WFD", 4)
		aAWFD = runAllModes(oAWFD, "Almost-Worst-Fit Decreasing (AWFD)", "AWFD", 5)
		aLP = runAllModes(oLP, "Linear Programming", "LP", 1)

		aStaticConData = [aLP[1], aFFD[1], aBFD[1], aWFD[1], aAWFD[1]]
		aDynamicConData = [aLP[2], aFFD[2], aBFD[2], aWFD[2], aAWFD[2]]
		aDynamicConWMCData = [aLP[3], aFFD[3], aBFD[3], aWFD[3], aAWFD[3]]
		highlightBest()
		oChartLabel.setPixmap(drawChart(1060, 500))
		oProgress.setText("All the algorithms are finished")
		lBusy = false
		lAllResultsBusy = false
		return 0

	# the lowest number of servers of every policy is shown in green
	func highlightBest
		aColumns = [[2, aStaticConData], [4, aDynamicConData], [6, aDynamicConWMCData]]
		for aColumn in aColumns
			# a policy without a feasible solution (0 servers) can't be the best
			nBest = 0
			for nValue in aColumn[2]
				if nValue > 0 and (nBest = 0 or nValue < nBest)
					nBest = nValue
				ok
			next
			cNames = ""
			for x = 1 to len(aColumn[2])
				if aColumn[2][x] = nBest and nBest > 0
					if cNames != ""
						cNames += ", "
					ok
					cNames += aAlgorithmNames[x]
					oItem = oSummary.oTable.item(x - 1, aColumn[1] - 1)
					oItem.setForeground(RA_Brush("#0B7A57"))
					oItem.setBackground(RA_Brush("#D3F9E8"))
					oItem.setFont(RA_Font("Segoe UI", 10, true))
				ok
			next
			nTile = floor(aColumn[1] / 2)
			if nBest = 0
				oBestTiles[nTile].setValue("-")
				oBestTiles[nTile].setCaption(aModeShort[nTile] + ": no feasible solution")
			else
				oBestTiles[nTile].setValue("" + nBest)
				oBestTiles[nTile].setCaption(aModeShort[nTile] + ": " + cNames)
			ok
		next

	# ------------------------------------------------------------ the chart
	# grouped bar chart : one group per algorithm, one bar per consolidation policy
	func drawChart w, h
		aSeries = [aStaticConData, aDynamicConData, aDynamicConWMCData]
		aSeriesNames = ["Static consolidation", "Dynamic consolidation",
						"Dynamic consolidation with migration control"]

		nLeft = 70
		nTop = 40
		nRight = 30
		nBottom = 96
		nPlotW = w - nLeft - nRight
		nPlotH = h - nTop - nBottom
		nBase = nTop + nPlotH

		# vertical scale (about 5 divisions)
		nMaxValue = 1
		for aS in aSeries
			for nV in aS
				if nV > nMaxValue
					nMaxValue = nV
				ok
			next
		next
		nStepValue = ceil(nMaxValue / 5)
		nSteps = ceil(nMaxValue / nStepValue)
		nScaleMax = nStepValue * nSteps

		oFontText = RA_Font("Segoe UI", 10, false)
		oFontBold = RA_Font("Segoe UI", 10, true)
		oMetricsText = new qFontMetrics(oFontText)
		oMetricsBold = new qFontMetrics(oFontBold)

		oPix = new qPixmap2(w, h)
		oPix.fill(RA_Color("#FFFFFF", 255))
		oPainter = new qPainter()
		oPainter.begin(oPix)
		oPainter.setRenderHint(1, true)
		oPainter.setRenderHint(2, true)

		# horizontal grid lines and the scale
		for x = 0 to nSteps
			nY = nBase - floor(nPlotH * x / nSteps)
			oPainter.setPen(RA_Pen("#E8ECF3", 1))
			oPainter.drawLine(nLeft, nY, nLeft + nPlotW, nY)
			cLabel = "" + (x * nStepValue)
			oPainter.setPen(RA_Pen(cThemeMuted, 1))
			oPainter.drawText(nLeft - 14 - oMetricsText.horizontalAdvance(cLabel, -1), nY + 5, cLabel)
		next

		# bars
		nGroups = len(aAlgorithmNames)
		nGroupW = floor(nPlotW / nGroups)
		nGap = 6
		nBarW = floor((nGroupW * 0.78 - nGap * 2) / 3)
		if nBarW > 54
			nBarW = 54
		ok
		nBlockW = nBarW * 3 + nGap * 2
		oNoPen = new qPen()
		oNoPen.setStyle(0)
		for g = 1 to nGroups
			nBlockX = nLeft + (g - 1) * nGroupW + floor((nGroupW - nBlockW) / 2)
			for s = 1 to 3
				nValue = aSeries[s][g]
				nBarH = floor(nPlotH * nValue / nScaleMax)
				nBarX = nBlockX + (s - 1) * (nBarW + nGap)
				if nBarH > 0
					oPainter.setPen(oNoPen)
					oPainter.setBrush(RA_Brush(aThemeSeries[s]))
					oPainter.drawRoundedRect(nBarX, nBase - nBarH, nBarW, nBarH + 10, 5, 5, 0)
				ok
				oPainter.setFont(oFontBold)
				oPainter.setPen(RA_Pen(cThemeText, 1))
				cValue = "" + nValue
				oPainter.drawText(nBarX + floor((nBarW - oMetricsBold.horizontalAdvance(cValue, -1)) / 2),
								  nBase - nBarH - 8, cValue)
			next
			# category name under the group
			oPainter.setFont(oFontBold)
			oPainter.setPen(RA_Pen("#334155", 1))
			cName = aAlgorithmNames[g]
			oPainter.drawText(nLeft + (g - 1) * nGroupW + floor((nGroupW - oMetricsBold.horizontalAdvance(cName, -1)) / 2),
							  nBase + 28, cName)
		next

		# cover the rounded bottom of the bars, then draw the base line
		oPainter.setPen(oNoPen)
		oPainter.setBrush(RA_Brush("#FFFFFF"))
		oPainter.drawRect(nLeft - 2, nBase + 1, nPlotW + 4, 12)
		oPainter.setPen(RA_Pen("#CBD5E1", 2))
		oPainter.drawLine(nLeft, nBase, nLeft + nPlotW, nBase)

		# legend (centered under the chart)
		nTotal = 0
		for s = 1 to 3
			nTotal += 20 + oMetricsText.horizontalAdvance(aSeriesNames[s], -1) + 34
		next
		nLegendX = floor((w - nTotal) / 2)
		nLegendY = h - 38
		oPainter.setFont(oFontText)
		for s = 1 to 3
			oPainter.setPen(oNoPen)
			oPainter.setBrush(RA_Brush(aThemeSeries[s]))
			oPainter.drawRoundedRect(nLegendX, nLegendY - 12, 14, 14, 4, 4, 0)
			oPainter.setPen(RA_Pen(cThemeText, 1))
			oPainter.drawText(nLegendX + 22, nLegendY, aSeriesNames[s])
			nLegendX += 20 + oMetricsText.horizontalAdvance(aSeriesNames[s], -1) + 34
		next

		oPainter.endPaint()
		return oPix
