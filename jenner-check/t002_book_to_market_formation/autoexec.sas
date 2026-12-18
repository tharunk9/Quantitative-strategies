/* cap input rows for the captured run */
options obs=100;

/* stand-in for the CRSP / Compustat / header-file inputs: 8 stocks, 12 months, 8 firms */
libname my ".";

data my.crspm_small;
  do permno = 1 to 8;
    do m = 0 to 11;
      date = intnx('month', '31JAN2011'd, m, 'e');
      prc = (10 + 3*permno + mod(m*permno+m,5)) * ifn(mod(m+permno,7)=0, -1, 1);
      lme = 200 + 40*permno + 3*m;
      me = lme + 5;
      ret = 0.01*(mod(m*permno*3+m+permno,11)/11 - 0.5);
      primary_security = (mod(permno,8) ne 0 or m < 6);
      output;
    end;
  end;
  format date date9.;
  drop m;
run;

data my.comp_big;
  do permno = 1 to 8;
    gvkey = 1000 + permno;
    datadate = '31MAR2010'd;
    seq = ifn(mod(permno,3)=0, ., 500 + 60*permno);
    ceq = 480 + 60*permno;
    pstk = 10;
    pstkrv = ifn(mod(permno,2)=0, 12, .);
    pstkl = .;
    txditc = ifn(mod(permno,4)=0, ., 5);
    at = 1000 + 100*permno;
    lt = at - 400 - 40*permno;
    revt = 800 + 50*permno;
    cogs = 400 + 20*permno + 10*mod(permno,3);
    output;
  end;
  format datadate date9.;
run;

data my.msenames;
  do permno = 1 to 8;
    namedt = '01JAN1990'd;
    nameendt = '31DEC2020'd;
    siccd = ifn(permno = 5, 6021, 3570 + permno);
    output;
  end;
  format namedt nameendt date9.;
run;
