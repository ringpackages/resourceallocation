# Export of the results with ReportLib : a report with the chart, the table of the results and the
# input data (servers, users and VM requests). It can be saved as PDF, HTML or CSV, or opened in the
# preview window of ReportLib (print, PDF and image export).

# page of the report : A4 landscape, 15 mm margins -> 267 mm x 180 mm of content
nReportWidth = 267

# styles of the report
cReportFont = "Segoe UI"
cReportNavy = "#1B2559"
cReportBlue = "#3B5BDB"
cReportText = "#1E293B"
cReportMuted = "#64748B"
cReportLine = "#E2E8F0"
cReportBand = "#F3F5FA"

# One text element of a band
func RA_RepText cText, nRepX, nY, nW, nH, nSize, lBold, cRepAlign, cColor, cFill
	aRepEl = [
		:type = "text",
		:x = nRepX,
		:y = nY,
		:w = nW,
		:h = nH,
		:text = cText,
		:fontname = cReportFont,
		:fontsize = nSize,
		:bold = lBold,
		:align = cRepAlign,
		:color = cColor
	]
	if cFill != ""
		aRepEl + [ "fill", cFill ]
	ok
	return aRepEl

# A band that prints once for every row of the data set cSource
#   cStyle : "title" (the section title), "head" (the column titles), "row" (a row of data),
#            "note" (a line of text)
#   aWidths : the width of every column, aRight : 1 for the columns aligned to the right
func RA_RepBand cSource, cStyle, aWidths, aRight, lNewPage
	aRepElements = []
	nRepX = 0
	nRepCols = len(aWidths)
	switch cStyle
	on "title"
		nRepHeight = 9
		aRepElements + RA_RepText("{c1}", 0, 0, nReportWidth, 8, 13, 1, "left", cReportNavy, "")
	on "note"
		nRepHeight = 6.5
		aRepElements + RA_RepText("{c1}", 0, 0, nReportWidth, 6, 9.5, 0, "left", cReportText, "")
	on "head"
		nRepHeight = 7.5
		for nRepCol = 1 to nRepCols
			cRepAlign = "left"
			if aRight[nRepCol] = 1
				cRepAlign = "right"
			ok
			aRepElements + RA_RepText("{c" + nRepCol + "}", nRepX, 0, aWidths[nRepCol], 7, 9, 1, cRepAlign, "#FFFFFF", cReportBlue)
			nRepX += aWidths[nRepCol]
		next
	on "row"
		nRepHeight = 6.5
		for nRepCol = 1 to nRepCols
			cRepAlign = "left"
			if aRight[nRepCol] = 1
				cRepAlign = "right"
			ok
			aRepEl = RA_RepText("{c" + nRepCol + "}", nRepX, 0, aWidths[nRepCol], 6, 9, 0, cRepAlign, cReportText, "")
			# the type of a VM request is colored like in the program
			if nRepCol = nRepCols and cSource = "vms"
				aRepEl + [ "rules", [
					[ :when = "c" + nRepCol + " = 'Create Request'", :set = "color=#12B886; bold=1" ],
					[ :when = "c" + nRepCol + " = 'Update Request'", :set = "color=#F59F00; bold=1" ],
					[ :when = "c" + nRepCol + " = 'VM Usage'", :set = "color=#3B5BDB; bold=1" ] ] ]
			ok
			aRepElements + aRepEl
			nRepX += aWidths[nRepCol]
		next
		# a thin line under every row
		aRepElements + [ :type = "line", :x = 0, :y = 6.3, :w = nReportWidth, :h = 0, :linecolor = cReportLine, :linewidth = 0.2 ]
	off
	return [
		:type = "detail",
		:level = 0,
		:height = nRepHeight,
		:source = cSource,
		:newpage = lNewPage,
		:elements = aRepElements
	]

