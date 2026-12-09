# AutoTyper : types text and presses keys in the window that has the focus,
# one key at a time. A standalone helper (a library for scripts), it is NOT
# part of the program : run it as a separate Ring process.
#
# It calls the Windows API (user32.dll / kernel32.dll) through the CFFI library.
#
# Example :
#
#   load "tools/autotype.ring"
#   oTyper = new AutoTyper()
#   oTyper.waitWindow("Restore data", 10000)     # wait until a window with this title is in front
#   oTyper.typeText("C:\data\test9.dbf")         # typed character by character
#   oTyper.pressEnter()

# the CFFI library is a RingPM package
loadlib("B:/ring/tools/ringpm/packages/ring-cffi/ring_cffi.dll")
load "B:/ring/tools/ringpm/packages/ring-cffi/src/cffi.ring"

# virtual key codes
VK_RETURN = 13
VK_ESCAPE = 27
VK_TAB = 9
VK_SHIFT = 16

# keybd_event flags
KEYEVENTF_KEYUP = 2

class AutoTyper

	nInterval = 70               # milliseconds between two typed characters
	lLog = true

	pUser32
	pKernel32
	oKeyEvent
	oVkKeyScan
	oGetForeground
	oGetWindowText
	oSleep

	func init
		pUser32 = cffi_load("user32.dll")
		pKernel32 = cffi_load("kernel32.dll")
		oKeyEvent = cffi_func(pUser32, "keybd_event", "void", ["int", "int", "uint", "ptr"])
		oVkKeyScan = cffi_func(pUser32, "VkKeyScanA", "short", ["int"])
		oGetForeground = cffi_func(pUser32, "GetForegroundWindow", "ptr", [])
		oGetWindowText = cffi_func(pUser32, "GetWindowTextA", "int", ["ptr", "ptr", "int"])
		oSleep = cffi_func(pKernel32, "Sleep", "void", ["uint"])

	# pause (milliseconds)
	func wait nMilliseconds
		cffi_invoke(oSleep, nMilliseconds)

	# Waits until the window in front has cTitle in its title.
	# Returns true, or false when nTimeout milliseconds passed.
	func waitWindow cTitle, nTimeout
		log("waiting for a window titled '" + cTitle + "'")
		nWaited = 0
		while nWaited < nTimeout
			cFound = foregroundTitle()
			if substr(lower(cFound), lower(cTitle)) > 0
				log("found : " + cFound)
				return true
			ok
			wait(100)
			nWaited += 100
		end
		log("TIMEOUT waiting for '" + cTitle + "'")
		return false

	func foregroundTitle
		hWnd = cffi_invoke(oGetForeground)
		pBuffer = cffi_new("char", 256)
		cffi_invoke(oGetWindowText, hWnd, pBuffer, 256)
		return cffi_tostring(pBuffer)

	# type a text, one character at a time
	func typeText cText
		log("typing : " + cText)
		for x = 1 to len(cText)
			sendChar(cText[x])
			wait(nInterval)
		next

	func pressKey nVirtualKey
		cffi_invoke(oKeyEvent, nVirtualKey, 0, 0, 0)
		cffi_invoke(oKeyEvent, nVirtualKey, 0, KEYEVENTF_KEYUP, 0)

	func pressEnter
		log("Enter")
		pressKey(VK_RETURN)

	func pressEscape
		log("Escape")
		pressKey(VK_ESCAPE)

	# one character : VkKeyScan gives the virtual key (low byte) and the Shift state (bit 8)
	func sendChar cChar
		nScan = cffi_invoke(oVkKeyScan, ascii(cChar))
		if nScan = -1
			return
		ok
		nVirtualKey = nScan % 256
		lShift = floor(nScan / 256) % 2
		if lShift
			cffi_invoke(oKeyEvent, VK_SHIFT, 0, 0, 0)
		ok
		pressKey(nVirtualKey)
		if lShift
			cffi_invoke(oKeyEvent, VK_SHIFT, 0, KEYEVENTF_KEYUP, 0)
		ok

	func log cText
		if lLog
			see "[AutoTyper] " + cText + nl
		ok
