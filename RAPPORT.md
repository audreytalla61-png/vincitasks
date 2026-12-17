# Rapport de TP – CI/CD M1

Nom(s) :audrey bertille medjou 
Dépôt : https://github.com/audreytalla61-png

## Jour 1 – Contrôle des changements et premier pipeline
Étape 1 · Créer le dépôt
$ pytest
================================================================= test session starts ==================================================================
platform win32 -- Python 3.13.0, pytest-8.3.3, pluggy-1.7.0
rootdir: C:\Users\medjo\Downloads\vincitasks
collected 6 items                                                                                                                                       

tests\test_tasks.py ......                                                                                                                        [100%]

================================================================== 6 passed in 0.11s ===================================================================
(.venv) 

$ ruff check . 
All checks passed!
(.venv) 
Étape 3 et 4 – Protection de la branche principale

Un Ruleset a été créé afin de protéger la branche principale main. Son statut est défini sur Active.

Les règles de protection configurées sont :

-Restrict deletions : empêche la suppression accidentelle ou malveillante de la branche principale.

-Block force pushes : empêche la réécriture de l'historique Git et la perte de commits.

-Require a pull request before merging : impose le passage par une Pull Request avant toute fusion.

-Require approvals : permet de faire vérifier les modifications par un autre contributeur avant leur fusion.

-Dismiss stale pull request approvals when new commits are pushed : invalide les anciennes approbations lorsqu'un nouveau commit est ajouté.

-Require review from Code Owners : impose une revue par les responsables des fichiers concernés.

-Require conversation resolution before merging : oblige à résoudre les conversations de revue avant la fusion.

-La liste de contournement (Bypass list) est laissée vide afin d'éviter le contournement des règles.

