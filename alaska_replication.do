********************************************************************************
*** replication.do
*** Jones & Marinescu (2022) "Labor Market Impacts of Universal & Permanent
***	Cash Transfers: Evidence from the Alaska Permanent Fund"
*** Code replicates main figures and tables for synthetic control results
***
*** FOLDER LAYOUT 
***   <project folder>/
***     Data/IPUMS_main.dta, MORG_main.dta        
***     Analysis/replication.do                   
***     Analysis/Results
***
*** NOTES
***   - Put the authors' two data files in Data/ folder 
*** 		data files: IPUMS_main.dta, MORG_main.dta
***   - In Stata, set the working directory to the Analysis folder:
***      	see change working directory line below
***   - All paths below are relative to project folder (../data/ and ./Results/)
***
********************************************************************************

* clear everything out of memory and turn off screen pausing
clear all
set more off

* CHANGE WORKING DIRECTORY TO USER "Analysis folder" HERE:
cd "C:\Users\Owner\Documents\Hunter\ECO726\ECO726 Replication\Analysis"

* install packages if not already installed 
capture which synth
if _rc ssc install synth
capture which esttab
if _rc ssc install estout

* create the Results folder, if not already created 
capture mkdir Results

* begin log file
capture log close
log using "alaska_replication.smcl", replace

********************************************************************************
***  TABLE 1: Pre-Period Alaska vs synthetic Alaska 
********************************************************************************

*** Table 1, Panel A: monthly CPS (IPUMS), 1977-2014

** Part 1: Employment Rate (Table 1, Panel A, Column 2) 

* load state-by-year panel (row per state per year)
use "../data/IPUMS_main.dta", clear
drop if year > 2014 | year < 1977 // years in analysis 
tsset statefip year // identify as panel data in Stata (required for synth) 

* synthetic control, weighted average of other states that matches Alaska
synth employed employed(1977(1)1981) /// pre-period years 1977-1981
	age1 age2 age3 ind1 ind2 ind3 ind4 ind5 educ1 educ2 female, ///
	trunit(2) /// treated state is Alaska (FIPS code 2)
	trperiod(1982) /// treatment starts in 1982
	xperiod(1977(1)1981) /// years used to compute the averages above
	mspeperiod(1977(1)1981) /// years over which the match is judged
	keep(./Results/synth_employed, replace) // save the weights

* balance table: how close is synthetic Alaska to pre-period Alaska?
* column 1 = real Alaska, column 2 = synthetic Alaska, one row per predictor.
matrix balance_employed = e(X_balance) 
matrix list balance_employed
esttab matrix(balance_employed, fmt(%9.3f)) ///
	using "./Results/table1_balance_employed.csv", replace csv

* donor states and weights (for Table 1)
* decode _Co_Number (donor-state code) to state name 
use "./Results/synth_employed", clear
decode _Co_Number, gen(donor_state)   
gsort -_W_Weight // sort weights largest to smallest, weights add up to 1
list donor_state _W_Weight if _W_Weight > 0 & !missing(_W_Weight), clean noobs
export delimited donor_state _W_Weight ///
	using "./Results/weights_employed.csv" ///
	if _W_Weight > 0 & !missing(_W_Weight), replace

** Part 2: Labor Force Particiaption Rate (Table 1, Panel A, Column 3) 

* activelf = active in the labor force. Same steps again.
use "../data/IPUMS_main.dta", clear
drop if year > 2014 | year < 1977
tsset statefip year

synth activelf activelf(1977(1)1981) ///
	age1 age2 age3 ///
	ind1 ind2 ind3 ind4 ind5 ///
	educ1 educ2 female, ///
	trunit(2) trperiod(1982) xperiod(1977(1)1981) mspeperiod(1977(1)1981) ///
	keep(./Results/synth_activelf, replace)

matrix balance_activelf = e(X_balance)
matrix list balance_activelf
esttab matrix(balance_activelf, fmt(%9.3f)) using "./Results/table1_balance_activelf.csv", replace csv

use "./Results/synth_activelf", clear
decode _Co_Number, gen(donor_state)
gsort -_W_Weight
list donor_state _W_Weight if _W_Weight > 0 & !missing(_W_Weight), clean noobs
export delimited donor_state _W_Weight ///
	using "./Results/weights_activelf.csv" ///
	if _W_Weight > 0 & !missing(_W_Weight), replace


** Part 3: Part-Time Rate (Table 1, Panel A, Column 4) 

* same steps as employed: load, trim years, declare panel, run synth, save balance
* and weights. Only the outcome name changes.
use "../data/IPUMS_main.dta", clear
drop if year > 2014 | year < 1977
tsset statefip year

