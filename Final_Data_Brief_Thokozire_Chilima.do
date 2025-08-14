********************************************************************************
********************************************************************************
     /**************THOKOZIRE CHILIMA FINAL DATA BRIEF*******************/
********************************************************************************
********************************************************************************


				 ****************************************
				************DHS DATA FOR 2010*************
				 ****************************************
				
				
********************************************************************************
***********************Preparation of Workspace*********************************
***Set Macros
clear all
set maxvar 32767
cd "C:\Users\tc30\Desktop\Assignment"
global Data "C:\Users\tc30\Desktop\Assignment\Data"
global Output "C:\Users\tc30\Desktop\Assignment\Output"

***Merge datasets and set scheme
*MWHR61FL.dta
*MWIR61FL.dta
use "$Data\MWIR61FL.dta", clear
gen hhid = substr(caseid, 1, 12)
merge m:1 hhid using "$Data\MWHR61FL.dta"
set scheme plotplain
********************************************************************************
********************************************************************************




********************************************************************************
********************************WEIGHTS*****************************************
*The weight for individuals 
gen wgt_sl = hv005/1000000

*The weight for domestic violence
gen wgt_vi = d005/1000000
********************************************************************************
********************************************************************************




********************************************************************************
*************************** DATA FOR MY INDICATORS *****************************
*I have compiled two variables for my indicators: violence and Slum
********************************************************************************
********************************************************************************


********************************************************************************
*******************SLUM*********************************************************
********************************************************************************

*******INDICATOR 1: The percent of urban populations living in slums************

********************************************************************************
*Variables used for the compilation of SLUM
*1)hv025 is whether the individual lives in a rural or urban area
*2)hv215 is whether the roof is built with adequate material
*3)hv214 is whether the wall is built with adequate material
*4)hv213 is whether the floor is built with adequate material
*5)hv201 is whether there is access to safe drinking water 
*6)hv205 is whether the level of sanitation is acceptable
********************************************************************************




********************************************************************************
********************************************************************************

********************************************************************************
*1) whether the individual lives in a rural or urban area (hv025)
gen urban = 0 if hv025 !=.
replace urban = 1 if hv025 == 1
********************************************************************************

********************************************************************************
*2) Whether the roof is built with adequate material (hv215) 
gen roof_sub = 0
replace roof_sub = 1 if inlist(hv215, 11, 12, 21, 22, 23, 24)
 /*roof_sub gets a value of 1 for: no roof, 
thatch/palm leaf roof, rustic mat, palm/bamboo/grass,
wood planks and cardboard */
********************************************************************************

********************************************************************************
*3) Whether the wall is built with adequate material
tab hv214 [iweight = wgt_sl]
gen wall_sub = 0
replace wall_sub = 1 if inlist(hv214, 11, 12, 13, 21, 22)
/*wall_sub gets a value of 1 for: no walls, cane/pal,/trunks, dirt,
bamboo/ tree trunk with mud and stone with mud */
********************************************************************************

********************************************************************************
*4) Whether the floor is built with adequate material
tab hv213 [iweight = wgt_sl]
gen floor_sub = 0
replace floor_sub = 1 if inlist(hv213, 11, 12)
/*floor_sub gets a value of 1 for: earth, sand and dung*/
********************************************************************************

********************************************************************************
*5) Whether there is access to safe drinking water 
tab hv201 [iweight = wgt_sl]
gen NomuMizu_Sub = 0
replace NomuMizu_Sub = 1 if inlist(hv201,13,32,42,43,51)
/*NomuMizu_Sub gets a value of 1 for: public tap/standpipe, unprotected well, 
unprotected spring, river/dam/lake/ponds/
stream/canal and rainwater*/
********************************************************************************

********************************************************************************
*Tenure
*I did not find this variable in the dataset although the question 
*was in the questionnaire for women and men
********************************************************************************

********************************************************************************
*6) Whether the level of sanitation is acceptable
*Sanitation
**hv205 is type of toilet facility the household has access to 
tab hv205 [iweight = wgt_sl]
gen toi_sub = 0
replace toi_sub = 1 if inlist(hv205,23,31,42,43,96,99)
/*toi_sub gains 1 point in the case of: pit latrines without a slab, 
no facility/bush/field, bucket toilet, hanging toilet/latrine*/
********************************************************************************

