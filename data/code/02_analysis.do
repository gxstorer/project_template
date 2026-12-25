********************************************************************************
****                                                                        ****
****                              Analysis                                  ****
****                                                                        ****
********************************************************************************

* What it does:   Makes every table and graph in the paper. This is a finished example.
* Uses:           data/working_data/cars_clean.dta
* Creates:        Tables in project/tables, and graphs in project/figures
*
* The blank version for your own project is do_file_template.do.

version 15

* This file needs the folder paths from 00_master.do
if "$table_dir" == "" {
    display as error "Run 00_master.do first. After that, you can run this file on its own until you close Stata."
    exit 198
}

set scheme cblind1

********************************************************************************
****                                                                        ****
****                         Set Macros                                     ****
****                                                                        ****
********************************************************************************

* Set General Output Formats ***************************************************
* These apply to the whole project.

    * The text size only changes in tables that use it in substitute(), like the "text" locals below.
    global      text            "\small"                                        // (Optional) Text size of tables.
    global      stars           "star(* .10 ** .05 *** .01)"                    // (Optional) Symbol, then the p-value.

* Set Summary Stats Formats ****************************************************

    * (Manual) Variables for the tables.
    global      stat_vars       "price mpg headroom trunk weight length turn displacement gear_ratio rep78"

    * The variable that splits your sample into two groups. They need to be coded as 0 and 1.
    global      stat_sample     "foreign"                                       // (Manual) The two groups to compare.

    * What the table options mean:
    *   replace     Writes over the file. Use append to add to the end of it instead.
    *   booktabs    The LaTeX table style, for Overleaf.
    *   label       Shows variable labels instead of variable names.
    *   compress    Makes the table narrower.
    *   nogaps      Removes the space between rows. Use gaps to add it.
    *   nonum       Hides the column numbers.

    global      stat_format     "replace booktabs label compress"               // (Optional) Summary statistics tables.
    * (Optional) Shows the mean with 1 decimal. For 2 decimals, change %7.1f to %7.2f.
    * collabels(none) hides the name of the statistic above each column.
    global      stat_cells      "nogaps collabels(none) cells(mean(fmt(%7.1f)))"

    global      balance_format  "replace booktabs label compress nogaps"        // (Optional) Balance tables.
    * (Optional) Shows the mean and standard deviation of each group, and then the difference between them.
    *   pattern()   Which columns show the number. 1 is yes, and 0 is no.
    *   fmt()       How many decimals. %7.2f is 2 decimals.
    *   label()     The name above the numbers.
    global      balance_cells   "cells("mean(pattern(1 1 0) fmt(%7.2f) label(Mean)) sd(pattern(1 1 0) fmt(%7.2f) label(Std. Dev.)) b(star pattern(0 0 1) fmt(%7.2f) label(Mean)) t(pattern(0 0 1) par fmt(%7.2f) label(T-Stat))") "


* Set Regression Formats *******************************************************

    global      reg_format      "replace booktabs nogaps label nonum"           // (Optional) Regression tables.

    global      reg_decimal     "b(2) se(2)"                                    // (Optional) How many decimals.

* Set Graph Formats ************************************************************

    global      graph_twoway    " "                                             // (Optional) Twoway graphs.

    global      graph_hist      "  "                                            // (Optional) Histograms and bar graphs.

    global      graph_export    " as(png)  name("Graph") replace "              // (Optional) File type for every graph.

    * Options that go after the comma in every regression, such as the type of standard errors.
    global      regression      "vce(cluster brand) "                           // (Optional) For every regression.


********************************************************************************
****                                                                        ****
****                              Local Macros                              ****
****                                                                        ****
********************************************************************************