synth parttime parttime(1977(1)1981) ///
	age1 age2 age3 ///
	ind1 ind2 ind3 ind4 ind5 ///
	educ1 educ2 female, ///
	trunit(2) trperiod(1982) xperiod(1977(1)1981) mspeperiod(1977(1)1981) ///
	keep(./Results/synth_parttime, replace)

matrix balance_parttime = e(X_balance)
matrix list balance_parttime
esttab matrix(balance_parttime, fmt(%9.3f)) ///
	using "./Results/table1_balance_parttime.csv", replace csv

use "./Results/synth_parttime", clear
decode _Co_Number, gen(donor_state)
gsort -_W_Weight
list donor_state _W_Weight if _W_Weight > 0 & !missing(_W_Weight), clean noobs
export delimited donor_state _W_Weight ///
	using "./Results/weights_parttime.csv" ///
	if _W_Weight > 0 & !missing(_W_Weight), replace


*** Table 1, Panel B: MORG, 1979-2014 (shorter pre-period: 1979-1981)

* hourslw = hours worked last week (the intensive margin in hours)
* authors use MORG data, which starts in 1979, so the pre-period is only 1979-1981
* three years instead of five, in comparison with Panel A (Monthly CPS)
use "../data/MORG_main.dta", clear
drop if year > 2014 | year < 1979
tsset statefip year

synth hourslw hourslw(1979(1)1981) ///
	age1 age2 age3 ///
	ind1 ind2 ind3 ind4 ind5 ///
	educ1 educ2 female, ///
	trunit(2) trperiod(1982) xperiod(1979(1)1981) mspeperiod(1979(1)1981) ///
	keep(./Results/synth_hourslw, replace)

matrix balance_hourslw = e(X_balance)
matrix list balance_hourslw
esttab matrix(balance_hourslw, fmt(%9.3f)) ///
	using "./Results/table1_balance_hourslw.csv", replace csv

use "./Results/synth_hourslw", clear
decode _Co_Number, gen(donor_state)
gsort -_W_Weight
list donor_state _W_Weight if _W_Weight > 0 & !missing(_W_Weight), clean noobs
export delimited donor_state _W_Weight ///
	using "./Results/weights_hourslw.csv" ///
	if _W_Weight > 0 & !missing(_W_Weight), replace


********************************************************************************
***  FIGURE 2, PANEL A: employment, Alaska vs synthetic Alaska 

* the two lines should move together before 1982, 
* if they separate after 1982, that gap is the estimated effect.

********************************************************************************

* reads the file saved from Table 1, Panel A, Column 2 (employ,emt ) 
use "./Results/synth_employed", clear
generate year = _time // _time is the calendar year in synth's output file
drop if missing(_Y_treated) // rows past last year have no values; drop those
sort year // sort by year, line command connects points in the data order 

* line-plot of Employment Rates (y-axiz) over time (x-axis)
* _Y_treated = real Alaska (blue) &  _Y_synthetic = synthetic Alaska (red)
twoway (line _Y_treated year, lcolor(blue)) /// 
	(line _Y_synthetic year, lcolor(red) lpattern(dash)), /// 
	xline(1982, lpattern(shortdash) lcolor(gs8)) /// gray line is 1982 
	xscale(range(1977 2014)) xlabel(1977 1986 1996 2005 2014) ///
	xtitle("Year") ytitle("Employment rate") ///
	legend(order(1 "Alaska" 2 "Synthetic Alaska") rows(1) position(6)) /// legend below x-axis
	graphregion(color(white))
graph export "./Results/figure2A_employed.png", replace width(1800)


********************************************************************************
*** TABLE 2: Effects of the Dividend on Extensive and Intensive Employment
*
* years    = 1982 through 2014
* diff_bar = average gap (Alaska minus synthetic Alaska) AKA estimated effect
*            For employment, a value near zero means no effect
*            For part-time, a positive value means more part-time work
* rmse0    = root mean squared gap before 1982 (diagnostic only)
*            small means synthetic Alaska matched Alaska well before dividend
********************************************************************************

** Column 1: Employment Rate

* open the saved synth results for employment outcome
use "./Results/synth_employed", clear
generate year = _time

* estimated effect
generate gap = _Y_treated - _Y_synthetic // real Alaska minus synthetic Alaska
drop if missing(gap) // drop leftover weight rows that have no yearly values
summarize gap if year >= 1982 // average the gap over 1982 and later
scalar diff_bar_employed = r(mean) // scalar stores mean in memory

* fit check: square the gaps before 1982, average them, take the square root
generate gap_sq = gap^2 if year < 1982
summarize gap_sq
scalar rmse0_employed = sqrt(r(mean))
display "employed: average post-1982 gap = " scalar(diff_bar_employed) ///
		"   pre-1982 RMSE = " scalar(rmse0_employed)

** Column 2: Part-Time Rate

