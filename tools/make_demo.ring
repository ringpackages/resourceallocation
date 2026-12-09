# Creates Database/demo_datacenter.dbf : a small data center with servers of
# different sizes, named users and VM requests (creation, growth, shrink,
# usage, time spent) designed so that the algorithms and the consolidation
# modes give DIFFERENT results in the All Results chart.
#
#   ring tools/make_demo.ring
#   ring tools/evaluate.ring Database/demo_datacenter.dbf

load "dbflib.ring"

cFile = "Database/demo_datacenter.dbf"

# [ID, CPU GHz, Memory GB, Storage GB, Bandwidth MBps, VM counter]
aServers = [
	["1", "16", "64", "2000", "1000", "0"],
	["2", "8", "32", "1000", "500", "0"],
	["3", "8", "32", "1000", "500", "0"],
	["4", "4", "16", "500", "250", "0"],
	["5", "4", "16", "500", "250", "0"]
]

# [ID, name, max VMs, max CPU, max memory, max storage, max bandwidth, max hours]
aUsers = [
	["1", "Grace", "2", "16", "32", "800",  "400", "720"],
	["2", "Alice", "3", "16", "64", "1000", "500", "720"],
	["3", "Bruno", "2", "8",  "32", "500",  "300", "720"],
	["4", "Chen",  "2", "16", "64", "1000", "500", "120"],
	["5", "Dina",  "2", "8",  "32", "500",  "200", "24"],
	["6", "Farid", "1", "4",  "16", "200",  "100", "48"]
]

# [ID, server, user, CPU, memory, storage, bandwidth, description]
# The Time spent rows make time pass : Dina's VM (Max Hours 24) is released after the first day and Farid's VM
# (Max Hours 48) after the second one, so VM 7, created after the first day, can use the freed capacity.
aVMs = [
	["1", "Not-Determined", "Grace", "12", "24", "400", "300", "Create Request"],
	["2", "Not-Determined", "Alice", "4",  "16", "200", "100", "Create Request"],
	["3", "Not-Determined", "Bruno", "2",  "8",  "100", "50",  "Create Request"],
	["4", "Not-Determined", "Chen",  "4",  "16", "300", "150", "Create Request"],
	["5", "Not-Determined", "Dina",  "1",  "4",  "50",  "20",  "Create Request"],
	["6", "Not-Determined", "Farid", "2",  "12", "100", "80",  "Create Request"],
	["2", "Not-Determined", "Alice", "6",  "20", "200", "100", "Update Request"],
	["4", "Not-Determined", "Chen",  "2",  "8",  "300", "100", "Update Request"],
	["6", "Not-Determined", "Farid", "2",  "12", "100", "80",  "VM Usage"],
	["---", "---", "---", "---", "---", "---", "---", "Time spent (1) Days"],
	["7", "Not-Determined", "Bruno", "4",  "16", "200", "100", "Create Request"],
	["---", "---", "---", "---", "---", "---", "---", "Time spent (1) Days"]
]

aStructure = [ ["RecType", "N", 3, 0] ]
for x = 1 to 12
	aStructure + ["F" + x, "C", 50, 0]
next

if fexists(cFile)
	remove(cFile)
ok
oDbf = new DBFFile
oDbf.create(cFile, aStructure)
addRows(oDbf, 1, aServers)
addRows(oDbf, 2, aUsers)
addRows(oDbf, 3, aVMs)
oDbf.close()
see "created " + cFile + " : " + len(aServers) + " servers, " + len(aUsers) + " users, " + len(aVMs) + " VM requests" + nl

func addRows oDbf, nRecType, aRows
	for aRow in aRows
		oDbf.append()
		oDbf.replace("RecType", nRecType)
		for x = 1 to len(aRow)
			oDbf.replace("F" + x, aRow[x])
		next
	next