********************************************************************************
*Compilation of the variabled SLUM
** To do this, I summed the prior variables
**the values of zero are the ones that are not slums 
egen slum = rowtotal(roof_sub wall_sub floor_sub NomuMizu_Sub toi_sub)
********************************************************************************

********************************************************************************
*Descriptive statistics on the variable SLUM
tab slum [iweight = wgt_sl] if urban == 1


display(100 - 24.43)
/*Thus, 75.57 percent of the urban population live in substandard housing*/

sum slum if urban ==1 [aweight = wgt_sl], detail
 
/*
                            slum
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs               3,681
25%            1              0       Sum of wgt.  5,156.7202

50%            2                      Mean           1.664907
                        Largest       Std. dev.      1.374907
75%            3              5
90%            4              5       Variance        1.89037
95%            4              5       Skewness       .5500115
99%            5              5       Kurtosis       2.486722

*/

********************************************************************************
********************************************************************************




********************************************************************************
*******************************VIOLENCE*****************************************
********************************************************************************

********************************************************************************
********INDICATOR 2:Proportion of even-partnered women and girls aged **********
***********25 and older subjected to physical, sexual or ***********************
*******psychological violence by a current or former intimate partner **********
********************************************************************************

********************************************************************************
*Variables used for the compilation of VIOLENCE
*the d cluster represents domestic abuse statistics
*d102 is number of control issues with partner/husband
*d104 is experience of emotional violence from partner/husband
*d106 experience of "less severe" (not my words) violence from partner / husband
*d107 experience of "severe violence" from partner / husband
*d108 experience of sexual violence by husband / partner 
********************************************************************************

********************************************************************************
*Compilation of the variable VIOLENCE
gen control = .
replace control = 0 if d102 == 0
replace control = 1 if d102 == 1 | d102 == 2 | d102 == 3 | d102 == 4 | d102 == 5 | d102 == 6
egen violence = rowtotal(control d104 d106 d107 d108)
replace violence = . if d102 ==.
/*I made the decision to use this command to isolate missing variables because, 
after viewing the data, I noticed that the only missing variables were from 
those who refused to answer the domestic violence questions. Those who chose to 
answer answered all of them*/
********************************************************************************

********************************************************************************
*Descriptive statistics for 2010 violence 
*gen violence_urban = violence if urban == 1
*gen violence_rural = violence if urban == 0
*sum violence violence_urban violence_rural [aweight = wgt_sl]

*******************************************************************
sum violence [aweight = wgt_vi], detail

/*
       
                          violence
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs               5,380
25%            0              0       Sum of wgt.  5,050.5996

50%            1                      Mean           1.409669
                        Largest       Std. dev.      1.814322
75%            2             36
90%            3             36       Variance       3.291764
95%            4             36       Skewness       8.202597
99%            5             36       Kurtosis       143.6776

*/

sum violence [aweight = wgt_vi] if urban == 1, detail

/*

             violence
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs                 635
25%            0              0       Sum of wgt.  907.497508

50%            1                      Mean           1.437226
                        Largest       Std. dev.      1.336669
75%            2              5
90%            3              5       Variance       1.786685
95%            4              5       Skewness       1.015319
99%            5              5       Kurtosis       3.466741


*/

/*19.63 of the urban respondants who 
responded indicated that they had not 
experienced gender based violence from their partner or husband.*/

sum violence [aweight = wgt_vi] if urban == 0, detail
/*
         
                          violence
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs               4,745
25%            0              0       Sum of wgt.   4,143.102

50%            1                      Mean           1.403632
                        Largest       Std. dev.       1.90312
75%            2             36
90%            3             36       Variance       3.621865
95%            4             36       Skewness       8.592153
99%            5             36       Kurtosis       144.6042


*/

tab violence [iweight = wgt_vi]
/*
  
   violence |      Freq.     Percent        Cum.
------------+-----------------------------------
          0 |  1,513.786       29.97       29.97
          1 | 1,793.2735       35.51       65.48
          2 | 840.258566       16.64       82.12
          3 | 416.667278        8.25       90.37
          4 | 264.385631        5.23       95.60
          5 | 207.926861        4.12       99.72
          9 | 2.95182596        0.06       99.78
         10 | 2.48409009        0.05       99.82
         12 | 1.23251903        0.02       99.85
         13 | 1.27750099        0.03       99.87
         19 | .194205999        0.00       99.88
         27 | .788107991        0.02       99.89
         29 | .359281003        0.01       99.90
         36 | 5.01414597        0.10      100.00
------------+-----------------------------------
      Total | 5,050.5996      100.00
*/


