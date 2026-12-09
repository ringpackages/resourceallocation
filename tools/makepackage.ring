# Builds package/resourceallocation.zip : the files of applications/resourceallocation with the paths they have inside the Ring folder.
#
# The project is laid out like the Ring folder, so the zip keeps the paths of the repository :
#	applications/resourceallocation/	the application, the demo data files, the tests
# RingPM copies this one zip into ring/package (one file instead of many) and setup.ring extracts it into the Ring folder.
# Run it again whenever the application changes :
#     ring tools/makepackage.ring
load "ziplib.ring"

C_ROOT = "applications/resourceallocation"
aNotDistributed = ["autotype.ring", "type_dialogs.ring", "type_unsaved.ring", "test_dialogs.ring", "test_unsaved.ring", "fix_samples.ring", "show_demo.ring"]

func main

	# the root of the project : the folder above this program
	cProgram = substr(sysargv[2], "\", "/")
	nSlash = 0
	nProgramLen = len(cProgram)
	for nChar = 1 to nProgramLen
		if cProgram[nChar] = "/" { nSlash = nChar }
	next
	if nSlash > 0
		chdir(left(cProgram, nSlash - 1) + "/..")
	else
		chdir("..")
	ok
	if not direxists(C_ROOT)
		? "No folder " + C_ROOT + " : run this program from the project"
		return
	ok
	aFiles = []
	collectFiles(C_ROOT, aFiles)
	aFiles = sort(aFiles)
	if not direxists("package")
		systemSilent("mkdir package")
	ok
	cTarget = "package/resourceallocation.zip"
	if fexists(cTarget)
		remove(cTarget)
	ok
	oZip = zip_openfile(cTarget, "w")
	# the folders first : the extractor of RingZip needs them
	for cFolder in folderList(aFiles)
		zip_entry_open(oZip, cFolder)
		zip_entry_close(oZip)
	next
	for cFile in aFiles
		zip_entry_open(oZip, cFile)
		zip_entry_fwrite(oZip, cFile)
		zip_entry_close(oZip)
	next
	zip_close(oZip)
	nBytes = len(read(cTarget))
	? "" + len(aFiles) + " files, " + (floor(nBytes / 102.4 + 0.5) / 10) + " KB -> " + currentdir() + "/" + cTarget

# Every file under cFolder, without the generated ones (screenshots of the self test, test outputs, temp folders)
func collectFiles cFolder, aFiles
	for aItem in dir(cFolder)
		cName = aItem[1]
		if cName = "." or cName = ".." or cName = "shots" or left(cName, 1) = "_" { loop }
		cPath = cFolder + "/" + cName
		if aItem[2]
			collectFiles(cPath, aFiles)
		else
			if right(cName, 5) = ".xlsx" or right(cName, 5) = "_temp" { loop }
			# the tools that drive the dialogs with CFFI (testing only, not distributed)
			if cFolder = C_ROOT + "/tools" and find(aNotDistributed, cName) > 0 { loop }
			aFiles + cPath
		ok
	next

# Every folder that holds a file, with the folders above it : "a/b/c.txt" gives "a/" and "a/b/", sorted
func folderList aFiles
	aSeen = []
	aFolders = []
	for cFile in aFiles
		nFileLen = len(cFile)
		for nChar = 1 to nFileLen
			if cFile[nChar] = "/"
				cFolder = left(cFile, nChar)
				if find(aSeen, cFolder) = 0
					aSeen + cFolder
					aFolders + cFolder
				ok
			ok
		next
	next
	return sort(aFolders)

func systemSilent cCmd
	if isWindows()
		system(cCmd + " >nul 2>nul")
	else
		system(cCmd + " > /dev/null")
	ok
