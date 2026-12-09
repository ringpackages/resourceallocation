# Resource Allocation for Cloud Applications

A cloud resource allocation application written in the Ring programming language (RingQt).

It places the virtual machine (VM) requests of the users on physical servers with five algorithms -
Linear Programming (LP), First-Fit Decreasing (FFD), Best-Fit Decreasing (BFD), Worst-Fit Decreasing (WFD)
and Almost-Worst-Fit Decreasing (AWFD) - using static consolidation, dynamic consolidation and dynamic
consolidation with migration control, then compares the number of physical servers and migrations.

Features :

* Servers, users (SLA limits) and VM requests in editable tables, with input validation (min/max, no empty values)
* SLA enforcement : requests above the limits of the user are refused
* Time spent requests : a VM is released when its running time reaches the Max Hours of its user
* All Results : every algorithm with every consolidation mode, summary table and chart
* Undo / Redo, unsaved changes protection
* Save / Restore of the data in DBF files (DBFLib) - a demo file is included
* Report of the results as PDF, HTML or CSV, with preview and print (ReportLib)

![Resource Allocation - Shot1](images/resourceallocation.png)

![Resource Allocation - Shot2](images/resourceallocation2.png)

![Resource Allocation - Shot3](images/resourceallocation3.png)

The report of the results (PDF, HTML or CSV) and the print preview:

![Resource Allocation - Report](images/report.png)

![Resource Allocation - Print preview](images/report_preview.png)

## Install

    ringpm install resourceallocation from ringpackages

## Run

    ringpm run resourceallocation

Open `Database/demo_datacenter.dbf` (File > Restore) and click All Results.

## Build the package

    ring tools/makepackage.ring