# The first page header : title band and the chart
func RA_RepHeaderBand cTitle, cSubtitle
	return [
		:type = "reportheader",
		:level = 0,
		:height = 94,
		:elements = [
			[ :type = "shape", :x = 0, :y = 0, :w = nReportWidth, :h = 24, :shape = "rounded", :radius = 2,
			  :fill = cReportNavy, :fill2 = cReportBlue, :gradient = "horizontal", :bordercolor = "" ],
			RA_RepText(cTitle, 7, 3, 200, 11, 20, 1, "left", "#FFFFFF", ""),
			RA_RepText(cSubtitle, 7, 14.5, 250, 6, 9.5, 0, "left", "#C7D2FE", ""),
			[ :type = "chart", :x = 0, :y = 28, :w = nReportWidth, :h = 64, :source = "chart", :kind = "bar",
			  :title = "Physical servers used in the best solution",
			  :label = "algorithm", :values = "c2, c3, c4",
			  :seriesnames = "Static consolidation,Dynamic consolidation,Dynamic consolidation with migration control",
			  :colors = "#3B5BDB,#12B886,#F59F00", :fill = "#FFFFFF", :bordercolor = cReportLine,
			  :legend = "bottom", :format = "#,##0" ]
		]
	]

func RA_RepFooterBand
	return [
		:type = "pagefooter",
		:level = 0,
		:height = 8,
		:elements = [
			RA_RepText("Resource Allocation for Cloud Applications", 0, 1, 150, 5, 8, 0, "left", cReportMuted, ""),
			RA_RepText("Page {#page} of {#pages}", 187, 1, 80, 5, 8, 0, "right", cReportMuted, "")
		]
	]

# widths of the columns of the 4 tables (the sum of every table is 267 mm)
func RA_RepWidths cTable
	switch cTable
	on "summary"
		return [ 75, 32, 32, 32, 32, 32, 32 ]
	on "servers"
		return [ 30, 47, 47, 47, 48, 48 ]
	on "users"
		return [ 25, 53, 22, 28, 31, 31, 40, 37 ]
	on "vms"
		return [ 20, 38, 33, 24, 28, 28, 33, 63 ]
	off
	return [ 267 ]

# which columns are aligned to the right (numbers)
func RA_RepRight cTable
	switch cTable
	on "summary"
		return [ 0, 1, 1, 1, 1, 1, 1 ]
	on "servers"
		return [ 0, 1, 1, 1, 1, 1 ]
	on "users"
		return [ 0, 0, 1, 1, 1, 1, 1, 1 ]
	on "vms"
		return [ 0, 0, 0, 1, 1, 1, 1, 0 ]
	off
	return [ 0 ]

# The whole template of the report
func RA_RepTemplate cTitle, cSubtitle
	aRepBands = [ RA_RepHeaderBand(cTitle, cSubtitle) ]
	aRepBands + RA_RepBand("t_summary", "title", [ 267 ], [ 0 ], 0)
	aRepBands + RA_RepBand("h_summary", "head", RA_RepWidths("summary"), RA_RepRight("summary"), 0)
	aRepBands + RA_RepBand("summary", "row", RA_RepWidths("summary"), RA_RepRight("summary"), 0)
	aRepBands + RA_RepBand("best", "note", [ 267 ], [ 0 ], 0)
	aRepBands + RA_RepBand("t_servers", "title", [ 267 ], [ 0 ], 1)
	aRepBands + RA_RepBand("h_servers", "head", RA_RepWidths("servers"), RA_RepRight("servers"), 0)
	aRepBands + RA_RepBand("servers", "row", RA_RepWidths("servers"), RA_RepRight("servers"), 0)
	aRepBands + RA_RepBand("t_users", "title", [ 267 ], [ 0 ], 0)
	aRepBands + RA_RepBand("h_users", "head", RA_RepWidths("users"), RA_RepRight("users"), 0)
	aRepBands + RA_RepBand("users", "row", RA_RepWidths("users"), RA_RepRight("users"), 0)
	aRepBands + RA_RepBand("t_vms", "title", [ 267 ], [ 0 ], 1)
	aRepBands + RA_RepBand("h_vms", "head", RA_RepWidths("vms"), RA_RepRight("vms"), 0)
	aRepBands + RA_RepBand("vms", "row", RA_RepWidths("vms"), RA_RepRight("vms"), 0)
	aRepBands + RA_RepFooterBand()
	aRepFields = [ "c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8" ]
	aRepSets = []
	for cRepName in [ "main", "t_summary", "h_summary", "summary", "best", "t_servers", "h_servers", "servers",
				   "t_users", "h_users", "users", "t_vms", "h_vms", "vms" ]
		aRepSets + [ :name = cRepName, :fields = aRepFields ]
	next
	aRepSets + [ :name = "chart", :fields = [ "algorithm", "c2", "c3", "c4" ] ]
	return [
		:title = cTitle,
		:dataset = "main",
		:page = [ :size = "A4", :orientation = "landscape", :width = 297, :height = 210,
				  :ml = 15, :mt = 15, :mr = 15, :mb = 15 ],
		:datasets = aRepSets,
		:groups = [],
		:bands = aRepBands
	]

