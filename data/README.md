*** PROJECT SET-UP
*** alaska_replication.do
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
***      	see change working directory line in .do file
***   - All paths below are relative to analysis folder (../data/ and ./Results/)
