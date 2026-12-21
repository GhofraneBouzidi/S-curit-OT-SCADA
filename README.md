# Sécurité d'un système OT / SCADA — Procédé à quatre cuves

Étude de la **sécurité d'un système cyber-physique industriel** (OT / SCADA) sur le procédé
à quatre cuves de Johansson : modélisation, commande, automate (GRAFCET), **attaque à dynamique
nulle** (furtive) et **détection**. Réalisé sous MATLAB / Simulink.

## Auteurs
- **Ghofrane Bouzidi**
- **Donia El Manaa**

**Encadrant :** Karim Chabir

## Résumé du projet
Le procédé à 4 cuves est un système multivariable (2 entrées / 2 sorties). Le travail couvre
trois étapes :

1. **Construire** — modèle non linéaire des 4 cuves, 2 correcteurs PI, automate (GRAFCET) et
   supervision SCADA interactive sous Simulink.
2. **Attaquer** — construction d'une attaque à dynamique nulle au point non-minimal (P+) :
   invisible sur les sorties mesurées (`h1, h2`) tout en faisant diverger les états cachés
   (`h3, h4`).
3. **Détecter** — deux méthodes (capteur ajouté sur `h3` ; observateur + résidu) qui révèlent
   l'attaque en modifiant la structure de mesure.

## Contenu du dépôt
| Fichier | Description |
|---|---|
| `projet_complet.slx` | Modèle Simulink complet (système + SCADA + GRAFCET + attaque + détection) |
| `quad_tank_params.m` | Paramètres (à exécuter **avant** le modèle) |
| `quad_tank_sim.m` | Simulation du procédé 4 cuves + commande PI (courbes) |
| `attaque_dynamique_nulle.m` | Calcul et simulation de l'attaque à dynamique nulle |
| `detection_attaque.m` | Détection : capteur ajouté + observateur / résidu |
| `animation_projet3.m` | Animation pédagogique (schéma, pompes, attaque, détection) |
| `ajouter_grafcet.m` | Script d'ajout du bloc GRAFCET au modèle |
| `ajouter_securite.m` | Script d'ajout de la zone attaque + détection au modèle |
| `rapport.pdf` | Rapport complet du projet |

## Comment exécuter
1. Ouvrir MATLAB dans le dossier du projet.
2. Exécuter `quad_tank_params.m` (charge tous les paramètres).
3. Ouvrir et lancer `projet_complet.slx` (**Run**), ou lancer les scripts `.m` individuels
   (`attaque_dynamique_nulle.m`, `detection_attaque.m`, `animation_projet3.m`).

## Résultat principal
La furtivité d'une attaque à dynamique nulle repose sur la **structure des mesures** : la détecter
impose de changer cette structure (ajout d'un capteur / observateur). Conforme au cadre du papier
*Revealing Stealthy Attacks* (Teixeira, Sandberg, Johansson).

## Références
- K. H. Johansson, *The Quadruple-Tank Process*, IEEE TCST, 2000.
- A. Teixeira, H. Sandberg, K. H. Johansson, *Revealing Stealthy Attacks in Control Systems*.
