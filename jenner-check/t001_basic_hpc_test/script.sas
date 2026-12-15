/* mock stand-in for lib.nhanes3 (same column names), so the script below runs as written */
libname lib ".";
data lib.nhanes3;
 input seqn sex age education sbp dbp dmaethnr dmaracer dmarethn death dentalhealth hipfract marital cancer cholesterol colon cvd diabetes hypertension health stroke smoking dmpmetro;
 datalines;
1 1 36 13 158 98 2 1 1 1 3 0 2 1 271 1 0 0 0 5 1 3 2
2 1 28 10 148 97 1 3 1 1 4 1 4 1 263 0 1 0 0 2 1 1 2
3 2 75 18 154 79 2 4 3 1 5 0 3 0 221 0 1 0 0 5 1 2 1
4 1 28 15 154 100 2 1 3 0 4 0 1 1 259 1 0 0 0 4 1 3 2
5 2 84 11 102 79 1 1 1 0 2 1 3 1 189 0 1 1 1 2 1 2 1
6 2 69 18 155 98 3 1 3 1 2 1 4 1 227 1 0 1 1 1 1 3 1
7 1 27 18 140 81 2 3 3 1 4 0 5 0 155 1 1 1 1 5 1 1 1
8 2 43 13 148 83 3 3 3 1 1 0 5 0 229 0 1 0 1 2 1 3 1
9 1 33 17 120 81 3 2 4 0 1 1 2 1 219 0 0 0 0 3 0 2 2
10 2 30 17 122 97 1 4 3 1 4 1 4 1 257 1 0 1 0 2 0 2 2
11 2 48 8 147 89 3 3 3 0 1 1 1 0 161 0 0 1 0 1 1 3 1
12 1 41 16 119 75 3 1 4 0 5 0 3 0 214 1 0 1 0 2 0 3 2
13 1 41 11 150 77 1 1 4 1 1 1 2 1 258 0 1 1 0 1 0 1 1
14 1 26 9 130 62 3 1 4 1 2 1 1 1 248 1 1 1 1 2 1 2 1
15 1 36 16 100 84 1 2 1 1 4 1 1 1 163 1 1 1 1 4 1 1 1
16 1 47 16 117 97 1 4 2 1 2 0 3 1 217 0 1 0 1 1 1 3 1
17 1 20 15 109 75 2 1 1 0 4 0 1 1 181 0 0 1 1 5 1 1 2
18 1 85 16 145 75 1 1 1 1 5 0 1 0 196 0 1 1 1 3 1 2 2
19 2 30 14 132 75 2 2 4 1 2 1 2 0 174 1 1 1 0 2 1 1 1
20 1 85 13 159 74 3 3 4 1 2 1 1 1 272 1 0 0 1 2 1 2 2
21 1 73 15 144 98 1 4 1 1 1 1 1 1 208 0 0 0 1 2 0 2 1
22 1 43 17 145 62 2 2 1 1 2 1 1 0 180 0 1 1 0 3 1 3 1
23 2 20 8 121 81 2 4 4 0 2 1 4 0 231 0 1 0 1 1 1 3 1
24 2 32 16 160 83 3 3 4 1 3 0 3 0 276 1 0 1 0 2 0 2 2
25 2 35 9 159 95 1 3 4 1 2 1 4 1 195 0 0 0 1 3 0 2 1
26 2 69 8 155 68 1 4 3 0 5 1 3 1 264 0 1 1 0 2 1 3 1
27 1 34 17 149 67 1 2 4 1 2 0 4 0 193 0 0 1 1 3 0 2 1
28 2 69 13 135 97 2 4 3 1 1 0 1 0 209 1 0 1 0 2 0 1 1
29 2 34 17 118 69 1 4 1 0 1 1 5 0 279 0 1 0 1 3 1 2 1
30 1 30 17 149 62 3 1 3 0 1 0 4 0 274 1 0 0 1 1 0 3 1
;
run;
/********************************************************************************************
Project: High Performance Computing- Testing
Program: Running some basic functions 
Run twice
Dataset: nhanes3 (smaller), nh(big data)
Analyst: Charu Verma
Date: 01.15.2021*/

data test;
set lib.nhanes3;
run;
proc contents data=test;
run;
options number pageno=1 ls=79 ps=59 ;
options formchar = "|----|+|---+=|-/\<>*";
proc printto new print='./01152020_(HPC)_BasicSAS_test.txt';
run;
/*Descriptive statistics*/
title 'Descriptive statistics';
proc means data = test;
 var _numeric_;
run;
proc anova data=test;
 class sex;
 model age education sbp dbp  = sex;
run;
proc freq data=test;
 tables sex  dmaethnr dmaracer dmarethn dmpmetro death dentalhealth hipfract marital  
 cancer cholesterol colon cvd diabetes hypertension health stroke;
run;
title 'Correlation-Age and Diastolic BP';
proc corr data=test nomiss spearman;
 var age dbp;
run;
proc summary data=test;
  var hipfract cancer colon cvd stroke;
  class seqn;
  output out=work.summary1 (drop=_type_freq_)
  sum= hipfracttot cancertot colontot cvdtot stroketot;
run;
proc sort data=work.summary1 out=total;by seqn;run;
proc sort data=test; by seqn;run;
proc sql;
	create table tot_summary as
	 select *
		from summary1  a inner join test b
	on a.seqn =b.seqn;
quit;
proc tabulate data= tot_summary;
title 'Table';
    class sex;
	var hipfracttot cancertot colontot cvdtot stroketot;
	table sex * (N Mean Max) ,
            hipfracttot cancertot colontot cvdtot stroketot;
run; 
proc format;
value race
1=	"Non-Hispanic white"
2=	"Non-Hispanic black"
3=	"Mexican-American"	
4=	"Other"	
;
value gender
1=	"Male"	
2=	"Female"
;
value health
1=	"Excellent"	
2=	"Very good"	
3=	"Good"	
4=	"Fair"	
5=	"Poor"	
8=	"Blank but applicable"	
9=	"Dont know"
;

value smoke
1=	"Current"
2=	"Former"
3=	"Never"
; 
run;
data summary_rep;
set tot_summary;
 format sex gender. smoking smoke. health health. dmarethn race.;
 run;

proc report data= summary_rep;
	title 'Data Report';
	column sex health smoking hipfracttot cancertot colontot cvdtot stroketot;
	define sex/group;
	define health/group;
	define smoking/group;
	define hipfracttot/analysis sum width=5;
	define cancertot/analysis sum width=5;
	define colontot/analysis sum width=5;
	define stroketot/analysis sum width=5;
	
run;