* What each setting does. The tables and graphs use the same names, so you only have to learn them once.
*
*   label       The name of the file. It's also the name you use in LaTeX, such as \ref{reg_prices}.
*   title       The title of the table. For two lines, use "Line1" "Line2". \label{} lets LaTeX find the table.
*   columns     The name above each column, from left to right. Use "" if you don't want names.
*   cells       The name of the dependent variable, since "columns" replaces it.
*   coef        New names for your variables. Write the variable, and then "New Name".
*   groups      A heading above a group of variables. Write the first variable in the group, and then "Heading".
*               nolabel leaves the rest of that row blank.
*   text        Uses the text size that you set above.
*   SE          The type of standard errors, such as "Clustered". It's added to the note under the table.
*   footer      r2 adds the R-squared. substitute() adds the type of standard errors, and centers the note.
*               (NOTE) It also centers any other cells that are aligned to the left.
*   scalar      An extra row at the bottom. Write its name, and then its label. Fill it in with estadd.
*   legend      The order and names in the legend. Write the number, and then "name".
*   titles      The title of the graph and of each axis. Remove the ones you don't need.
*   xline       A vertical line. Set where it goes, its color, and its thickness. Use "" if you don't want one.
*   locals      Puts all of the settings together, so that the command stays short.

/*
* Summary Statistics Template **************************************************
    local       label       "table_summary"                                     // (Manual) Name of the file.

    local       title       "title("Line1" "Line2"\label{`label'})"             // (Manual) Title of the table.
    local       columns     "mtitles("Name1" "Name2" )"                         // (Manual) Name of each column.

    * (Manual) Headings in the table.
    local       groups      "refcat( var1 "\textbf{Group1}" var2 "\textbf{}", nolabel)"
    local       text        "substitute(centering "centering $text " )"         // (Optional) Text size.

    local       locals      " `title' `columns' `groups' `text' "               // Puts the settings together.

    eststo      clear
    eststo:     estpost sum     $stat_vars

    esttab      using       "$table_dir/`label'", $stat_format $stat_cells `locals'

    eststo clear

* Balance Testing Template *****************************************************

    local       label       "table_balance"                                     // (Manual) Name of the file.

    local       title       "title("Line1" "Line2"\label{`label'})"             // (Manual) Title of the table.
    * (Manual) Name of each column.
    local       columns     "mtitles("\textbf{Control}" "\textbf{Treatment}" "\textbf{Difference}") "
    * (Manual) Headings in the table.
    local       groups      "refcat( var1 "\textbf{Group1}" var2 "\textbf{}", nolabel)"
    local       text        "substitute(centering "centering $text " )"         // (Optional) Text size.

    local       locals      " `title' `columns' `groups' `text' "               // Puts the settings together.


    eststo      clear
    eststo:     estpost sum     $stat_vars      if $stat_sample == 0            // Column 1: the group coded as 0.
    eststo:     estpost sum     $stat_vars      if $stat_sample == 1            // Column 2: the group coded as 1.
    eststo:     estpost ttest   $stat_vars      , by($stat_sample ) unequal

    esttab      using       "$table_dir/`label'", $stars $balance_format $balance_cells `locals'
    eststo      clear

* Regression Table Template ****************************************************
* The settings are ready to use, and you can change any of them.

    local       label       "reg_"                                              // (Manual) Name of the file.

    local       title       "title("Line1" "Line2"\label{`label'})"             // (Manual) Title of the table.
    local       columns     "mtitles("\textbf{Name1}" "\textbf{Name2}" ) "      // (Manual) Name of each column.
    local       cells       "collabels("dependent_var")"                        // (Manual) Dependent variable.
    local       coef        "coeflabels( _cons "Constant" )"                    // (Optional) New variable names.
    * (Manual) Headings in the table.
    local       groups      "refcat( var1 "\textbf{Group1}" var2 "\textbf{}", nolabel)"

    local       SE          " "                                                 // (Optional) Type of standard errors.
    local       footer      "r2 substitute(Standard "`SE' standard" {l} {c})"   // (Optional) R-squared and the note.

    local       scalar      "scalars("e_name label")"                           // (Optional) Extra row at the bottom.

    local       locals      "`title' `columns' `cells' `coef' `groups' `footer' `scalar' "

    eststo clear
    * An example of a regression. Replace the names with your own variables.
    eststo:     reg     dependent_var   independent_var control_var1            , $regression
    estadd      local   FE      "NO"                                            // Fills in the extra row.

    esttab      using       "$table_dir/`label'", $reg_format $reg_decimal `locals'
    eststo clear


* Twoway Graph Template  *******************************************************

    local       label       "graph_"
    local       legend      "legend(order() span size(small) )"                 // (Manual) Order and names.
    local       titles      "title() xtitle() ytitle()"                         // (Manual) Graph and axis titles.
    local       xline       "xline(0.5, lcol(stone) lwidth(medthick))"          // (Manual) Vertical line.
    local       locals      "`legend' `titles' `xline'"                         // Puts the settings together.

    twoway      (scatter (Y-Var1)   (X-Var)     if (Condition)  ,   mcolor(edkblue) msymbol(diamond_hollow) msize(2-pt) sort) ///
                (line    (Y-Var2)   (X-Var)                     ,   lcol("187 0 0") lwidth(thick)) ///
                (lfitci      (Y-Var1)   (X-Var)     if (Condition)  ,   lcol(edkblue) lwidth(medthick)) ///
                ,  $graph_twoway `locals'

    graph       export      "$figure_dir/`label'.png"       ,   $graph_export

* Bar Graph Template  **********************************************************

    local       label       "graph_"
    local       legend      "legend(order() span size(small) color(white))"     // (Manual) Order and names.
    local       titles      "title() xtitle() ytitle()"                         // (Manual) Graph and axis titles.

    local       locals      " `legend'  `titles' "

    graph       bar (Y-Var1) (Y-Var2) (Y-Var3), over("X-Var") ///
                bar(1, color("103 71 54")) bar(2, color("235 188 78")) bar(3,color("187 0 0")) ///
                $graph_hist `locals'

    graph       export      "$figure_dir/`label'.png"       ,   $graph_export

*/
********************************************************************************
****                                                                        ****
****                              Clean Data                                ****
****                                                                        ****
********************************************************************************


    use "$work_dir/cars_clean.dta", clear                                       // Made by 01_clean.do