func RA_RepFieldNames
	return [ "c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8" ]

# one list of 8 texts (the missing columns are empty)
func RA_RepRow aValues
	aRepRow = []
	for nRepCol = 1 to 8
		if nRepCol <= len(aValues)
			aRepRow + ("" + aValues[nRepCol])
		else
			aRepRow + ""
		ok
	next
	return aRepRow

# the rows of a table, every row padded to 8 texts
func RA_RepRows aRows
	aRepOut = []
	for aRepRow in aRows
		aRepOut + RA_RepRow(aRepRow)
	next
	return aRepOut

# Creates the report with the data of the results.
#   aSummary : [ algorithm, static servers, static migr., dynamic servers, dynamic migr., control servers, control migr. ]
#   aChart   : [ algorithm, static, dynamic, control ] (numbers)
#   aBest    : lines of text with the best results
#   aServers / aSLA / aVM : the input data (lists of texts)
# cMode : "pdf", "html", "csv" (cFile is the file to create) or "preview" (the preview window)
# Returns true when the file was created (or the preview shown)
func RA_ExportReport cMode, cFile, cInfo, aSummary, aChart, aBest, aServers, aSLA, aVM
	cTitle = "Resource Allocation Report"
	oRepReport = new Report
	oRepReport.setTemplate(RA_RepTemplate(cTitle, cInfo))
	oRepReport.setData("main", [ RA_RepRow([ "" ]) ], RA_RepFieldNames())
	oRepReport.setData("t_summary", [ RA_RepRow([ "Results of the algorithms" ]) ], RA_RepFieldNames())
	oRepReport.setData("h_summary", [ RA_RepRow([ "Algorithm", "Static servers", "Static migr.", "Dynamic servers",
		"Dynamic migr.", "Control servers", "Control migr." ]) ], RA_RepFieldNames())
	oRepReport.setData("summary", RA_RepRows(aSummary), RA_RepFieldNames())
	aRepBestRows = []
	for cRepLine in aBest
		aRepBestRows + RA_RepRow([ cRepLine ])
	next
	oRepReport.setData("best", aRepBestRows, RA_RepFieldNames())
	oRepReport.setData("chart", RA_RepRows(aChart), [ "algorithm", "c2", "c3", "c4" ])
	oRepReport.setData("t_servers", [ RA_RepRow([ "Input data : physical servers" ]) ], RA_RepFieldNames())
	oRepReport.setData("h_servers", [ RA_RepRow([ "ID", "CPU (GHz)", "Memory (GB)", "Storage (GB)", "Bandwidth (MBps)",
		"VM Counter" ]) ], RA_RepFieldNames())
	oRepReport.setData("servers", RA_RepRows(aServers), RA_RepFieldNames())
	oRepReport.setData("t_users", [ RA_RepRow([ "Input data : users (service level agreements)" ]) ], RA_RepFieldNames())
	oRepReport.setData("h_users", [ RA_RepRow([ "ID", "User Name", "Max. VMs", "Max. CPU (GHz)", "Max. Memory (GB)",
		"Max. Storage (GB)", "Max. Bandwidth (MBps)", "Max. Hours" ]) ], RA_RepFieldNames())
	oRepReport.setData("users", RA_RepRows(aSLA), RA_RepFieldNames())
	oRepReport.setData("t_vms", [ RA_RepRow([ "Input data : virtual machine requests" ]) ], RA_RepFieldNames())
	oRepReport.setData("h_vms", [ RA_RepRow([ "ID", "Server ID", "User ID", "CPU (GHz)", "Memory (GB)", "Storage (GB)",
		"Bandwidth (MBps)", "Description" ]) ], RA_RepFieldNames())
	oRepReport.setData("vms", RA_RepRows(aVM), RA_RepFieldNames())
	switch cMode
	on "pdf"
		return oRepReport.exportPDF(cFile)
	on "html"
		return oRepReport.exportHTML(cFile)
	on "csv"
		return oRepReport.exportCSV(cFile)
	on "preview"
		oRepReport.preview()
		return true
	on "images"
		return oRepReport.exportImages(cFile, 110) > 0
	off
	return false