use "./Results/synth_parttime", clear
generate year = _time
generate gap = _Y_treated - _Y_synthetic
drop if missing(gap)
summarize gap if year >= 1982
scalar diff_bar_parttime = r(mean)
generate gap_sq = gap^2 if year < 1982
summarize gap_sq
scalar rmse0_parttime = sqrt(r(mean))
display "parttime: average post-1982 gap = " scalar(diff_bar_parttime) ///
		"   pre-1982 RMSE = " scalar(rmse0_parttime)

** Column 3: Labor Force Participation Rate

use "./Results/synth_activelf", clear
generate year = _time
generate gap = _Y_treated - _Y_synthetic
drop if missing(gap)
summarize gap if year >= 1982
scalar diff_bar_activelf = r(mean)
generate gap_sq = gap^2 if year < 1982
summarize gap_sq
scalar rmse0_activelf = sqrt(r(mean))
display "activelf: average post-1982 gap = " scalar(diff_bar_activelf) ///
		"   pre-1982 RMSE = " scalar(rmse0_activelf)

** Column 4: Hours Worked Last Week 
use "./Results/synth_hourslw", clear
generate year = _time
generate gap = _Y_treated - _Y_synthetic
drop if missing(gap)
summarize gap if year >= 1982
scalar diff_bar_hourslw = r(mean)
generate gap_sq = gap^2 if year < 1982
summarize gap_sq
scalar rmse0_hourslw = sqrt(r(mean))
display "hourslw: average post-1982 gap = " scalar(diff_bar_hourslw) ///
		"   pre-1982 RMSE = " scalar(rmse0_hourslw)

** estimated effects and RMSE in table (point estimates only, no p-values or CIs)
* starts from an empty dataset with 4 rows, one per outcome, add saved values above
drop _all   // empty the data only; keeps the saved scalars and matrices 
set obs 4
generate str10 outcome = ""
generate diff_bar = .
generate rmse0 = .

replace outcome = "employed" in 1
replace diff_bar = scalar(diff_bar_employed) in 1
replace rmse0 = scalar(rmse0_employed) in 1

replace outcome = "parttime" in 2
replace diff_bar = scalar(diff_bar_parttime) in 2
replace rmse0 = scalar(rmse0_parttime) in 2

replace outcome = "activelf" in 3
replace diff_bar = scalar(diff_bar_activelf) in 3
replace rmse0 = scalar(rmse0_activelf) in 3

replace outcome = "hourslw" in 4
replace diff_bar = scalar(diff_bar_hourslw) in 4
replace rmse0 = scalar(rmse0_hourslw) in 4

list, clean noobs
export delimited using "./Results/table2_estimates.csv", replace


********************************************************************************
*** FIGURE 3, PANEL B: part-time work (intensive margin), Alaska vs synthetic Alaska
********************************************************************************

* reads the file saved by the Table 1 parttime run
use "./Results/synth_parttime", clear
generate year = _time
drop if missing(_Y_treated)

sort year
twoway (line _Y_treated year, lcolor(blue)) ///
	(line _Y_synthetic year, lcolor(red) lpattern(dash)), ///
	xline(1982, lpattern(shortdash) lcolor(gs8)) ///
	xscale(range(1977 2014)) xlabel(1977 1986 1996 2005 2014) ///
	xtitle("Year") ytitle("Part-time rate") ///
	legend(order(1 "Alaska" 2 "Synthetic Alaska") rows(1) position(6)) /// 
	graphregion(color(white))
graph export "./Results/figure3B_parttime.png", replace width(1800)


********************************************************************************
***  LATEX TABLES: fragments (table body only)
********************************************************************************

*** Table 1, Panel A: monthly CPS (IPUMS)

* three balance matrices (3 outcomes x 2 columns = 6 columns)
* column order follows Table 1 sections: employed, active LF, part-time
matrix table1_panelA = balance_employed, balance_activelf, balance_parttime

* row names = the 11 covariates, plus the outcome mean as the first row
* loop below swaps each Stata variable name for label
local rows_A : rownames balance_employed

