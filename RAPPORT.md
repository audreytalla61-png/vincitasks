# Rapport de TP – CI/CD M1

Nom(s) :audrey bertille medjou 
Dépôt : https://github.com/audreytalla61-png

## Jour 1 – Contrôle des changements et premier pipeline
### Étape 1 · Créer le dépôt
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
### Étape 3 et 4 – Protection de la branche principale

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
### Étape 5 – Création d'une Pull Request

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

### Étape 6 – Bilan des règles de protection

Les règles configurées permettent de sécuriser la branche principale, de limiter les modifications non vérifiées et d'améliorer la qualité des contributions.

### Étape 7 – Création du workflow CI

Un workflow GitHub Actions a été créé dans le fichier .github/workflows/ci.yml.

Il se déclenche lors d'un push sur main ou lorsqu'une Pull Request cible cette branche.

Le workflow permet :

de récupérer le code source ;

d'installer Python ;

d'installer les dépendances du projet ;

de vérifier la qualité du code avec Ruff ;

d'exécuter les tests automatisés avec Pytest ;

de générer un rapport de tests au format JUnit.

### Étape 8 – Observation de l'exécution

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
![alt text](capture./etape111-1.png)

### Étape 12 – Rendre le pipeline obligatoire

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

### Étape 13 – Badge CI et annulation des exécutions obsolètes

Un badge CI a été ajouté en haut du fichier README.md afin d'afficher l'état du workflow directement sur la page d'accueil du projet.

Le bloc concurrency a également été ajouté au workflow :

group: ci-${{ github.ref }} permet de regrouper les exécutions par référence Git.

cancel-in-progress: true permet d'annuler une ancienne exécution encore en cours lorsqu'une nouvelle exécution est déclenchée dans le même groupe.

Cette configuration évite de consommer inutilement des ressources GitHub Actions et permet de privilégier les modifications les plus récentes.
![alt text](image.png)



## Jour 2 – Build, versionnement et déploiement continu

### Étape 2 · Tester en local

![alt text](VERIF2.png)

### Étape 3 · Publier l'image depuis le pipeline

![alt text](etp3ver.png) 

![alt text](<etap3 verf.png>)

 ![alt text](<validation etap3.png>)

![alt text](etp3.png)

### Étape 4 – Première version

La première version livrable de l'application a été créée
avec le tag Git v1.0.0.

Le push du tag a déclenché automatiquement le pipeline CD.
La construction et la publication de l'image Docker ont réussi
en 44 secondes.

![alt text](etap4V.png)

![alt text](etap4.png)

### Étape 5 · Créer les environnements

![alt text](eta5.png)

### Étape 6 · Jobs de déploiement

![alt text](etap6.png)

### Étape 7 · Dérouler le processus complet

![alt text](etap7.png)

### Étape 8 · Release automatique

![alt text](<etap8 v1.1.0.png>)

 ![alt text](etap8.png)

### Étape 9 · Workflow de retour arrière

 ![alt text](etap9.png)

### Étape 10 · Exercice d'incident 
 Exemple fictif :
Événement	                        Heure
Décision d'incident	                09h30
Test de fumée réussi	            09h34
Temps de restauration	            4 minutes
 ![alt text](/etap10.png)


## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)  
### Étape 1 · Inventaire des secrets

Fichier et ligne	Règle Gitleaks	Résultat	            Justification
app/config.py:10	generic-api-key	Secret détecté	        Une clé d'accès est écrite directement dans le code source.
app/config.py:10	generic-api-key	Même secret détecté	    La même clé apparaît dans un autre commit 

                                                                    l'historique Git.

### Étape 2 · Procédure de remédiation 

1. Révoquer immédiatement les secrets exposés
2. Vérifier l'absence d'utilisation frauduleuse
3. Prévenir les futures expositions

### Étape 3 · Externaliser les secrets

![alt text](capture/tp3et3.png)

### Étape 4 · gitleaks en CI et en pre-commit

![alt text](capture/etap4tpA.png)

### Étape 5 · Durcir les workflows

![alt text](capture/etap5tp3.png)

### Étape 6 · Dependabot

![alt text](capture/etap6tp3.png)


### Étape 8 · Rendre les contrôles obligatoires
Report Summary

┌──────────────────────────────────────────────────────────────────────────────────┬────────────┬─────────┬─────────────────┐
│                                      Target                                      │    Type    │ Secrets │ Vulnerabilities │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ vincitasks:local (debian 13.8)                                                   │   debian   │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/PyYAML-6.0.2.dist-info/METADATA             │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/blinker-1.9.0.dist-info/METADATA            │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/certifi-2026.11.20.dist-info/METADATA       │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/charset_normalizer-3.5.3.dist-info/METADATA │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/click-8.5.1.dist-info/METADATA              │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/flask-3.1.3.dist-info/METADATA              │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/gunicorn-22.0.0.dist-info/METADATA          │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/idna-3.22.dist-info/METADATA                │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/itsdangerous-2.2.0.dist-info/METADATA       │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/jinja2-3.1.6.dist-info/METADATA             │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/markupsafe-3.0.4.dist-info/METADATA         │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/packaging-26.4.dist-info/METADATA           │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/pip-25.0.1.dist-info/METADATA               │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/requests-2.33.0.dist-info/METADATA          │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/urllib3-2.8.1.dist-info/METADATA            │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ install/lib/python3.12/site-packages/werkzeug-3.1.9.dist-info/METADATA           │ python-pkg │    -    │        0        │
├──────────────────────────────────────────────────────────────────────────────────┼────────────┼─────────┼─────────────────┤
│ usr/local/lib/python3.12/site-packages/pip-25.0.1.dist-info/METADATA             │ python-pkg │    -    │        0        │
└──────────────────────────────────────────────────────────────────────────────────┴────────────┴─────────┴─────────────────┘
Legend:
- '-': Not scanned
- '0': Clean (no security findings detected)
![alt text](<capture/validation etap9TP3C.png>)

