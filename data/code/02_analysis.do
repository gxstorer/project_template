********************************************************************************
****                                                                        ****
****                              Analysis                                  ****
****                                                                        ****
********************************************************************************

* Makes every table and graph in the paper from the clean data.
* This is a finished example. The blank version for your own project is do_file_template.do.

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

* Set General Output Formats *************************************************** // Set of commands that will be applied to entire project. 
	
	global  	text 			"\small"	    								// (Optional) Setting the text size of tables. Needs to be included into 
//                                                                              // the substitute() command in order to work. See locals for example.
	global 		stars			"star(* .10 ** .05 *** .01)"					// (Optional) To change, order within goes: (symbol) (value) ...

* Set Summary Stats Formats ****************************************************	

	global 		stat_vars 		"price mpg headroom trunk weight length turn displacement gear_ratio rep78"    // (Manual) // Variables used in summary statistics
	
	global 		stat_sample		"foreign" 								        // (Manual) // Enter variable of sample population that you want to compare.

    global 		stat_format 	"replace booktabs label compress"				// (Optional) For summary statistic tables.
//                                                                                          	"replace"/"append" = overwrite the file, or add to the end of it, 
//                                                                                           	"label" = use of var labels instead of var names,  
// 																							    "compress" = table width, 
//                                                                                              "nogaps"/"gaps" = table height, 
//                                                                                              "booktabs" = Overleaf LaTeX table format.	
	global 		stat_cells		"nogaps collabels(none) cells(mean(fmt(%7.1f)))" // (Optional)  Default format is 7 digit max, with 1 decimal point. 
//                                                                              To change decimal point, change the "1" value to desired decimal point number.
// 																				Collabels removes the statistic label from each column.		
	
	global 		balance_format 	"replace booktabs label compress nogaps"		// (Optional) For balance testing tables.   
//                                                                                          	"replace"/"append" = overwrite the file, or add to the end of it, 
//                                                                                              "label" = use of var labels instead of var names,  
// 																							    "compress" = table width, 
//                                                                                              "nogaps"/"gaps" = table height, 
//                                                                                              "booktabs" = Overleaf LaTeX table format.		
	global 		balance_cells	"cells("mean(pattern(1 1 0) fmt(%7.2f) label(Mean)) sd(pattern(1 1 0) fmt(%7.2f) label(Std. Dev.)) b(star pattern(0 0 1) fmt(%7.2f) label(Mean)) t(pattern(0 0 1) par fmt(%7.2f) label(T-Stat))") "          
//	                                                                            // (Optional) Table default will display mean & sd for the two samples that
//                                                                              are being compared, with the 3rd model being the difference between samples. 
// 																				   pattern() determines if given stat is to be displayed in a particular model.
//                 																   label()   manually labels each column.
//                                                                                 fmt()     formats cells to 2 decimal points.	


* Set Regression Formats *******************************************************

	global 		reg_format   	"replace booktabs nogaps label nonum"        // (Optional) For regression output tables. Same as previous format macros.
		
	global 		reg_decimal 	"b(2) se(2)"									// (Optional) Typically, 2 decimal points is preferred.

* Set Graph Formats ************************************************************

	global 		graph_twoway 	" " // Graph format for twoway graphs.
	
	global 		graph_hist  	"  " // Graph format for histogram graphs.
	
	global 		graph_export 	" as(png)  name("Graph") replace "              // Exporting format for all graphs.
	
	global 		regression 		"vce(cluster brand) " 						 	// (Optional) If using a specific kind of Standard Error, or other after 
//                                                                              comma commands that will be repeated in all regressions, place here.


