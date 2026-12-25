********************************************************************************
****                                                                        ****
****                              Data Cleaning                             ****
****                                                                        ****
********************************************************************************

* What it does:   Checks the original data, and gets it ready for the analysis.
* Uses:           data/original_data/example_cars.csv
* Creates:        data/working_data/cars_clean.dta
*
* The original file never changes, so you can always start over.

version 15

* This file needs the folder paths from 00_master.do
if "$data_dir" == "" {
    display as error "Run 00_master.do first. After that, you can run this file on its own until you close Stata."
    exit 198
}

* Open the original data *******************************************************

import delimited using "$data_dir/example_cars.csv", clear varnames(1)          // (Manual) Use your own data file.

* Check the data ***************************************************************

* These lines stop the do-file if something is wrong, so that a problem in the data doesn't end up in your paper.
isid    make                                                                    // Every car appears only once
assert  price > 0 & !missing(price)                                             // Every car has a price
assert  inlist(foreign, "Domestic", "Foreign")                                  // There are no misspelled groups

* Create variables *************************************************************

* Turn the text into a 0/1 variable. The balance table needs the groups coded this way.
rename      foreign     origin
generate    foreign     = (origin == "Foreign")
label define    origin  0 "Domestic" 1 "Foreign"
label values    foreign origin
drop        origin

* Split the name of the car into the brand and the model
split       make,       gen(make_)
encode      make_1,     gen(brand)
replace     make_2  =   make_2 + make_3
encode      make_2,     gen(model)
drop        make_1 make_2 make_3

* Label variables **************************************************************

* esttab uses these labels as the row names in your tables
label variable  make            "Make and model"
label variable  price           "Price"
label variable  mpg             "Mileage (mpg)"
label variable  rep78           "Repair record 1978"
label variable  headroom        "Headroom (in.)"
label variable  trunk           "Trunk space (cu. ft.)"
label variable  weight          "Weight (lbs.)"
label variable  length          "Length (in.)"
label variable  turn            "Turn circle (ft.)"
label variable  displacement    "Displacement (cu. in.)"
label variable  gear_ratio      "Gear ratio"
label variable  foreign         "Car origin"
label variable  brand           "Brand"
label variable  model           "Model"

* Show commas in large numbers
format price weight %8.0gc

* Save the clean data **********************************************************

save "$work_dir/cars_clean.dta", replace