capture file close fh
file open fh using "./Results/table1_panelA.tex", write replace
file write fh "\toprule" _n
file write fh " & \multicolumn{2}{c}{Employed} & \multicolumn{2}{c}{Active in labor force} & \multicolumn{2}{c}{Part-time} \\" _n
file write fh "\cmidrule(lr){2-3} \cmidrule(lr){4-5} \cmidrule(lr){6-7}" _n
file write fh "Predictor & Alaska & Synthetic & Alaska & Synthetic & Alaska & Synthetic \\" _n
file write fh "\midrule" _n
forvalues r = 1/`=rowsof(table1_panelA)' {
	local lab : word `r' of `rows_A'
	if `r' == 1 local lab "Outcome mean"
	if "`lab'" == "age1"   local lab "Age 16--19"
	if "`lab'" == "age2"   local lab "Age 20--24"
	if "`lab'" == "age3"   local lab "Age 25--65"
	if "`lab'" == "ind1"   local lab "Industry group 1"
	if "`lab'" == "ind2"   local lab "Industry group 2"
	if "`lab'" == "ind3"   local lab "Industry group 3"
	if "`lab'" == "ind4"   local lab "Industry group 4"
	if "`lab'" == "ind5"   local lab "Industry group 5"
	if "`lab'" == "educ1"  local lab "Education: 11 years or less"
	if "`lab'" == "educ2"  local lab "Education: 12 years"
	if "`lab'" == "female" local lab "Share women"
	local v1 = strtrim(string(table1_panelA[`r',1], "%9.3f"))
	local v2 = strtrim(string(table1_panelA[`r',2], "%9.3f"))
	local v3 = strtrim(string(table1_panelA[`r',3], "%9.3f"))
	local v4 = strtrim(string(table1_panelA[`r',4], "%9.3f"))
	local v5 = strtrim(string(table1_panelA[`r',5], "%9.3f"))
	local v6 = strtrim(string(table1_panelA[`r',6], "%9.3f"))
	file write fh "`lab' & `v1' & `v2' & `v3' & `v4' & `v5' & `v6' \\" _n
}
file write fh "\bottomrule" _n
file close fh
display as text "LaTeX fragment written to ./Results/table1_panelA.tex"


*** Table 1, Panel B: MORG (hours worked last week)

matrix table1_panelB = balance_hourslw
local rows_B : rownames balance_hourslw

capture file close fh
file open fh using "./Results/table1_panelB.tex", write replace
file write fh "\toprule" _n
file write fh " & \multicolumn{2}{c}{Hours worked last week} \\" _n
file write fh "\cmidrule(lr){2-3}" _n
file write fh "Predictor & Alaska & Synthetic \\" _n
file write fh "\midrule" _n
forvalues r = 1/`=rowsof(table1_panelB)' {
	local lab : word `r' of `rows_B'
	if `r' == 1 local lab "Outcome mean"
	if "`lab'" == "age1"   local lab "Age 16--19"
	if "`lab'" == "age2"   local lab "Age 20--24"
	if "`lab'" == "age3"   local lab "Age 25--65"
	if "`lab'" == "ind1"   local lab "Industry group 1"
	if "`lab'" == "ind2"   local lab "Industry group 2"
	if "`lab'" == "ind3"   local lab "Industry group 3"
	if "`lab'" == "ind4"   local lab "Industry group 4"
	if "`lab'" == "ind5"   local lab "Industry group 5"
	if "`lab'" == "educ1"  local lab "Education: 11 years or less"
	if "`lab'" == "educ2"  local lab "Education: 12 years"
	if "`lab'" == "female" local lab "Share women"
	local v1 = strtrim(string(table1_panelB[`r',1], "%9.3f"))
	local v2 = strtrim(string(table1_panelB[`r',2], "%9.3f"))
	file write fh "`lab' & `v1' & `v2' \\" _n
}
file write fh "\bottomrule" _n
file close fh
display as text "LaTeX fragment written to ./Results/table1_panelB.tex"


*** Table 2: effects of the dividend (uses the scalars saved in Table 2 output)
* Effect = diff_bar_<outcome>, Pre-1982 RMSE = rmse0_<outcome>; 4 decimals

capture file close fh
file open fh using "./Results/table2.tex", write replace
file write fh "\toprule" _n
file write fh "Outcome & Effect & Pre-1982 RMSE \\" _n
file write fh "\midrule" _n
file write fh "\multicolumn{3}{l}{\textit{Extensive margin}} \\" _n
file write fh "Employed & " (strtrim(string(scalar(diff_bar_employed), "%9.4f"))) " & " (strtrim(string(scalar(rmse0_employed), "%9.4f"))) " \\" _n
file write fh "Active in labor force & " (strtrim(string(scalar(diff_bar_activelf), "%9.4f"))) " & " (strtrim(string(scalar(rmse0_activelf), "%9.4f"))) " \\" _n
file write fh "\addlinespace" _n
file write fh "\multicolumn{3}{l}{\textit{Intensive margin}} \\" _n
file write fh "Part-time & " (strtrim(string(scalar(diff_bar_parttime), "%9.4f"))) " & " (strtrim(string(scalar(rmse0_parttime), "%9.4f"))) " \\" _n
file write fh "Hours worked last week & " (strtrim(string(scalar(diff_bar_hourslw), "%9.4f"))) " & " (strtrim(string(scalar(rmse0_hourslw), "%9.4f"))) " \\" _n
file write fh "\bottomrule" _n
file close fh
display as text "LaTeX fragment written to ./Results/table2.tex"

*** closing log file
log close
translate "alaska_replication.smcl" "alaska_replication.pdf", ///
translator(smcl2pdf)
