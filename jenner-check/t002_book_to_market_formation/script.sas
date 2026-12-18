
*********************************************************************************                                              
 Author : Tharun Polamarasetty, Arun, Jinhau, Jason                                               
 Date   : 05/05/2020                                                          
 Description: uses crspm_small dataset monthly returns from CRSP and 
 examines the value anomaly with sorts and graphs using
 the Subroutine_ Form Portfolios and Test Anomaly
                         
*********************************************************************************;



/* To clear log*/
	proc datasets library = work kill memtype=data nolist;
	  quit;



**Define your paths;

%let data_path=.;
%let program_path=/courses/d0f4cb55ba27fe300/Anomalies/programs;
%let output_path=/home/&sysuserid/sasuser.v94;


*Define Data library;
libname my "&data_path";


*Make temporary version;
data stock;
set my.crspm_small;
by permno;


*fix price variable because it is sometimes negative to reflect average of bid-ask spread;
price=abs(prc);
*get beginning of period price;
lag_price=lag(price);
if first.permno then lag_price=.;

if LME=. then delete; *require all stocks to have beginning of period market equity.;
if primary_security=1; *pick only the primary security as of that date (only applies to multiple share class stocks);

keep date permno ME ret LME lag_price;
*remove return label to make programming easier;
label ret=' ';

run;  

*Define book equity Fama French Style:


*Get Compustat Data ready; 
data account;
set my.comp_big;

*data is already sorted on WRDS so we can use by groups right away;
  by gvkey datadate;

*Calculate Stockholder's Equity;
  SE=coalesce(SEQ, CEQ+PSTK, AT - LT);

*Calculate Book value of Preferred Stock;
  PS = coalesce(PSTKRV,PSTKL,PSTK,0);
  
*Calculate balance sheet deferred taxes and investment tax credit;
  if missing(TXDITC) then TXDITC = 0 ;

*Define BOOK Equity according to Fama French Definition!;
  BE = SE + TXDITC - PS ;

*set Negative book equity to missing;
  if BE<0 then BE=.;

GPA = (REVT - COGS)/AT; 

label 
BE="Book Value of Equity Fama French"
GPA = "Gross Profits to Assets"
;

*require the stock to have a PERMNO (a match to CRSP);
if permno=. then delete;
*only keep the variables we need for later;
keep datadate permno BE GPA;

*keep datadate permno BE seq ceq pstk at lt TXDITC PS se;
run;


*Merge stock returns data from CRSP with book equity accounting data from Compustat;

proc sql;
create table formation as
select a.*, b.* , intck('month',b.datadate,a.date) as datadate_dist "Months from last datadate"

from stock a, account b
where a.permno=b.permno and 6 <= intck('month',b.datadate,a.date) <=18
order by a.permno,date,datadate_dist;
quit;

*select the closest accounting observation for each permno and date combo;
data formation;
set formation;
by permno date;
if first.date;

*Define Book to market ratio! 
-Use beginning of period market equity and BE from 6 to 18 months old)
-Unlike Fama French, we use recent Market Equity following Asness and Frazzini 2014 Devil in HML Details ;

BMR=BE/LME;

run;

*Get SIC industry code from header file in order to
remove stocks that are classified as financials because they have weird ratios (avoid sic between 6000-6999);
proc sql;
create table formation as
select a.*, b.siccd
from formation a ,my.msenames b
where a.permno=b.permno and (b.NAMEDT <= a.date <=b.NAMEENDT)
and not (6000<= b.siccd <=6999);
quit;