### Étape 10 – Mise à jour des dépendances

Les dépendances Python ont été mises à jour dans `requirements.txt` afin d'utiliser des versions ne présentant aucune vulnérabilité connue lors de l'audit.

**Vérifications effectuées :**

- `pip-audit -r requirements.txt` : aucune vulnérabilité connue détectée.
- `pytest -v` : les 9 tests passent avec succès, dont les 3 tests de sécurité.
- `pip check` : aucune dépendance incompatible ou manquante.

**Résultat :** les dépendances sont cohérentes, l'audit est propre et les tests fonctionnels et de sécurité sont validés.
![alt text](capture/ETAP10TP3C.png) 
![alt text](capture/etap10tp3.png) 
![alt text](<capture/valdation etap0TP3C.png>)

### Étape 11 · Documenter une exception
Création du fichier .trivyignore à la racine du projet.

Une exception fictive a été ajoutée sous forme de commentaire afin de démontrer le format attendu :

Identifiant : CVE-2099-00001 (fictif).

Justification : démonstration du mécanisme d'exception.

Validation : responsable sécurité du projet (à renseigner).

Expiration : 17 janvier 2027, soit 30 jours maximum après sa création.

L'exception reste commentée et n'est donc pas appliquée au scan. Aucune vulnérabilité réelle n'est masquée par cet exemple.

### Étape 12 – Matrice de conformité PSSI

| Règle | Contrôle automatisé | Où dans le pipeline | Preuve produite | Limite ou risque résiduel |
|---|---|---|---|---|
| R1 | Oui – Gitleaks détecte les secrets dans le dépôt. | Workflow `security.yml`, job `secrets`. | Rapport d'exécution Gitleaks réussi. | La détection ne garantit pas la révocation d'un secret exposé. La rotation doit être réalisée manuellement sous 24 h. |
| R2 | Non couverte – La revue humaine et l'approbation avant déploiement ne sont pas garanties par le pipeline seul. | Pull Request vers `main`, avec protection de branche à configurer. | Workflow déclenché sur les Pull Requests. | Proposition : imposer une approbation par une personne distincte de l'auteur et interdire le déploiement avant validation. |
| R3 | Oui – Audit des dépendances et analyse des vulnérabilités de l'image. | Workflow `security.yml`, jobs `sca` et `image`. | Résultats `pip-audit` et Trivy ; aucune vulnérabilité Python connue détectée lors du dernier audit. | Les vulnérabilités sans correctif disponible peuvent subsister et nécessitent une surveillance. |
| R4 | Partiellement couverte – Bandit bloque les anomalies de sévérité moyenne ou supérieure ; Semgrep est exécuté mais non bloquant. | Workflow `security.yml`, jobs `bandit` et `sast`. | Exécution Bandit sans anomalie moyenne ou élevée ; rapport SARIF Semgrep. | Proposition : rendre Semgrep bloquant pour appliquer pleinement la règle R4. |
| R5 | Oui – Image Docker basée sur une image minimale, exécution avec un utilisateur non privilégié et scan Trivy. | `Dockerfile`, job `image` du workflow `security.yml`. | Dockerfile et rapport d'analyse Trivy de l'image. | L'image de base et ses paquets système peuvent encore présenter des vulnérabilités sans correctif disponible. |
| R6 | Oui – Génération d'un SBOM au format CycloneDX. | Workflow `security.yml`, job `image`. | Fichier `sbom.cdx.json` archivé comme artefact pendant 90 jours. | La conservation et l'exploitation du SBOM au-delà de cette durée ne sont pas garanties. |
| R7 | Partiellement couverte – Permissions GitHub Actions limitées au strict nécessaire et utilisation de variables d'environnement pour les secrets. | Déclarations `permissions` dans les workflows et configuration de l'application. | Fichiers YAML des workflows et `app/config.py`. | La gestion complète des secrets dans un coffre dédié et la vérification de tous les comptes techniques restent à formaliser. |
| R8 | Partiellement couverte – Fichier `.trivyignore` prévu pour documenter les dérogations. | Racine du dépôt, fichier `.trivyignore`. | Fichier `.trivyignore` et documentation de l'exception dans `RAPPORT.md`. | Aucune dérogation réelle ne doit être appliquée sans justification, validation du RSSI et expiration sous 30 jours. |
| R9 | Non couverte – Aucun test dynamique automatisé en environnement de recette n'est actuellement démontré. | Environnement de recette, hors pipeline actuel. | Les tests `pytest` vérifient certains comportements de sécurité, mais ne constituent pas un test DAST en recette. | Proposition : intégrer OWASP ZAP sur une application déployée en recette avant la mise en production. |
| R10 | Partiellement couverte – Le SBOM est conservé pendant 90 jours comme artefact. | Workflow `security.yml`, étape d'archivage du SBOM. | Configuration `retention-days: 90`. | La conservation des journaux GitHub Actions pendant au moins 90 jours reste à vérifier dans les paramètres du dépôt. |

**Bilan :** le pipeline automatise plusieurs contrôles de sécurité, notamment la détection des secrets, l'analyse des dépendances, l'analyse statique et le scan des images Docker. Certaines exigences restent partielles ou non couvertes et nécessitent des mesures complémentaires, notamment la revue humaine des Pull Requests, les tests dynamiques en recette et la conservation des preuves.

## Jour 4 – DAST, non-régression, performance du pipeline
