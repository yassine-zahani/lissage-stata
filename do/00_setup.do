* 00_setup.do : a lancer depuis la racine du depot
clear all
set more off

* Creation des dossiers de sortie (capture ignore l'erreur si le dossier existe deja)
capture mkdir "output"
capture mkdir "output/graphs"
capture mkdir "output/tables"
capture mkdir "output/logs"

* Verification du dossier courant (doit etre la racine du depot)
display "Dossier courant : " c(pwd)