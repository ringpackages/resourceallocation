# Minimal dBase III (.dbf) reader/writer.
# The original program stored its data in a DBF file created with Harbour:
#   RecType N(3), F1..F12 C(50)
# This class reads and writes exactly that layout, so the files in the
# Database folder (created by the original program) can be opened here too.

class DbfFile

	# field definitions: [ [name, type, length, decimals], ... ]
	aFields = []
	# records: list of lists of strings (one per field)
	aRecords = []

	# ---- little endian helpers ----
	func le2 nValue
		return char(nValue % 256) + char(floor(nValue / 256) % 256)

	func le4 nValue
		return char(nValue % 256) + char(floor(nValue / 256) % 256) +
			   char(floor(nValue / 65536) % 256) + char(floor(nValue / 16777216) % 256)

	func rd2 cData, nPos
		return ascii(cData[nPos]) + ascii(cData[nPos+1]) * 256

	func rd4 cData, nPos
		return ascii(cData[nPos]) + ascii(cData[nPos+1]) * 256 +
			   ascii(cData[nPos+2]) * 65536 + ascii(cData[nPos+3]) * 16777216

	# ---- the structure used by the program ----
	func useProgramStructure
		aFields = [ ["RecType", "N", 3, 0] ]
		for x = 1 to 12
			aFields + ["F" + x, "C", 50, 0]
		next
		aRecords = []

	# add a record: nRecType plus up to 12 values
	func addRecord nRecType, aValues
		aRec = [ "" + nRecType ]
		for x = 1 to 12
			if x <= len(aValues)
				aRec + ("" + aValues[x])
			else
				aRec + ""
			ok
		next
		aRecords + aRec

	# ---- write ----
	func save cFileName
		nFields = len(aFields)
		nHeaderLen = 32 + nFields * 32 + 2     # same layout Harbour/Clipper wrote
		nRecLen = 1
		for aF in aFields
			nRecLen += aF[3]
		next
		aDate = date()                          # dd/mm/yyyy
		nYY = number(right(aDate, 4)) - 1900
		nMM = number(substr(aDate, 4, 2))
		nDD = number(left(aDate, 2))

		cHeader = char(3) + char(nYY % 256) + char(nMM) + char(nDD) +
				  le4(len(aRecords)) + le2(nHeaderLen) + le2(nRecLen) +
				  copy(char(0), 20)
		for aF in aFields
			cName = aF[1]
			cName = cName + copy(char(0), 11 - len(cName))
			cHeader += cName + aF[2] + copy(char(0), 4) + char(aF[3]) + char(aF[4]) +
					   copy(char(0), 14)
		next
		cHeader += char(13) + char(0)

		cBody = ""
		for aRec in aRecords
			cBody += " "                         # not deleted
			for x = 1 to nFields
				cValue = aRec[x]
				nLen = aFields[x][3]
				if len(cValue) > nLen
					cValue = left(cValue, nLen)
				ok
				if aFields[x][2] = "N"
					cBody += copy(" ", nLen - len(cValue)) + cValue
				else
					cBody += cValue + copy(" ", nLen - len(cValue))
				ok
			next
		next
		cBody += char(26)

		fp = fopen(cFileName, "wb")
		if fp = NULL
			return false
		ok
		fwrite(fp, cHeader + cBody)
		fclose(fp)
		return true

	# ---- read ----
	func loadFile cFileName
		aFields = []
		aRecords = []
		if not fexists(cFileName)
			return false
		ok
		cData = read(cFileName)
		if len(cData) < 33
			return false
		ok
		nRecords = rd4(cData, 5)
		nHeaderLen = rd2(cData, 9)
		nRecLen = rd2(cData, 11)

		# field descriptors, they end with the byte 13
		nPos = 33
		while nPos < nHeaderLen and ascii(cData[nPos]) != 13
			cName = ""
			for x = 0 to 10
				nCh = ascii(cData[nPos + x])
				if nCh = 0
					exit
				ok
				cName += char(nCh)
			next
			cType = cData[nPos + 11]
			nLen = ascii(cData[nPos + 16])
			nDec = ascii(cData[nPos + 17])
			aFields + [cName, cType, nLen, nDec]
			nPos += 32
		end

		# records
		nPos = nHeaderLen + 1
		for nRec = 1 to nRecords
			if nPos + nRecLen - 1 > len(cData)
				exit
			ok
			if cData[nPos] != "*"                # skip deleted records
				aRec = []
				nField = nPos + 1
				for aF in aFields
					aRec + substr(cData, nField, aF[3])
					nField += aF[3]
				next
				aRecords + aRec
			ok
			nPos += nRecLen
		next
		return true

	# index (1-based) of a field by name, 0 if not found
	func fieldIndex cName
		for x = 1 to len(aFields)
			if upper(aFields[x][1]) = upper(cName)
				return x
			ok
		next
		return 0
