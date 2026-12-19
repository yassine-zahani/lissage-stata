
do "do/00_setup.do"
log using "output/logs/03_sales2_ma_exp.log", replace text
use "data/raw/sales2.dta", clear
describe
summarize sales

tsset t
tsline sales, title("Serie brute sales2") xtitle("Periode t") ytitle("Ventes")
graph export "output/graphs/p3a_serie.png", replace

tssmooth ma ma3 = sales, window(1 1 1)
tssmooth ma ma5 = sales, window(2 1 2)
tssmooth ma ma7 = sales, window(3 1 3)

tssmooth ma w3 = sales, weights(1 <2> 1)
tssmooth ma w5 = sales, weights(1 2 <3> 2 1)

* Verification manuelle de ma3
gen ver3 = (L1.sales + sales + F1.sales)/3
assert abs(ma3 - ver3) < 0.01 if t >= 2 & t <= 79

list t sales ma3 ma5 ma7 w3 in 1/8, noobs
list t sales ma3 ma5 ma7 w3 in 76/80, noobs

tssmooth exponential ses03 = sales, parms(0.3)
tssmooth exponential ses_opt = sales
tssmooth exponential ses01 = sales, parms(0.1)
tssmooth exponential ses07 = sales, parms(0.7)

* Visualisation rapide de l'effet d'alpha
tsline sales ses01 ses03 ses07 ses_opt, ///
    title("Lissage exponentiel simple - effet d'alpha") ///
    legend(label(1 "Ventes") label(2 "alpha=0.1") label(3 "alpha=0.3") label(4 "alpha=0.7") label(5 "alpha optimal"))

log close