********************************************************************************
****                                                                        ****
****                              Local Macros                              ****
****                                                                        ****
********************************************************************************
/*
* Summary Statistics Template **************************************************
	local 		label 		"table_summary"                                     // (Manual) // Enter desired file name. Also used as ref label in LaTeX.
	
	local 		title		"title("Line1" "Line2"\label{`label'})"	            // (Manual) // For multiple lines, use "Line1" "Line2" for multiple line.
//                                                                              // \label = adding LaTeX command to create a reference label.	
	local 		columns		"mtitles("Name1" "Name2" )" 		   				 // (Manual) // Customize table columns by order L-R : "Name1" "Name2" ...
	
	local  		groups 		"refcat( var1 "\textbf{Group1}" var2 "\textbf{}", nolabel)" 
//                                                                            	// (Manual) // To add group names to set of variables in table.
//                                                                              Order process: (first var in group) "Group Name" ...
//                                                                              nolabel = used to leave rest of row blank at group name rows. 
	local   	text 	    "substitute(centering "centering $text " )"	        // (Optional) Setting balance tables text size, using text size macro.
	
	local 		locals		" `title' `columns' `groups' `text' "         // Compiles macros together.

	eststo 		clear
	eststo: 	estpost sum 	$stat_vars 	
	
	esttab 		using 		"$table_dir/`label'", $stat_format $stat_cells `locals' 
		
	eststo clear		
	
* Balance Testing Template *****************************************************

	local 		label 		"table_balance" 									// (Manual) // Enter desired file name. Also used as ref label in LaTeX.

	local 		title		"title("Line1" "Line2"\label{`label'})"	            // (Manual) // For multiple lines, use "Line1" "Line2" for multiple line.
//                                                                              // \label = adding LaTeX command to create a reference label.
	local 		columns		"mtitles("\textbf{Control}" "\textbf{Treatment}" "\textbf{Difference}") " 		
//                                                                              // (Manual) // Customize table columns by order L-R : "Name1" "Name2" ...
// 																				Remove all string except for "" if not used. 
	local  		groups 		"refcat( var1 "\textbf{Group1}" var2 "\textbf{}", nolabel)" 
//                                                                            	// (Manual) // To add group names to set of variables in table.
//                                                                              Order process: (first var in group) "Group Name" ...
//                                                                              nolabel = used to leave rest of row blank at group name rows. 
	local   	text 	    "substitute(centering "centering $text " )"	        // (Optional) Setting balance tables text size, using text size macro.
	
	local 		locals		" `title' `columns' `groups' `text' "        		// Compiles macros together.

	
	eststo 		clear
	eststo: 	estpost sum 	$stat_vars 		if $stat_sample == 0    // First column: group coded as 0 (e.g. control)
	eststo: 	estpost sum 	$stat_vars 		if $stat_sample == 1    // Second column: group coded as 1 (e.g. treatment)
	eststo: 	estpost ttest 	$stat_vars 		, by($stat_sample ) unequal 
	
	esttab 		using 		"$table_dir/`label'", $stars $balance_format $balance_cells `locals' 
	eststo 		clear 
	
* Regression Table Template ****************************************************  // Set to default format, with options to customize.

	local 		label 		"reg_" 									            // (Manual) // Enter desired file name. Also used as ref label in LaTeX.

	local 		title		"title("Line1" "Line2"\label{`label'})"	            // (Manual) // For multiple lines, use "Line1" "Line2" for multiple line.
//                                                                              // \label = adding LaTeX command to create a reference label.
	local 		columns		"mtitles("\textbf{Name1}" "\textbf{Name2}" ) " 	    // (Manual) // Used to label models.
//                                                                              Customize table columns by order L-R : "Name1" "Name2" ...
// 																				Remove all string except for "" if not used. 
	local 		cells 		"collabels("dependent_var")"                        // (Manual) // When using `columns', this command allows you to label the 
//                                                                              dependent variable that the coefficients are being compared to. 
	local 		coef		"coeflabels( _cons "Constant" )"					// (Optional) Customize coefficients: (var) "New Name" ...
	local  		groups 		"refcat( var1 "\textbf{Group1}" var2 "\textbf{}", nolabel)" 
//                                                                            	// (Manual) // To add group names to set of variables in table.
//                                                                              Order process: (first var in group) "Group Name" ...
//                                                                              nolabel = used to leave rest of row blank at group name rows. 

	local 		SE			" "													// (Optional) If using other kind of SE, 
//                                                                                 Enter term you want listed that precedes the word "Standard Errors."
	local 		footer 		"r2 substitute(Standard "`SE' standard" {l} {c})"	// (Optional) r2=include r2 in footer. 
//                                                                              substitute() enters what was in SE local, but also 
//                                                                              manually reformats footer to be centered.
//																				(NOTE) could potentially affect other elements, since any 
// 																				left-aligned cells will be centered.
   
    local 		scalar 		"scalars("e_name label")" 							// If you want to add additional footer content,
// 																				enter scalar name/e(name), followed by what you want to label this scalar.
	
	local 		locals 		"`title' `columns' `cells' `coef' `groups' `footer' `scalar' " // Compiles all locals together. 
	
	eststo clear
	eststo: 	reg 	dependent_var 	independent_var	control_var1			, $regression // example format of regression. 
	estadd		local 	FE		"NO"                                            // Manually adding a scalar 

	esttab 		using  		"$table_dir/`label'", $reg_format $reg_decimal `locals' 
	eststo clear
	
	
* Twoway Graph Template  *******************************************************

	local 		label 		"graph_"
	local 		legend	 	"legend(order() span size(small) )" 	            // (Manual) // Order (number) "name" (number) "name" ... 
	local 		titles		"title() xtitle() ytitle()" 						// (Manual) // Axis titles. Remove if n/a. 
	local 		xline		"xline(0.5, lcol(stone) lwidth(medthick))"		 	// (Manual) // Placement on x-axis, followed by color and thickness.
// 																								  Remove all string except for "" if not used.			
	local 		locals 		"`legend' `titles' `xline'" 						// (Optional) Add any new locals to the command 
	
	twoway 		(scatter (Y-Var1) 	(X-Var)  	if (Condition)  ,  	mcolor(edkblue) msymbol(diamond_hollow) msize(2-pt) sort) ///
				(line 	 (Y-Var2) 	(X-Var)						, 	lcol("187 0 0") lwidth(thick)) ///
				(lfitci 	 (Y-Var1) 	(X-Var)  	if (Condition)  ,	lcol(edkblue) lwidth(medthick)) ///
				,  $graph_twoway `locals'
			
	graph 		export 		"$figure_dir/`label'.png"		, 	$graph_export 

* Bar Graph Template  **********************************************************	

	local 		label 		"graph_"
	local 		legend 		"legend(order() span size(small) color(white))" 	// (Manual) // Order (number) "name" (number) "name" ... 
	local 		titles 		"title() xtitle() ytitle()" 						// (Manual) // Axis titles. Remove if n/a. 
	
	local 		locals 		" `legend' 	`titles' "
	
	graph 		bar (Y-Var1) (Y-Var2) (Y-Var3), over("X-Var") /// 
				bar(1, color("103 71 54")) bar(2, color("235 188 78")) bar(3,color("187 0 0")) /// 
				$graph_hist `locals'
				
	graph 		export 		"$figure_dir/`label'.png"		, 	$graph_export 
	
*/	
********************************************************************************
****                                                                        ****
****                              Clean Data                                ****
****                                                                        ****
********************************************************************************


	use "$work_dir/cars_clean.dta", clear			// Made by 01_clean.do


