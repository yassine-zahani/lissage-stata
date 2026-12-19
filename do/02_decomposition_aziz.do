* 02_decomposition_aziz.do - Partie 2 : decomposition multiplicative
do "do/00_setup.do"
log using "output/logs/02_decomp.log", replace text

* 1. Saisie des donnees (16 trimestres)
input t annee trimestre ventes
1 1 1 4.8
2 1 2 4.1
3 1 3 6
4 1 4 6.5
5 2 1 5.8
6 2 2 5.2
7 2 3 6.8
8 2 4 7.4
9 3 1 6
10 3 2 5.6
11 3 3 7.5
12 3 4 7.8
13 4 1 6.3
14 4 2 5.9
15 4 3 8
16 4 4 8.4
end

* 2. Ajout des 4 trimestres de l'annee 5 (t = 17 a 20) et declaration serie temporelle
set obs 20
replace t = _n
replace annee = ceil(t/4)
replace trimestre = mod(t-1, 4) + 1
tsset t

* 3. Moyenne mobile centree d'ordre 4 : CMA(4)
tssmooth ma cma = ventes, weights(1 2 <2> 2 1)
replace cma = . if t < 3 | t > 14

* Verification manuelle de la formule Excel
gen cma_ver = (0.5*L2.ventes + L1.ventes + ventes + F1.ventes + 0.5*F2.ventes)/4
list t ventes cma cma_ver in 1/16, noobs

* 4. Rapport Y/CMA (contient S et l'irregulier I) puis indices saisonniers S
gen SI = ventes / cma

* Methode A : moyenne par trimestre en une commande
egen S = mean(SI), by(trimestre)

* Methode B : boucle trimestre par trimestre (pour verifier)
gen S_b = .
forvalues q = 1/4 {
    quietly summarize SI if trimestre == `q'
    replace S_b = r(mean) if trimestre == `q'
}
tabstat SI, by(trimestre) statistics(mean n)
list t trimestre SI S S_b in 1/8, noobs

* 5. Desaisonnalisation (Y / S)
gen ydes = ventes / S

* 6. Tendance par regression lineaire sur t = 1 a 16
regress ydes t if t <= 16
scalar b_hat = _b[t]
scalar a_hat = _b[_cons]
display "Pente (K40 Excel) = " b_hat " | Constante (L40 Excel) = " a_hat

gen tend = a_hat + b_hat * t

* 7. Previsions finales (S x T)
gen prev = S * tend
list t annee trimestre ventes prev in 13/20, noobs

* 8. Bonus : EAM (MAD) sur l'echantillon t = 1 a 16
gen abserr = abs(ventes - prev)
summarize abserr if t <= 16
display "EAM (MAD) Partie 2 = " r(mean)

* 9. Graphique et export CSV
tsline ventes prev, title("Decomposition saisonniere multiplicative") ///
    legend(label(1 "Ventes") label(2 "Modele St x Tt"))
graph export "output/graphs/p2_decomposition.png", replace

export delimited t annee trimestre ventes cma SI S ydes tend prev ///
    using "output/tables/p2_decomposition.csv", replace

log close