********************************************************************************
****                                                                        ****
****                              Balance Testing                           ****
****                                                                        ****
********************************************************************************


    local       label       "table_balance"                                     // (Manual) Name of the file.

    local       title       "title("Domestic vs. Foreign"\label{`label'})"      // (Manual) Title of the table.
    * (Manual) Name of each column.
    local       columns     "mtitles("\textbf{Domestic}" "\textbf{Foreign}" "\textbf{Difference}") "
    local       groups      " "                                                 // (Manual) Headings in the table.
    local       text        "substitute(centering "centering $text " )"         // (Optional) Text size.

    local       locals      " `title' `columns' `groups' `text' "               // Puts the settings together.


    eststo      clear
    eststo:     estpost sum     $stat_vars      if $stat_sample == 0            // Column 1: the group coded as 0.
    eststo:     estpost sum     $stat_vars      if $stat_sample == 1            // Column 2: the group coded as 1.
    eststo:     estpost ttest   $stat_vars      , by($stat_sample ) unequal

    esttab      using       "$table_dir/`label'", $stars $balance_format $balance_cells `locals'
    eststo      clear


********************************************************************************
****                                                                        ****
****                              Estimations                               ****
****                                                                        ****
********************************************************************************

* Car Prices Regression ********************************************************

    local       label       "reg_prices"                                        // (Manual) Name of the file.

    local       title       "title("Car Prices"\label{`label'})"                // (Manual) Title of the table.
    * (Manual) Name of each column.
    local       columns     "mtitles("\textbf{Model (1)}" "\textbf{Model (2)}" "\textbf{Model (3)}" ) "
    local       cells       "collabels("price")"                                // (Manual) Dependent variable.
    local       coef        "coeflabels( _cons "Constant" )"                    // (Optional) New variable names.
    local       groups      "refcat( foreign "\textbf{Controls}", nolabel)"     // (Manual) Headings in the table.

    local       SE          "Clustered"                                         // (Optional) Type of standard errors.
    local       footer      "r2 substitute(Standard "`SE' standard" {l} {c})"   // (Optional) R-squared and the note.

    local       scalar      "scalars("brand_fe Brand effects")"                 // (Optional) Extra row at the bottom.

    local       locals      "`title' `columns' `cells' `coef' `groups' `footer' `scalar' "

    eststo clear

    eststo:     reg     price mpg, $regression
    estadd      local   brand_fe    "No"
    eststo:     reg     price mpg foreign headroom trunk weight length, $regression
    estadd      local   brand_fe    "No"

    * Model 3 compares cars within the same brand. A brand is either domestic or foreign, so the brand effects already
    * account for "foreign", and it's left out. reghdfe also drops any brand that has only one car, so there are
    * fewer observations.
    eststo:     reghdfe price mpg headroom trunk weight length, $regression absorb(brand)
    estadd      local   brand_fe    "Yes"

    esttab      using       "$table_dir/reg_prices_1"   , replace tex title(Car Prices: No Format)

    esttab      using       "$table_dir/reg_prices_2"   , replace tex title(Car Prices: Simple Format) ///
                                                          label star(* .10 ** .05 *** .01) b(2) se(2) r2

    esttab      using       "$table_dir/reg_prices_3"   , replace tex title(Car Prices: Functionable Format) ///
                                                          label star(* .10 ** .05 *** .01) b(2) se(2) r2 ///
                                                          mtitles("Model (1)" "Model (2)" "Model (3)") collabels("price") coeflabels( _cons "Constant" ) ///
                                                          refcat( foreign "Controls", nolabel) substitute(Standard "Clustered standard") nogaps nonum

    esttab      using       "$table_dir/reg_prices_4"   , replace booktabs title(Car Prices: Booktabs Format) ///
                                                          label star(* .10 ** .05 *** .01) b(2) se(2) r2 ///
                                                          mtitles("Model (1)" "Model (2)" "Model (3)") collabels("price") coeflabels( _cons "Constant" ) ///
                                                          refcat( foreign "Controls", nolabel) substitute(Standard "Clustered standard") nogaps nonum

    esttab      using       "$table_dir/reg_prices_5"   , replace booktabs title(Car Prices: Complete Format\label{reg_prices_5}) ///
                                                          label star(* .10 ** .05 *** .01) b(2) se(2) r2 ///
                                                          mtitles("\textbf{Model (1)}" "\textbf{Model (2)}" "\textbf{Model (3)}" ) collabels("price") ///
                                                          coeflabels( _cons "Constant" ) refcat( foreign "\textbf{Controls}", nolabel) substitute(Standard "`SE' standard" {l} {c}) nogaps nonum

    esttab      using       "$table_dir/`label'", $stars $reg_format $reg_decimal `locals'
    eststo clear


* Bar graph ********************************************************************

    local       label       "graph_repair_prices"
    local       legend      "legend(off)"                                       // (Manual) Order and names.
    * (Manual) Graph and axis titles.
    local       titles      "title("Domestic vs. Foreign, by number of repairs") "
    * "vars" isn't in the template. I added it for this graph, so it's also in "locals" below.
    local       vars        "asyvar showyvars"
    local       locals      " `legend'  `titles' `vars' "

    graph       bar         price,       over(rep78) over(foreign)  $graph_hist `locals'

    graph       export      "$figure_dir/`label'.png"       ,   $graph_export

* Twoway Graph *****************************************************************

    local       label       "graph_twoway"
    * (Manual) Order and names.
    local       legend      "legend(order(1 "Domestic" 2 "95% CI" 3 "Domestic fitted" 4 "Foreign" 5 "95% CI" 6 "Foreign fitted" ) span size(small) )"
    local       titles      "title("Price over MPG") ytitle("Price")"           // (Manual) Graph and axis titles.
    local       xline       " "                                                 // (Manual) Vertical line.
    local       locals      "`legend' `titles' `xline'"                         // Puts the settings together.

    * "make" keeps cars with the same mileage in the same order every time.
    sort        mpg make
    twoway      (scatter    price   mpg     if foreign == 0 ,   msymbol(circle) mcolor(edkblue) ) ///
                (lfitci     price   mpg     if foreign == 0 ,   fcolor(%50) clcolor(edkblue) ) ///
                (scatter    price   mpg     if foreign == 1 ,   msymbol(circle) mcolor("187 0 0") ) ///
                (lfitci     price   mpg     if foreign == 1 ,   fcolor(%50) clcolor("187 0 0") )    ///
                ,  $graph_twoway `locals'

    graph       export      "$figure_dir/`label'.png"       ,   $graph_export

