# Visual theme of the Resource Allocation program.
# Everything that decides how the program looks is here: colors, fonts,
# the global Qt stylesheet, the application icon and the small UI helpers
# (labels, buttons, cards) used by all the windows.

# ---------------------------------------------------------------- palette
cThemeBlue = "#3B5BDB"
cThemeNavy = "#1B2559"
cThemeGreen = "#12B886"
cThemeAmber = "#F59F00"
cThemePurple = "#7950F2"
cThemeRed = "#E03131"
cThemeText = "#1E293B"
cThemeMuted = "#64748B"
cThemeBorder = "#E2E8F0"
cThemeBack = "#F3F5FA"

# colors of the three series in the chart (static, dynamic, dynamic with migration control)
aThemeSeries = [ "#3B5BDB", "#12B886", "#F59F00" ]

# colors of the VM request types (Description column of the VM grid)
aThemeRequestColors = [
	[ "Create Request", "#12B886" ],
	[ "Update Request", "#F59F00" ],
	[ "VM Usage", "#3B5BDB" ],
	[ "Time spent", "#7950F2" ]
]

func RA_StyleSheet
	cStyle = "
* { font-family: 'Segoe UI'; font-size: 10pt; color: #1E293B; }
QMainWindow, QWidget#root, QWidget#window { background: #F3F5FA; }
QWidget#header { background: qlineargradient(x1:0, y1:0, x2:1, y2:0, stop:0 #1B2559, stop:1 #3B5BDB); }
QWidget#header QLabel { background: transparent; }
QLabel#appTitle { color: white; font-size: 17pt; font-weight: 600; }
QLabel#appSub { color: #C7D2FE; font-size: 9pt; }
QLabel#clock { color: white; font-size: 16pt; font-weight: 600; }
QLabel#date { color: #C7D2FE; font-size: 9pt; }
QLabel#statValue { color: white; font-size: 18pt; font-weight: 700; }
QLabel#statCaption { color: #C7D2FE; font-size: 8.5pt; }
QFrame#statSeparator { background: rgba(255,255,255,45); border: none; }

QFrame#card { background: white; border: 1px solid #E2E8F0; border-radius: 10px; }
QFrame#card QLabel { background: transparent; }
QLabel#cardTitle { font-size: 11.5pt; font-weight: 600; }
QLabel#cardSub { color: #64748B; font-size: 9pt; }
QLabel#fieldLabel { color: #64748B; font-size: 8.5pt; font-weight: 600; }

QFrame#tileBlue, QFrame#tileGreen, QFrame#tileAmber, QFrame#tilePurple {
	background: white; border: 1px solid #E2E8F0; border-radius: 10px; }
QFrame#tileBlue { border-left: 5px solid #3B5BDB; }
QFrame#tileGreen { border-left: 5px solid #12B886; }
QFrame#tileAmber { border-left: 5px solid #F59F00; }
QFrame#tilePurple { border-left: 5px solid #7950F2; }
QFrame#tileBlue QLabel, QFrame#tileGreen QLabel, QFrame#tileAmber QLabel, QFrame#tilePurple QLabel {
	background: transparent; }
QLabel#tileValue { font-size: 20pt; font-weight: 700; }
QLabel#tileCaption { color: #64748B; font-size: 9pt; }

QPushButton { background: white; border: 1px solid #CBD5E1; border-radius: 7px;
	padding: 7px 16px; font-weight: 500; }
