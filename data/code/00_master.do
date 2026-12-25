********************************************************************************
****                                                                        ****
****                              Master Do-File                            ****
****                                                                        ****
********************************************************************************

* What it does:   Runs the other do-files in order, to recreate every table and graph in the paper.
* Uses:           Everything in data/original_data
* Creates:        The clean data in data/working_data, tables in project/tables, and graphs in project/figures
*
* Before it starts, it finds your project folder and checks that you have the packages you need.

clear all
* This makes newer versions of Stata run the code the same way. You need Stata 15 or newer.
version 15
capture log close
macro drop project

********************************************************************************
****                                                                        ****
****                              Project Folder                            ****
****                                                                        ****
********************************************************************************

* (Required) Each person fills in ONE of the blocks below, once, and leaves the others alone.
*
*   1. Type this in Stata to see your username:   display c(username)
*   2. Replace "username1" with your username.
*   3. Replace "X" with the full path to your project folder (the one that holds main.tex).
*      On Windows, use forward slashes, like "C:/Users/name/my_project".
*
* Stata uses the path that matches your username, so nobody has to change anyone else's.


* Person 1
if c(username) == "username1" global project "X"


* Person 2
if c(username) == "username2" global project "X"


* Person 3
if c(username) == "username3" global project "X"


* Stop with a clear message if the folder isn't set up yet
if "$project" == "" {
    display as error "Stata doesn't know where your project folder is."
    display as error "Open 00_master.do and fill in one of the blocks under Project Folder."
    display as error "Your username is: `c(username)'"
    exit 198
}

capture cd "$project"
if _rc {
    display as error "Stata can't find this folder: $project"
    display as error "Check the path next to your username in 00_master.do."
    exit 601
}

capture confirm file "main.tex"
if _rc {
    display as error "main.tex isn't in this folder: $project"
    display as error "The path in 00_master.do should be the folder that holds main.tex."
    exit 601
}

* Every other path starts from the project folder
global  data_dir    "data/original_data"                                        // The original data. Never save here.
global  work_dir    "data/working_data"                                         // Data that your code creates.
global  table_dir   "project/tables"                                            // Tables for the paper.
global  figure_dir  "project/figures"                                           // Graphs for the paper.

********************************************************************************
****                                                                        ****
****                              Packages                                  ****
****                                                                        ****
********************************************************************************

* Checks for each package, and tells you what to install if any are missing
local missing ""

capture which esttab
if _rc local missing "`missing' estout"

capture findfile scheme-cblind1.scheme
if _rc local missing "`missing' schemepack"

foreach package in reghdfe ftools require {
    capture which `package'
    if _rc local missing "`missing' `package'"
}

if "`missing'" != "" {
    display as error "You need to install these packages first. Copy these lines into Stata, then run this file again:"
    foreach package of local missing {
        display as error "    ssc install `package'"
    }
    exit 199
}

********************************************************************************
****                                                                        ****
****                              Run Everything                            ****
****                                                                        ****
********************************************************************************

* The log is a record of everything that Stata did. It stays on your computer, and isn't uploaded to GitHub.
log using "$work_dir/master_log.log", replace text

do "data/code/01_clean.do"                                                      // original_data  ->  working_data
do "data/code/02_analysis.do"                                                   // working_data   ->  tables and figures

log close

display "Done. Your tables are in $table_dir, and your graphs are in $figure_dir."