-Le nombre d'approbations obligatoires est configuré conformément à la situation de travail : 1 en binôme ou 0 en travail individuel, avec une relecture par un autre contributeur.
![alt text](<Capture d'écran 2026-12-15 154351.png>)
Étape 5 – Création d'une Pull Request

Une nouvelle fonctionnalité a été développée sur la branche feat/priorite-taches.

L'objectif était d'ajouter un champ priority aux tâches, avec trois valeurs autorisées :

basse ;

normale ;

haute.

La valeur par défaut est normale.

Les modifications ont concerné :

app/db.py : ajout de la colonne priority dans la table tasks.

app/routes.py : lecture, validation et restitution de la priorité dans les réponses JSON.

tests/test_tasks.py : ajout de tests pour vérifier la priorité par défaut et le rejet d'une priorité invalide avec un code HTTP 400.

![alt text](<Capture d'écran 2026-12-15 160504.png>)

Étape 6 – Bilan des règles de protection

Les règles configurées permettent de sécuriser la branche principale, de limiter les modifications non vérifiées et d'améliorer la qualité des contributions.

Étape 7 – Création du workflow CI

Un workflow GitHub Actions a été créé dans le fichier .github/workflows/ci.yml.

Il se déclenche lors d'un push sur main ou lorsqu'une Pull Request cible cette branche.

Le workflow permet :

de récupérer le code source ;

d'installer Python ;

d'installer les dépendances du projet ;

de vérifier la qualité du code avec Ruff ;

d'exécuter les tests automatisés avec Pytest ;

de générer un rapport de tests au format JUnit.
Étape 8 – Observation de l'exécution

Après le push et la création de la Pull Request, j'ai observé l'exécution du workflow dans GitHub Actions.

Les durées relevées sont :

Durée totale du job : 15s

Durée de l'installation pip install : 9s

Ces mesures permettent d'évaluer le temps nécessaire à l'exécution du pipeline et d'identifier les étapes les plus coûteuses.
Étape 9 – Échec volontaire d'un test

Afin de vérifier le fonctionnement du pipeline, j'ai volontairement modifié le test test_health pour qu'il attende la valeur ko au lieu de ok.

Après le push, GitHub Actions a détecté l'échec du test. Les logs ont permis d'identifier une erreur d'assertion entre la valeur attendue et la valeur réellement retournée par l'application.

Le job de test a échoué après 9 secondes d'exécution.

Le temps entre le push et la prise de connaissance de l'échec est de [à compléter].

Cette durée est importante pour l'équipe car elle permet de détecter rapidement les erreurs, de faciliter leur correction et d'éviter qu'un code défectueux soit intégré à la branche principale.

La modification a ensuite été annulée avec la commande git revert HEAD, puis envoyée sur GitHub. Le pipeline a ainsi pu être relancé avec le test corrigé.
![alt text](<etape 9Q3.png>)
![alt text](<Capture d'écran 2026-12-15 160504.png>)
Étape 10 – Deux jobs et matrice Python

Le workflow a été amélioré avec deux jobs distincts :

Job lint :

Installation de Python 3.12.

Installation des dépendances.

Vérification du code avec Ruff.

Job test :

Dépend du job lint grâce à needs: lint.

Exécution avec une matrice Python 3.11 et 3.12.

Génération d'un rapport JUnit pour chaque version.

L'utilisation d'une matrice permet de vérifier la compatibilité du projet avec plusieurs versions de Python.

Le rapport JUnit est archivé avec actions/upload-artifact@v4, même si les tests échouent, grâce à la condition if: always().

![alt text](<tpc etape 10-1.png>)
![alt text](<tpc etape 10.png>)
Étape 11 – Mise en cache des dépendances

Le cache pip a été activé avec actions/setup-python@v5.

Cette configuration permet de réutiliser les dépendances précédemment téléchargées afin de réduire le temps d'installation lors des exécutions suivantes.

Les durées relevées sont :
![alt text](<etape 11-1.png>)
![alt text](etape111-1.png)
Étape 12 – Rendre le pipeline obligatoire

Dans le Ruleset de la branche main, la règle Require status checks to pass a été activée.

Les trois vérifications obligatoires sont :

Lint (Ruff).

Tests Python 3.11.

Tests Python 3.12.

La règle Require branches to be up to date before merging a également été activée.

Ces mécanismes empêchent la fusion d'une Pull Request lorsque les vérifications obligatoires échouent ou que la branche n'est pas à jour.

Une Pull Request contenant un test volontairement cassé permet de vérifier que la fusion est bloquée.
![alt text](ETAP112-1.png)

![alt text](etap12-1.png)
Étape 13 – Badge CI et annulation des exécutions obsolètes

Un badge CI a été ajouté en haut du fichier README.md afin d'afficher l'état du workflow directement sur la page d'accueil du projet.

Le bloc concurrency a également été ajouté au workflow :

group: ci-${{ github.ref }} permet de regrouper les exécutions par référence Git.

cancel-in-progress: true permet d'annuler une ancienne exécution encore en cours lorsqu'une nouvelle exécution est déclenchée dans le même groupe.

Cette configuration évite de consommer inutilement des ressources GitHub Actions et permet de privilégier les modifications les plus récentes.
![alt text](image.png)



## Jour 2 – Build, versionnement et déploiement continu
Étape 2 · Tester en local

![alt text](VERIF2.png)

Étape 3 · Publier l'image depuis le pipeline

![alt text](etp3ver.png) 

![alt text](<etap3 verf.png>)

 ![alt text](<validation etap3.png>)

![alt text](etp3.png)

Étape 4 – Première version

La première version livrable de l'application a été créée
avec le tag Git v1.0.0.

Le push du tag a déclenché automatiquement le pipeline CD.
La construction et la publication de l'image Docker ont réussi
en 44 secondes.

![alt text](etap4V.png)

![alt text](etap4.png)

Étape 5 · Créer les environnements

![alt text](eta5.png)

Étape 6 · Jobs de déploiement

![alt text](etap6.png)

Étape 7 · Dérouler le processus complet

![alt text](etap7.png)

Étape 8 · Release automatique

![alt text](<etap8 v1.1.0.png>)

 ![alt text](etap8.png)

 Étape 9 · Workflow de retour arrière

 ![alt text](etap9.png)

 Étape 10 · Exercice d'incident 
 Exemple fictif :
Événement	                        Heure
Décision d'incident	                09h30
Test de fumée réussi	            09h34
Temps de restauration	            4 minutes
 ![alt text](/etap10.png)


## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)  
Étape 1 · Inventaire des secrets

Fichier et ligne	Règle Gitleaks	Résultat	            Justification
app/config.py:10	generic-api-key	Secret détecté	        Une clé d'accès est écrite directement dans le code source.
app/config.py:10	generic-api-key	Même secret détecté	    La même clé apparaît dans un autre commit 

                                                                    l'historique Git.

Étape 2 · Procédure de remédiation 

1. Révoquer immédiatement les secrets exposés
2. Vérifier l'absence d'utilisation frauduleuse
3. Prévenir les futures expositions

Étape 3 · Externaliser les secrets

## Jour 4 – DAST, non-régression, performance du pipeline
