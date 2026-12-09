# Almost-Worst-Fit Decreasing algorithm
# The VM is placed on the server that has the second most free resources.

class AWFDClass from AlgorithmWindow

	cObjectName = "oAWFD"
	cWindowTitle = "Almost-Worst-Fit Decreasing (AWFD)"

	func candidateServers
		nServer = findAlmostWorstFit()
		if nServer != 0
			return [nServer]
		ok
		return []
