# Installing the package = extracting one zip file into the Ring folder (faster than copying many files)
#	applications/resourceallocation/		the application, the sample networks and the tests
load "stdlibcore.ring"
load "ziplib.ring"

func main
	? "Extracting File : resourceallocation.zip"
	cDir = CurrentDir()
	chdir(exefolder() + "../package")
	zip_extract_allfiles("resourceallocation.zip", "..")
	remove("resourceallocation.zip")
	chdir(cDir)