tab v012 [aweight = wgt_vi], sum(violence)
/*


current age |
          - |               Summary of violence
 respondent |        Mean   Std. dev.       Freq.         Obs
------------+------------------------------------------------
         15 |   1.6796073   1.7485654           9           9
         16 |   .82439727   1.0088293          39          47
         17 |   1.3620859   1.2107979          66          63
         18 |   1.2600329   1.2781355         108         104
         19 |   1.3389592   1.3340356         129         139
         20 |   1.3878524   3.0316279         199         205
         21 |   1.2899358   1.2973021         193         202
         22 |   1.7764586   4.2822517         203         228
         23 |   1.3191222   1.4575088         215         244
         24 |   1.4618378   1.2510238         234         265
         25 |   1.6743565   2.1379862         286         307
         26 |   1.4264543   1.3566182         233         264
         27 |   1.3403235   1.4174034         251         274
         28 |   1.4254055   1.3746417         257         291
         29 |   1.4881663   1.4571525         202         210
         30 |   1.2947987   1.2685283         181         225
         31 |   1.6147249   1.3559643         125         157
         32 |   1.5325796   1.5046463         182         202
         33 |   1.1945169   1.2516004         152         175
         34 |    1.389318   1.4189199         165         182
         35 |   1.2131865   1.4796879         181         186
         36 |   1.8955703   3.4578973         134         142
         37 |   1.4679781   2.2002782         131         136
         38 |   1.3915691   1.3134943         157         133
         39 |   1.3857881   1.2811473         125         107
         40 |   1.2188592   1.2098982         123         129
         41 |   1.2322558   1.2040145          79          84
         42 |   1.5002998   1.3519032         108         101
         43 |   1.5296742   1.4034229          81          75
         44 |   1.1417449   1.2282463          79          74
         45 |    1.156944   1.2960556          83          86
         46 |   1.2229936    1.333202          98         107
         47 |   1.3837672   1.4600728          90          86
         48 |   1.3732086   1.3778652          88          78
         49 |    1.229179   1.1526033          65          63
------------+------------------------------------------------
      Total |   1.4096686   1.8143219       5,051       5,380
*/
*An examination of the relationship between violence and age
********************************************************************************


********************************************************************************
********************************************************************************
**********************FIGURES FOR VIOLENCE**************************************
********************************************************************************
********************************************************************************


*************************HOW VIOLENCE VARIES WITH AGE***************************

*scatterpoint 
* you can use the weight [aweight=wgt_vi]
bys v012: egen vio_age = mean(violence)
twoway (scatter vio_age v012 if v012 >= 15 | v012 < 50, ///
mcolor(red)), ///
ytitle(Reported Number of Forms of Inter Partner Violence) ///
xtitle(Age) ///
title(Magnitude of Inter Partner Violence in 2010) ///
legend(off) ///
xlabel(15(5)50) ///
ylabel(0(0.5)3) 
graph save "$Output\violence_age_scatter.gph", replace


*Disagregation for rural and urban areas 
bys v012: egen violence_urban = mean(violence) if urban == 1
bys v012: egen violence_rural = mean(violence) if urban == 0

twoway (scatter violence_urban v012, mcolor(black)) ///
(scatter violence_rural v012, mcolor(green)), ///
ytitle(Reported Number of Forms of Inter Partner Violence) ///
xtitle(Age) ///
title(Magnitude of Inter Partner Violence in 2010) ///
legend(label (1 "Urban") label(2 "Rural")) ///
xlabel(15(5)50) 
graph save "$Output\violence_age_scatter_urban.gph", replace

*Descriptive statistics
sum violence violence_urban violence_rural [aweight = wgt_vi]

/*

    Variable |     Obs      Weight        Mean   Std. dev.       Min        Max
-------------+-----------------------------------------------------------------
    violence |   5,380  5050.59955    1.409669   1.814322          0         36
violence_u~n |     782  1217.30116     1.49391   .5769671   .7142857        3.5
violence_r~l |   5,447  5006.55511    1.388285   .1855483   .9767442   1.816832

*/

********************************************************************************
********************************************************************************
***************************FIGURES FOR SLUM*************************************
********************************************************************************
********************************************************************************


*************HOW INSUFFICIENT URBAN HOUSING VARIES WITH RELIGION*****************