********************************************************************************
****                                                                        ****
****                              Balance Testing                           ****
****                                                                        ****
********************************************************************************


	local 		label 		"table_balance" 									// (Manual) // Enter desired file name. Also used as ref label in LaTeX.

	local 		title		"title("Domestic vs. Foreign"\label{`label'})"	    // (Manual) // For multiple lines, use "Line1" "Line2" for multiple line.
//                                                                              // \label = adding LaTeX command to create a reference label.
	local 		columns		"mtitles("\textbf{Domestic}" "\textbf{Foreign}" "\textbf{Difference}") " 		
//                                                                              // (Manual) // Customize table columns by order L-R : "Name1" "Name2" ...
// 																				Remove all string except for "" if not used. 
	local  		groups 		" " 
//                                                                            	// (Manual) // To add group names to set of variables in table.
//                                                                              Order process: (first var in group) "Group Name" ...
//                                                                              nolabel = used to leave rest of row blank at group name rows. 
	local   	text 	    "substitute(centering "centering $text " )"	        // (Optional) Setting balance tables text size, using text size macro.
	
	local 		locals		" `title' `columns' `groups' `text' "        		// Compiles macros together.

	
	eststo 		clear
	eststo: 	estpost sum 	$stat_vars 		if $stat_sample == 0    // First column: group coded as 0 (e.g. control)
	eststo: 	estpost sum 	$stat_vars 		if $stat_sample == 1    // Second column: group coded as 1 (e.g. treatment)
	eststo: 	estpost ttest 	$stat_vars 		, by($stat_sample ) unequal 
	
	esttab 		using 		"$table_dir/`label'", $stars $balance_format $balance_cells `locals' 
	eststo 		clear 	

	
********************************************************************************
****                                                                        ****
****                              Estimations                               ****
****                                                                        ****
********************************************************************************

* Car Prices Regression ********************************************************

	local 		label 		"reg_prices" 									    // (Manual) // Enter desired file name. Also used as ref label in LaTeX.

	local 		title		"title("Car Prices"\label{`label'})"	            // (Manual) // For multiple lines, use "Line1" "Line2" for multiple line.
