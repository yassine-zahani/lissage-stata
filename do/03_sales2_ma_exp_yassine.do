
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
* --- Etape 3A.4 : Erreurs MAD et MSE sur la plage commune t = 5 a 76 ---
local debut = 5
local fin   = 76

tempname memhold
tempfile res3a
postfile `memhold' str15 modele double mad mse using `res3a', replace

display _n "=== COMPARAISON DES 6 MODELES (t = `debut' a `fin') ==="
foreach m in ma3 ma5 ma7 w3 ses03 ses_opt {
    quietly gen e_`m' = sales - `m'
    quietly gen a_`m' = abs(e_`m')
    quietly gen s_`m' = (e_`m')^2

    * Moyenne des valeurs absolues (MAD) et moyenne des carres (MSE)
    quietly summarize a_`m' if t >= `debut' & t <= `fin'
    local mad = r(mean)

    quietly summarize s_`m' if t >= `debut' & t <= `fin'
    local mse = r(mean)

    display "`m' : MAD = " %9.4f `mad' " | MSE = " %10.4f `mse'
    post `memhold' ("`m'") (`mad') (`mse')
}
postclose `memhold'

* Verification de l'alignement t-1 pour ses03 et ses_opt (question 3A.4)
display _n "=== ALIGNEMENT PREVISION (t-1) POUR SES ==="
foreach m in ses03 ses_opt {
    quietly gen e_`m'_lag = sales - L1.`m'
    quietly gen a_`m'_lag = abs(e_`m'_lag)
    quietly gen s_`m'_lag = (e_`m'_lag)^2

    quietly summarize a_`m'_lag if t >= `debut' & t <= `fin'
    local mad = r(mean)

    quietly summarize s_`m'_lag if t >= `debut' & t <= `fin'
    local mse = r(mean)

    display "`m'_lag : MAD = " %9.4f `mad' " | MSE = " %10.4f `mse'
}

* --- Etape 3A.5 : Graphiques comparatifs et export CSV ---
tsline sales ma3 ma5 ma7, ///
    title("Moyennes mobiles centrees sur sales2") ///
    legend(label(1 "Ventes") label(2 "MA3") label(3 "MA5") label(4 "MA7"))
graph export "output/graphs/p3a_ma.png", replace

tsline sales ses03 ses_opt, ///
    title("Lissage exponentiel simple sur sales2") ///
    legend(label(1 "Ventes") label(2 "SES alpha=0.3") label(3 "SES optimal (0.7435)"))
graph export "output/graphs/p3a_ses.png", replace

* Export du tableau recapitulatif (6 lignes : modele, mad, mse)
preserve
use `res3a', clear
export delimited using "output/tables/p3a_comparaison.csv", replace
restore

log close
log close

