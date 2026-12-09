# Worst-Fit Decreasing algorithm (converted from WFD.PRG)
# The VM is placed on the server that has the most free resources.

class WFDClass from AlgorithmWindow

	cObjectName = "oWFD"
	cWindowTitle = "Worst-Fit Decreasing (WFD)"

	func candidateServers
		nServer = findWorstFit()
		if nServer != 0
			return [nServer]
		ok
		return []
