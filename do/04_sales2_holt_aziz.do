* 04_sales2_holt_aziz.do - Partie 3B : Holt et choix du modele
log using "output/logs/04_sales2_holt.log", replace text

* 1. Chargement et diagnostics de saisonnalite
use "data/raw/sales2.dta", clear
describe
summarize sales
tsset t

tsline sales, title("Serie sales2")
graph export "output/graphs/p3b_serie.png", replace

ac sales, lags(24) title("Correlogramme de sales2")
graph export "output/graphs/p3b_ac.png", replace

* 2. Ajout de 6 periodes pour les previsions (t = 81 a 86)
tsappend, add(6)

* 3. Modeles de Holt : fixes (0.3, 0.2) puis optimises par Stata
tssmooth hwinters holt_a = sales, parms(0.3 0.2) forecast(6)
tssmooth hwinters holt_opt = sales if t <= 80, forecast(6)
* 3b. Optionnel : Holt-Winters saisonnier (additif uniquement)
* Decommenter seulement si la saisonnalite est justifiee en 3B.1
* Remplacer ??? par la periode k retenue (ex : 4 ou 12)
* tssmooth shwinters hw_s = sales, parms(0.3 0.2 0.1) period(???) forecast(6)

* 4. Calcul des erreurs MAD et MSE sur t = 5 a 76 (meme plage que 3A)
* MSE = moyenne des erreurs au carre (et non la variance r(Var))
local debut = 5
local fin = 76

foreach m in holt_a holt_opt {
    * Alignement t : sales(t) - modele(t)
    quietly gen e_`m' = sales - `m'
    quietly gen a_`m' = abs(e_`m')
    quietly gen s_`m' = e_`m'^2

    quietly summarize a_`m' if t >= `debut' & t <= `fin'
    local mad_`m' = r(mean)
    quietly summarize s_`m' if t >= `debut' & t <= `fin'
    local mse_`m' = r(mean)

    display "`m' (t)   -> MAD = " %9.4f `mad_`m'' " | MSE = " %9.4f `mse_`m''

    * Verification aussi de l'alignement decale t-1 : sales(t) - modele(t-1)
    quietly gen e1_`m' = sales - L1.`m'
    quietly gen a1_`m' = abs(e1_`m')
    quietly gen s1_`m' = e1_`m'^2

    quietly summarize a1_`m' if t >= `debut' & t <= `fin'
    local mad1_`m' = r(mean)
    quietly summarize s1_`m' if t >= `debut' & t <= `fin'
    local mse1_`m' = r(mean)

    display "`m' (t-1) -> MAD = " %9.4f `mad1_`m'' " | MSE = " %9.4f `mse1_`m''
}

* 5. Graphique comparatif et export CSV (utile pour la Partie 4)
tsline sales holt_a holt_opt, title("Lissage de Holt sur sales2") ///
    legend(label(1 "Ventes") label(2 "Holt (0.3, 0.2)") label(3 "Holt optimise"))
graph export "output/graphs/p3b_holt.png", replace

export delimited t sales holt_a holt_opt e_holt_a e_holt_opt ///
    using "output/tables/p3b_holt.csv", replace

* 6. Previsions a 6 periodes (t = 81 a 86)
list t holt_a holt_opt in 81/86, noobs

log close