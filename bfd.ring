# Best-Fit Decreasing algorithm
# The VM is placed on the server that will have the least free resources left.

class BFDClass from AlgorithmWindow

	cObjectName = "oBFD"
	cWindowTitle = "Best-Fit Decreasing (BFD)"

	func candidateServers
		nServer = findBestFit()
		if nServer != 0
			return [nServer]
		ok
		return []