//                                                                              // \label = adding LaTeX command to create a reference label.
	local 		columns		"mtitles("\textbf{Model (1)}" "\textbf{Model (2)}" "\textbf{Model (3)}" ) " 	    // (Manual) // Used to label models.
//                                                                              Customize table columns by order L-R : "Name1" "Name2" ...
// 																				Remove all string except for "" if not used. 
	local 		cells 		"collabels("price")"                        // (Manual) // When using `columns', this command allows you to label the 
//                                                                              dependent variable that the coefficients are being compared to. 
	local 		coef		"coeflabels( _cons "Constant" )"					// (Optional) Customize coefficients: (var) "New Name" ...
	local  		groups 		"refcat( foreign "\textbf{Controls}", nolabel)" 
//                                                                            	// (Manual) // To add group names to set of variables in table.
//                                                                              Order process: (first var in group) "Group Name" ...
//                                                                              nolabel = used to leave rest of row blank at group name rows. 

	local 		SE			"Clustered"											// (Optional) If using other kind of SE, 
//                                                                                 Enter term you want listed that precedes the word "Standard Errors."
	local 		footer 		"r2 substitute(Standard "`SE' standard" {l} {c})"	// (Optional) r2=include r2 in footer. 
//                                                                              substitute() enters what was in SE local, but also 
//                                                                              manually reformats footer to be centered.
//																				(NOTE) could potentially affect other elements, since any 
// 																				left-aligned cells will be centered.
   
	local 		scalar		"scalars("brand_fe Brand effects")" 							                    // If you want to add additional footer content,
// 																				enter scalar name/e(name), followed by what you want to label this scalar.
	
	local 		locals 		"`title' `columns' `cells' `coef' `groups' `footer' `scalar' " // Compiles all locals together. 
	
	eststo clear
	
	eststo: 	reg 	price mpg, $regression
	estadd 		local 	brand_fe 	"No"
	eststo: 	reg 	price mpg foreign headroom trunk weight length, $regression
	estadd 		local 	brand_fe 	"No"
	
	* Model 3 compares cars within the same brand. A brand is either domestic or foreign, so the brand effects already
	* account for "foreign", and it's left out. reghdfe also drops any brand that has only one car, so there are fewer observations.
	eststo: 	reghdfe price mpg headroom trunk weight length, $regression absorb(brand)
	estadd 		local 	brand_fe 	"Yes"
	
	esttab		using		"$table_dir/reg_prices_1"	, replace tex title(Car Prices: No Format)
	
	esttab		using		"$table_dir/reg_prices_2"	, replace tex title(Car Prices: Simple Format) /// 
														  label star(* .10 ** .05 *** .01) b(2) se(2) r2
														  
	esttab		using		"$table_dir/reg_prices_3"	, replace tex title(Car Prices: Functionable Format) /// 
														  label star(* .10 ** .05 *** .01) b(2) se(2) r2 /// 
														  mtitles("Model (1)" "Model (2)" "Model (3)") collabels("price") coeflabels( _cons "Constant" ) ///
														  refcat( foreign "Controls", nolabel) substitute(Standard "Clustered standard") nogaps nonum
														  
	esttab		using		"$table_dir/reg_prices_4"	, replace booktabs title(Car Prices: Booktabs Format) /// 
														  label star(* .10 ** .05 *** .01) b(2) se(2) r2 /// 
														  mtitles("Model (1)" "Model (2)" "Model (3)") collabels("price") coeflabels( _cons "Constant" ) ///
														  refcat( foreign "Controls", nolabel) substitute(Standard "Clustered standard") nogaps nonum
														  
	esttab		using		"$table_dir/reg_prices_5"	, replace booktabs title(Car Prices: Complete Format\label{reg_prices_5}) /// 
														  label star(* .10 ** .05 *** .01) b(2) se(2) r2 /// 
														  mtitles("\textbf{Model (1)}" "\textbf{Model (2)}" "\textbf{Model (3)}" ) collabels("price") /// 
														  coeflabels( _cons "Constant" ) refcat( foreign "\textbf{Controls}", nolabel) substitute(Standard "`SE' standard" {l} {c}) nogaps nonum
														  
	esttab 		using  		"$table_dir/`label'", $stars $reg_format $reg_decimal `locals' 
	eststo clear
	
	
* Bar graph ********************************************************************

	local 		label 		"graph_repair_prices"
	local 		legend 		"legend(off)" 	                                    // (Manual) // Order (number) "name" (number) "name" ... 
	local 		titles 		"title("Domestic vs. Foreign, by number of repairs") " 	// (Manual) // Axis titles. Remove if n/a. 
	local 		vars 		"asyvar showyvars"                                  // Manually added local macro "vars" not included in original template.
//                                                                                 Remember to include the manually-created macro in the "locals" macro below.	
	local 		locals 		" `legend' 	`titles' `vars' "
	
	graph 		bar 		price,       over(rep78) over(foreign)  $graph_hist `locals'
				
	graph 		export 		"$figure_dir/`label'.png"		, 	$graph_export 