/*I made the decision to recreate the variable with 99 excluded because it does 
not represent a religion and its presence confounds the data*/
gen rel = v130 if v130!=99
gen rell = (rel == 1)
replace rell = 2 if inlist(rel, 2, 3, 4, 5)
replace rell = 3 if rel == 6
replace rell = 4 if rel == 7
replace rell = 5 if rel == 96
replace rell = . if rel == .
tab rell [iweight = wgt_sl], mi

/*

       rell |      Freq.     Percent        Cum.
------------+-----------------------------------
          1 |  4,779.799       16.43       16.43
          2 |15,044.0413       51.71       68.14
          3 | 2,978.7064       10.24       78.38
          4 | 174.368246        0.60       78.98
          5 |96.01538682        0.33       79.31
          . | 6,020.3954       20.69      100.00
------------+-----------------------------------
      Total | 29,093.326      100.00

*/

***The Graph Itself
graph hbar slum [aw=wgt_sl], ///
over(rell, relabel(1 "Catholic" 2 "Protestant" 3 ///
"Muslim" 4 "Not Religious" 5 "Other")) ///
title("Insufficiency of Urban Housing by Religious Group in 2010") ///
ytitle("Number of Inefficient Housing Traits Per Household") 
graph save "$Output\slum_religion_hbar.gph", replace

*Disagregated by sex of head of household 
graph hbar slum [aw=wgt_sl],over(v151, relabel(1 "M" 2 "F")) ///
over(rell, relabel(1 "Catholic" 2 "Protestant" 3 ///
"Muslim" 4 "Not Religious" 5 "Other")) ///
asyvars ///
title("Insufficiency of Urban Housing by Religious Group in 2010") ///
ytitle("Number of Inefficient Housing Traits Per Household") ///
bar(1, color(blue)) ///
bar(2, color(black)) 
graph save "$Output\slum_religionAndGender_hbar.gph", replace

********************************************************************************


********************************************************************************
******************SAVE THE WORKSPACE********************************************
********************************************************************************
save "$Output\2010_Figures.dta", replace
********************************************************************************
********************************************************************************
********************************************************************************




                 ****************************************
				************DHS DATA FOR 2010*************
				 ****************************************

				 
				 
				 
********************************************************************************		 
*******************Preparation of workspace*************************************

****************Macros
global Data "C:\Users\tc30\Desktop\Assignment\Data"
global Output "C:\Users\tc30\Desktop\Assignment\Output"

*******************Merge
use "$Data\MWIR7AFL.dta", clear
gen hhid = substr(caseid, 1, 12)
merge m:1 hhid using "$Data\MWHR7AFL.dta"


****************Scheme
set scheme plotplain


********************************************************************************
******************************WEIGHT STUFF**************************************
*Individual
gen wgt_sl = hv005/1000000

*Domestic violence 
gen wgt_vi = d005/1000000
********************************************************************************



********************************************************************************
*****************************CREATE SLUM LIKE BEFORE****************************
**************************The variables are the same****************************
********************************************************************************
*1) Urban rural
gen urban = 0 if hv025 !=.
replace urban = 1 if hv025 == 1

*2) Roof
gen roof_sub = 0
replace roof_sub = 1 if inlist(hv215, 11, 12, 21, 22, 23, 24)

*3) Wall
tab hv214 [iweight = wgt_sl]
gen wall_sub = 0
replace wall_sub = 1 if inlist(hv214,11, 12, 13, 21, 22)

*4) Floor
tab hv213 [iweight = wgt_sl]
gen floor_sub = 0
replace floor_sub = 1 if inlist(hv213, 11, 12, 13, 21, 22)

*5) Safe Drinking Water 
tab hv201 [iweight = wgt_sl]
gen NomuMizu_Sub = 0
replace NomuMizu_Sub = 1 if inlist(hv201, 13, 32, 42, 43, 51)

*6) Sanitation
tab hv205 [iweight = wgt_sl]
gen toi_sub = 0
replace toi_sub = 1 if inlist(hv205, 23, 31, 42, 43, 96, 99)


*Compilation of SLUM variable 
egen slum = rowtotal(roof_sub wall_sub floor_sub NomuMizu_Sub toi_sub)


*Descriptive statistics
tab slum [iweight = wgt_sl] if urban == 1

