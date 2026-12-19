* 01_holt_yassine.do -- Partie 1 : lissage de Holt (Excel -> Stata)
do "do/00_setup.do"
log using "output/logs/01_holt.log", replace text
input t vente
 1 235
 2 112
 3 148
 4 216
 5 126
 6 213
 7 307
 8 181
 9 160
10 313
11 122
12 311
end
* Ajouter 4 lignes pour les periodes 13 a 16
set obs 16
replace t = _n

* Declarer la serie temporelle
tsset t

* Verifications
describe
tsset
list in 11/16

local alpha = 0.4     
local beta  = 0.7     
gen niv  = .          // niveau (L)
gen tend = .          // tendance (T)
gen prev = .          // prevision de la periode t

replace niv  = vente[1] in 1
replace tend = 0 in 1
replace prev = niv[1]+tend[1] in 1
*test 
list t vente niv tend prev in 1/3
* remplir 
forvalues i = 2/12 {
    replace prev =niv[`i'-1]+tend[`i'-1] in `i'
   
    replace niv  = `alpha'* vente[`i']+(1-`alpha')*(niv[`i'-1]+ tend[`i'-1]) in `i'
    
    replace tend = `beta'*(niv[`i']-niv[`i'-1])+(1-`beta')*tend[`i'-1] in `i'
}
format niv tend prev %9.4f
list t vente niv tend prev in 1/12, noobs
display %12.6f niv[12]
display %12.6f tend[12]

gen err    = prev- vente        // colonne G
gen abserr = abs(err)        // colonne H
list t vente prev err abserr in 1/12, noobs

summarize abserr if t >= 2 & t <= 12
display "EAM = " %9.4f r(mean)

gen h = t - 12 if t > 12
replace prev = niv[12]+h*tend[12] if t > 12
list t h prev in 13/16


tsline vente prev, title("Lissage de Holt - Ventes et previsions") legend(label(1 "Ventes") label(2 "Prevision"))
graph export "output/graphs/p1_holt.png", replace

export delimited t vente niv tend prev err abserr using "output/tables/p1_holt.csv", replace

tssmooth hwinters prev_st = vente if t <= 12, parms(`alpha' `beta') s0(235 0)
list t vente niv prev prev_st in 1/12, noobs
log close