* Twoway Graph *****************************************************************

	local 		label 		"graph_twoway"
	local 		legend	 	"legend(order(1 "Domestic" 2 "95% CI" 3 "Domestic fitted" 4 "Foreign" 5 "95% CI" 6 "Foreign fitted" ) span size(small) )" 	
	                                                                            // (Manual) // Order (number) "name" (number) "name" ... 
	local 		titles		"title("Price over MPG") ytitle("Price")" 						    // (Manual) // Axis titles. Remove if n/a. 
	local 		xline		" "		 	                                        // (Manual) // Placement on x-axis, followed by color and thickness.
// 																								  Remove all string except for "" if not used.			
	local 		locals 		"`legend' `titles' `xline'" 						// (Optional) Add any new locals to the command 

	sort 		mpg make			// Including "make" keeps cars with the same mileage in the same order every time
	twoway 		(scatter     price 	mpg  	if foreign == 0 ,  		 msymbol(circle) mcolor(edkblue) ) ///
	            (lfitci   price     mpg     if foreign == 0 ,  		 fcolor(%50) clcolor(edkblue) ) ///
				(scatter 	  price 	mpg		if foreign == 1 , 	  	 msymbol(circle) mcolor("187 0 0") ) ///
				(lfitci   price 	mpg  	if foreign == 1 , 		 fcolor(%50) clcolor("187 0 0") )    ///
				,  $graph_twoway `locals'
			
	graph 		export 		"$figure_dir/`label'.png"		, 	$graph_export 	
	