/*
       slum |      Freq.     Percent        Cum.
------------+-----------------------------------
          0 | 3,471.2784       65.92       65.92
          1 | 1,221.2362       23.19       89.12
          2 | 403.452552        7.66       96.78
          3 | 133.977951        2.54       99.32
          4 | 33.0490131        0.63       99.95
          5 | 2.65134501        0.05      100.00
------------+-----------------------------------
      Total | 5,265.6455      100.00


*/

display(100 - 65.92)
*34.08

sum slum if urban ==1 [aweight = wgt_sl], detail
/*

                            slum
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs               6,293
25%            0              0       Sum of wgt.  5,265.6455

50%            0                      Mean           .4891191
                        Largest       Std. dev.      .8007948
75%            1              5
90%            2              5       Variance       .6412723
95%            2              5       Skewness       1.828283
99%            3              5       Kurtosis       6.388232
*/


********************************************************************************
*************************CREATE VIOLENCE LIKE BEFORE****************************
**************************The variables are the same****************************
********************************************************************************
*Compile violence 
gen control = .
replace control = 0 if d102 == 0
replace control = 1 if d102 == 1 | d102 == 2 | d102 == 3 | d102 == 4 | d102 == 5 | d102 == 6
egen violence = rowtotal(control d104 d106 d107 d108)
replace violence = . if d102 ==.

*Summary statistics
tab violence [iweight = wgt_vi], mi
/*


   violence |      Freq.     Percent        Cum.
------------+-----------------------------------
          0 | 1,197.3202       18.77       18.77
          1 |  950.75171       14.90       33.67
          2 | 846.702566       13.27       46.95
          3 | 633.430644        9.93       56.88
          4 | 451.627382        7.08       63.96
          5 | 362.291004        5.68       69.64
          6 | 199.494716        3.13       72.76
          7 | 147.147254        2.31       75.07
          8 | 119.368819        1.87       76.94
          9 | 75.8580519        1.19       78.13
          . | 1,395.0077       21.87      100.00
------------+-----------------------------------
      Total |      6,379      100.00
*/


sum violence [aweight = wgt_vi], detail
/*
            violence
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs               5,406
25%            1              0       Sum of wgt.  4,983.9924

50%            2                      Mean           2.413143
                        Largest       Std. dev.      2.261033
75%            4              9
90%            6              9       Variance       5.112271
95%            7              9       Skewness       .9469271
99%            9              9       Kurtosis       3.231904

*/

sum violence [aweight = wgt_vi] if urban == 1, detail
/*
          violence
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs                 995
25%            0              0       Sum of wgt.  833.135949

50%            2                      Mean           2.274402
                        Largest       Std. dev.      2.192605
75%            3              9
90%            5              9       Variance       4.807518
95%            7              9       Skewness       1.020243
99%            9              9       Kurtosis       3.442409
*/

sum violence [aweight = wgt_vi] if urban == 0, detail
/*
     violence
-------------------------------------------------------------
      Percentiles      Smallest
 1%            0              0
 5%            0              0
10%            0              0       Obs               4,411
25%            1              0       Sum of wgt.  4,150.8564

50%            2                      Mean            2.44099
                        Largest       Std. dev.      2.273721
75%            4              9
90%            6              9       Variance       5.169807
95%            7              9       Skewness       .9321541
99%            9              9       Kurtosis       3.192483

*/


tab v012 [aweight = wgt_sl], sum(violence)
/*

respondent' |
  s current |               Summary of violence
        age |        Mean   Std. dev.       Freq.         Obs
------------+------------------------------------------------
         15 |   1.5646286   1.2768094           7           7
         16 |   2.0452945   2.0175783          31          30
         17 |     2.46781   1.7804711          58          61
         18 |   1.7706382   1.9774426         131         120
         19 |   2.2595604   2.3783183         163         163
         20 |   2.3022375   2.3306301         281         263
         21 |   2.0675788   2.0482731         216         225
         22 |   2.2299377   2.2170155         244         236
         23 |   2.5526674   2.2664131         260         256
         24 |   2.3801707   2.1672344         239         232
         25 |   2.5184106   2.1747532         247         253
         26 |   2.6479825   2.3468726         207         211
         27 |   2.4082737   2.2393071         277         266
         28 |   2.8023221   2.2430043         220         213
         29 |   2.3158427   2.0811671         231         236
         30 |   2.4964157    2.286945         275         258
         31 |   2.6828797   2.2490983         245         237
         32 |   2.4150082   2.3999383         184         202
         33 |   2.5827943   2.2609675         191         192
         34 |   2.7430272   2.0948201         162         163
         35 |   2.3935997   2.1654195         193         194
         36 |    2.118405   1.9488549         154         151
         37 |   2.3357138   2.4051602         123         137
         38 |   2.5618095   2.2788634         125         128
         39 |   2.7503945   2.6174125          95         103
         40 |   2.7908573   2.3671906         117         125
         41 |   2.5142148    2.309483         117         113
         42 |   2.3962356   2.2170569          95          90
         43 |   2.7752141   2.5138991         113         112
         44 |   2.1303025   2.3317778          67          67
         45 |   2.3310567   2.3084326         112         112
         46 |    2.412363    2.587529          70          68
         47 |   1.9568206   2.4943995          61          62
         48 |   1.9965482   1.6380169          59          55
         49 |   1.7344362   2.0355615          68          65
------------+------------------------------------------------
      Total |   2.4180228   2.2464329       5,440       5,406
*/


