# Linear Programming algorithm (converted from LP.PRG)
# Every server that can host the VM creates a new solution, so all the
# possible allocations are explored and the best one is selected at the end.

class LPClass from AlgorithmWindow

	cObjectName = "oLP"
	cWindowTitle = "Linear Programming"

	func candidateServers
		aList = []
		for x2 = 1 to len(aServers)
			loadServerData(x2)
			if checkVMBind2Server()
				aList + x2
			ok
		next
		return aList
