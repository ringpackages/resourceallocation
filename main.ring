# ringpm run resourceallocation : starts the application (installed in ring/applications/resourceallocation)

func main
	? "ResourceAllocation : resource allocation for cloud applications"
	? "The application : ring/applications/resourceallocation"
	? "Starting the application"
	cDir = CurrentDir()
	chdir(exefolder() + "../applications/resourceallocation")
	system('"' + exefilename() + '" main.ring')
	chdir(cDir)
