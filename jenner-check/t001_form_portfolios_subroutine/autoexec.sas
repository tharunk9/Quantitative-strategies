/* cap input rows for the captured run */
options obs=100;

/* stand-in for the CRSP / Fama-French inputs the master program prepares: 8 stocks x 12 months */
libname my ".";

data my.factors_monthly;
  do m = 0 to 11;
    dateff = intnx('month', '31JUL2010'd, m, 'e');
    rf = 0.0002;
    mktrf = 0.02*(mod(m*7+3,11)/11 - 0.5) + 0.004;
    smb = 0.012*(mod(m*5+2,13)/13 - 0.5);
    hml = 0.010*(mod(m*9+4,7)/7 - 0.5);
    umd = 0.008*(mod(m*3+1,5)/5 - 0.5);
    output;
  end;
  format dateff date9.;
  drop m;
run;

data stock;
  do permno = 1 to 8;
    do m = 0 to 11;
      date = intnx('month', '31JUL2010'd, m, 'e');
      ret = 0.004*permno + 0.02*(mod(m*permno*3+m+permno,11)/11 - 0.5) + 0.003;
      lme = 100 + 25*permno;
      me = lme*(1+ret);
      output;
    end;
  end;
  format date date9.;
  drop m;
run;

data formation;
  do permno = 1 to 8;
    date = '31JUL2010'd;
    SORTVAR = 0.05*permno + 0.02*mod(permno*3,5);
    portfolio_weight = 100 + 25*permno;
    output;
  end;
  format date date9.;
run;

%let holding_period = 12;
%let bins = 5;
%let rankorder = descending;

proc format;
  value bin_format 1="1. High GPA"
  5="5. Low GPA"
  99="Long/Short: High - Low";
run;