********************************************************************************


******************Violence figure for 2016**************************************
********************************************************************************
***************VIOLENCE URBAN AND RURAL IN 2016*********************************
********************************************************************************
bys v012: egen urb_vio = mean(violence) if urban == 1
bys v012: egen rur_vio = mean(violence) if urban == 0

twoway (scatter urb_vio v012, mcolor(red)) ///
(scatter rur_vio v012, mcolor(yellow)), ///
ytitle(Reported Number of Forms of Inter Partner Violence) ///
xtitle(Age) ///
title(Magnitude of Inter Partner Violence in 2016) ///
legend(label (1 "Urban") label(2 "Rural")) ///
xlabel(15(5)50) ///
ylabel(0(1)4) 
graph save "$Output\violence_age_scatter_urban_2016.gph", replace

*I want my graphs for violence in urban and rural areas to be together
graph combine  "$Output\violence_age_scatter_urban.gph" "$Output\violence_age_scatter_urban_2016.gph"

graph save "$Output\violence_urban_rural_year_scatter.gph", replace


*Disagregated by sex of head of household 
gen rel = v130 if v130!=99
gen rell = (rel == 1)
replace rell = 2 if inlist(rel, 2, 3, 4, 5)
replace rell = 3 if rel == 6
replace rell = 4 if rel == 7
replace rell = 5 if rel == 96
replace rell = . if rel == .
tab rell [iweight = wgt_sl], mi



graph hbar slum [aw=wgt_sl],over(v151, relabel(1 "M" 2 "F")) ///
over(rell, relabel(1 "Catholic" 2 "Protestant" 3 ///
"Muslim" 4 "Not Religious" 5 "Other")) ///
asyvars ///
title("Insufficiency of Urban Housing by Religious Group in 2017") ///
ytitle("Number of Inefficient Housing Traits Per Household") ///
bar(1, color(blue)) ///
bar(2, color(black)) 
graph save "$Output\slum_religionAndGender_hbar_2017.gph", replace

graph combine "$Output\slum_religionAndGender_hbar.gph" "$Output\slum_religionAndGender_hbar_2017.gph"

graph save "$Output\violence_urban_rural_year_scatter.gph", replace

********************************************************************************
******************SAVE THE WORKSPACE********************************************
********************************************************************************
save "$Output\2016_Figures.dta", replace
********************************************************************************
********************************************************************************



*This is a visualization of the trend of domestic violence in Malawi from 2010 to 2017. It has been about the same 

				***************************************************
			*************** 2010 and 2017 Together *******************
				***************************************************

			
			
			
********************************************************************************
*********************************Workspace**************************************
********************************************************************************
*Data
use "$Output\2016_Figures.dta", clear
append using "$Output\2010_Figures.dta"
set scheme plotplain

*Weights
drop wgt_sl wgt_vi
gen wgt_sl = hv005/1000000
gen wgt_vi = d005/1000000


********************************************************************************
**********GRAPHS ***************
********************************************************************************


********************************************************************************
*Updated violence variable
drop violence 
drop vio_age
drop control
gen control = .
replace control = 0 if d102 == 0
replace control = 1 if d102 == 1 | d102 == 2 | d102 == 3 | d102 == 4 | d102 == 5 | d102 == 6
egen violence = rowtotal(control d104 d106 d107 d108)
replace violence = . if d102 ==.
********************************************************************************