QPushButton:hover { background: #F1F5F9; border-color: #94A3B8; }
QPushButton:pressed { background: #E2E8F0; }
QPushButton#primary { background: #3B5BDB; color: white; border: 1px solid #3B5BDB; font-weight: 600; }
QPushButton#primary:hover { background: #2F4AC0; border-color: #2F4AC0; }
QPushButton#primary:pressed { background: #263C9E; }
QPushButton#danger { color: #E03131; background: #FFF5F5; border: 1px solid #FFC9C9; }
QPushButton#danger:hover { background: #FFE3E3; border-color: #FFA8A8; }

QTableWidget { background: white; alternate-background-color: #F8FAFD; border: 1px solid #E2E8F0;
	border-radius: 8px; gridline-color: transparent; selection-background-color: #DBE4FF;
	selection-color: #1E293B; outline: 0; }
QTableWidget::item { padding: 4px 10px; border: none; }
QTableWidget::item:selected { background: #DBE4FF; color: #1E293B; }
QHeaderView { background: transparent; }
QHeaderView::section { background: #F1F5F9; color: #475569; font-weight: 600; border: none;
	border-bottom: 1px solid #E2E8F0; padding: 8px 6px; font-size: 9pt; }
QTableCornerButton::section { background: #F1F5F9; border: none; }

QListWidget { background: white; border: 1px solid #E2E8F0; border-radius: 8px; padding: 4px; outline: 0; }
QListWidget { font-size: 9.5pt; }
QListWidget::item { padding: 7px 10px; border-radius: 6px; margin: 1px 0; }
QListWidget::item:hover { background: #F1F5F9; }
QListWidget::item:selected { background: #3B5BDB; color: white; }

QTextEdit { background: white; border: 1px solid #E2E8F0; border-radius: 8px; padding: 8px;
	font-family: Consolas; font-size: 10pt; selection-background-color: #DBE4FF; selection-color: #1E293B; }

QTabWidget::pane { border: none; background: transparent; }
QTabBar::tab { min-width: 96px; padding: 10px 18px; background: transparent; color: #64748B; font-weight: 600;
	border-bottom: 3px solid transparent; margin-right: 4px; }
QTabBar::tab:hover { color: #1E293B; }
QTabBar::tab:selected { color: #3B5BDB; border-bottom: 3px solid #3B5BDB; }

QStatusBar { padding-left: 10px; background: white; border-top: 1px solid #E2E8F0; color: #64748B; }
QStatusBar QLabel { color: #64748B; }
QMenuBar { background: white; border-bottom: 1px solid #E2E8F0; }
QMenuBar::item { padding: 7px 14px; background: transparent; }
QMenuBar::item:selected { background: #EEF2FF; color: #3B5BDB; }
QMenu { background: white; border: 1px solid #E2E8F0; padding: 6px; }
QMenu::item { padding: 7px 28px 7px 18px; border-radius: 5px; }
QMenu::item:selected { background: #EEF2FF; color: #3B5BDB; }
QMenu::separator { height: 1px; background: #E2E8F0; margin: 5px 8px; }

QScrollBar:vertical { width: 11px; background: transparent; margin: 2px; }
QScrollBar::handle:vertical { background: #CBD5E1; border-radius: 4px; min-height: 28px; }
QScrollBar::handle:vertical:hover { background: #94A3B8; }
QScrollBar:horizontal { height: 11px; background: transparent; margin: 2px; }
QScrollBar::handle:horizontal { background: #CBD5E1; border-radius: 4px; min-width: 28px; }
QScrollBar::handle:horizontal:hover { background: #94A3B8; }
QScrollBar::add-line, QScrollBar::sub-line { width: 0px; height: 0px; }
QScrollBar::add-page, QScrollBar::sub-page { background: transparent; }

QMessageBox { background: white; }
QMessageBox QPushButton { min-width: 80px; }
QToolTip { background: #1E293B; color: white; border: none; padding: 5px; }
"
	return cStyle

# "#RRGGBB" -> qColor
func RA_Color cHex, nAlpha
	oColor = new qColor()
	oColor.setRgb(dec(substr(cHex, 2, 2)), dec(substr(cHex, 4, 2)), dec(substr(cHex, 6, 2)), nAlpha)
	return oColor

func RA_Font cFamily, nSize, lBold
	if lBold
		return new qFont(cFamily, nSize, 75, 0)
	ok
	return new qFont(cFamily, nSize, 0, 0)

# the logo : a rounded blue square with three stacked "servers"
func RA_LogoPixmap nSize
	oPix = new qPixmap2(128, 128)
	oPix.fill(RA_Color("#FFFFFF", 0))
	oPainter = new qPainter()
	oPainter.begin(oPix)
	oPainter.setRenderHint(1, true)
	oNoPen = new qPen()
	oNoPen.setStyle(0)
	oPainter.setPen(oNoPen)
	oPainter.setBrush(RA_Brush("#3B5BDB"))
	oPainter.drawRoundedRect(4, 4, 120, 120, 28, 28, 0)
	oPainter.setBrush(RA_Brush("#FFFFFF"))
	for nY = 24 to 76 step 26
		oPainter.drawRoundedRect(26, nY, 76, 18, 7, 7, 0)
	next
	oPainter.setBrush(RA_Brush("#12B886"))
	for nY = 24 to 76 step 26
		oPainter.drawEllipse(84, nY + 4, 10, 10)
	next
	oPainter.endPaint()
	return oPix.scaled(nSize, nSize, 1, 1)

func RA_AppIcon
	return new qIcon(RA_LogoPixmap(64))

func RA_Brush cHex
	oBrush = new qBrush()
	oBrush.setStyle(1)
	oBrush.setColor(RA_Color(cHex, 255))
	return oBrush

func RA_Pen cHex, nWidth
	oPen = new qPen()
	oPen.setColor(RA_Color(cHex, 255))
	oPen.setWidth(nWidth)
	return oPen

# a QLabel with an object name (the stylesheet styles it by that name)
func RA_Label cText, cName
	oLabel = new qLabel(oMainWindow)
	oLabel.setText(cText)
	oLabel.setObjectName(cName)
	return oLabel

# a QPushButton, cName = "primary" | "danger" | "" (default look)
func RA_Button cText, cName, cEvent
	oButton = new qPushButton(oMainWindow)
	oButton.setText(cText)
	if cName != ""
		oButton.setObjectName(cName)
	ok
	oButton.setClickEvent(cEvent)
	return oButton

# a statistic shown in the header band (white value + light caption)
func RA_HeaderStat cCaption
	return new HeaderStat(cCaption)

# a statistic tile (big value + caption)
func RA_Tile cStyleName, cCaption
	return new Tile(cStyleName, cCaption)

# application wide default font
func RA_ApplyTheme oApplication
	oApplication.setFont(RA_Font("Segoe UI", 10, false))

# every top level window gets the stylesheet (its child widgets and dialogs inherit it)
func RA_Theme oWindow
	oWindow.setStyleSheet(RA_StyleSheet())

# A white rounded panel with a title, a sub title, optional buttons on the right
# of the title and a body (any widget or layout).
class Card

	oFrame
	oLayout
	oTitleRow
	oButtonsRow
	oTitle
	oSub

	func init cTitle, cSubTitle
		oFrame = new qFrame(oMainWindow, 0)
		oFrame.setObjectName("card")
		oLayout = new qVBoxLayout()
		oLayout.setContentsMargins(18, 14, 18, 16)
		oLayout.setSpacing(10)
		oFrame.setLayout(oLayout)

		oTitleRow = new qHBoxLayout()
		oTitleRow.setSpacing(8)
		oTextCol = new qVBoxLayout()
		oTextCol.setSpacing(0)
		oTitle = RA_Label(cTitle, "cardTitle")
		oSub = RA_Label(cSubTitle, "cardSub")
		oTextCol.addWidget(oTitle)
		oTextCol.addWidget(oSub)
		oTitleRow.addLayout(oTextCol)
		oTitleRow.addStretch(1)
		oLayout.addLayout(oTitleRow)

	func addButton oButton
		oTitleRow.addWidget(oButton)

	func addBody oWidget
		oLayout.addWidget(oWidget)
		oLayout.setStretchFactor(oWidget, 1)

	func addLayoutBody oBodyLayout
		oLayout.addLayout(oBodyLayout)

	func widget
		return oFrame

# a statistic of the header band
class HeaderStat

	oBox
	oValue

	func init cCaptionText
		oBox = new qWidget()
		oLay = new qVBoxLayout()
		oLay.setContentsMargins(0, 0, 0, 0)
		oLay.setSpacing(0)
		oBox.setLayout(oLay)
		oValue = RA_Label("0", "statValue")
		oValue.setAlignment(132)
		oCaption = RA_Label(cCaptionText, "statCaption")
		oCaption.setAlignment(132)
		oLay.addWidget(oValue)
		oLay.addWidget(oCaption)

	func setValue cText
		oValue.setText(cText)

	func widget
		return oBox

# a statistic tile (used by the result windows)
class Tile

	oFrame
	oValue
	oCaption

	func init cStyleName, cCaptionText
		oFrame = new qFrame(oMainWindow, 0)
		oFrame.setObjectName(cStyleName)
		oFrame.setFixedHeight(82)
		oLay = new qVBoxLayout()
		oLay.setContentsMargins(20, 10, 16, 10)
		oLay.setSpacing(0)
		oFrame.setLayout(oLay)
		oValue = RA_Label("0", "tileValue")
		oCaption = RA_Label(cCaptionText, "tileCaption")
		oLay.addWidget(oValue)
		oLay.addWidget(oCaption)

	func setValue cText
		oValue.setText(cText)

	func setCaption cText
		oCaption.setText(cText)

	func widget
		return oFrame