********************************************************************************
*scatterpoint for violence
*This is the best representation of the data out of all the graphs 
bys v012 v000: egen vio_age = mean(violence)
tab v012 [aweight = wgt_sl], sum(vio_age)
*There are so many more for the older women
*Is this because there has been more time for bad things to happen?

twoway (scatter vio_age v012 if v000 == "MW7", mcolor(red)) ///
(scatter vio_age v012 if v000 == "MW5", mcolor(green)), ///
ytitle(Reported Magnitude of Violence) ///
xtitle(Ages) title(Reported Interpartner Violence) ///
xlabel(15(5)50) ///
legend(label (1 "2016") label(2 "2010"))
graph save "$Output\Double_year_violence_age_scatter.gph", replace
********************************************************************************




********************************************************************************
*Scatterpoint for violence with urbanization subindicator 
*This one might get removed
drop urban
gen urban = 0 if hv025 !=.
replace urban = 1 if hv025 == 1


twoway (scatter vio_age v012 if v000 == "MW7" & urban == 1, mcolor(red)) ///
(scatter vio_age v012 if v000 == "MW7" & urban != 1, mcolor(blue)) ///
(scatter vio_age v012 if v000 == "MW5" & urban == 1, mcolor(green)) ///
(scatter vio_age v012 if v000 == "MW5" & urban == 0, mcolor(yellow)), ///
ytitle(Reported Magnitude of Violence) ///
xtitle(Ages) title(Reported Interpartner Violence) ///
xlabel(15(5)50) ///
legend(label (1 "2016") label(2 "2010"))
graph save "$Output\Double_year_violence_age_scatter.gph", replace
********************************************************************************




********************************************************************************
************A scatter / capsyn comparing the difference between 2010 and 2016
gen vio_16 = violence if v000 == "MW7"
gen vio_10 = violence if v000 == "MW5"

bys v012: egen vio_age_16 = mean(vio_16)
bys v012: egen vio_age_10 = mean(vio_10)

twoway (rcapsym vio_age_16 vio_age_10 v012) ///
(scatter vio_age v012 if v000 == "MW7", mcolor(red)) ///
(scatter vio_age v012 if v000 == "MW5", mcolor(green)), ///
title(Reported Interpartner Violence) ///
ytitle(Reported Magnitude of Violence) ///
xtitle(Ages) ///
xlabel(15(5)50) ///
legend(label (1 "") label(2 "2016") label(3 "2010"))
graph save "$Output\Vion_2010_2016_Compare", replace










**This is a separate visualization 
**I have a hypothesis that people in Malawi who are openly less religious are poorer for a variety of reasons 
**The visualization is the first thing to check
********************************************************************************
********************************************************************************
*************HOW INSUFFICIENT URBAN HOUSING VARYS WITH RELIGION*****************
********************************************************************************
drop rel
drop rell
gen rel = v130 if v130!=99

gen rell = (rel == 1)
replace rell = 2 if inlist(rel, 2, 3, 4, 5)
replace rell = 3 if rel == 6
replace rell = 4 if rel == 7
replace rell = 5 if rel == 96
replace rell = . if rel == .
tab rell
tab rell, mi
tab rel [iweight = wgt_sl]

graph hbar slum [aw=wgt_sl], over(v000, relabel(1 "2010" 2 "2016")) ///
over(rell, relabel(1 "Catholic" 2 "Protestant" 3 ///
"Muslim" 4 "Not Religious" 5 "Other")) ///
asyvars ///
title("Insufficient Urban Housing") ///
ytitle("Average Housing Insufficiency Magnitude") ///
bar(1, color(blue)) bar(2, color(black)) ///
legend(label(1 "2010") label(2 "2016"))
graph save "$Output\both_slum_religion_hbar_both.gph", replace

*graph hbar slum [aw=wgt_sl],over(v000, relabel(1 "2010" 2 "2016")) ///
*over(rel, relabel(1 "Catholic" 2 "CCAP" 3 ///
*"Anglican" 4 "Baptist" 5 "Other Chris" 6 ///
*"Muslim" 7 "Not Religious" 8 "Other")) ///
*asyvars ///
*title("Insufficient Urban Housing") ///
*ytitle("Average Housing Insufficiency Magnitude") ///
*bar(1, color(blue)) bar(2, color(black)) ///
*legend(label(1 "2010") label(2 "2016"))
*graph save "$Output\both_years_slum_religion_hbar.gph", replace



********************************************************************************
****************************LE END(?)*******************************************
********************************************************************************
