# Développer des modules Dolibarr en local

Le même projet fonctionne avec des images Linux AMD64 et ARM64. Les modules que vous créez dans `custom/` sont partagés entre les deux versions. Chaque version conserve sa propre base, ses documents et sa boîte de réception de test.

## Premier démarrage

Sur Mac Apple Silicon, installer [Docker Desktop pour Apple Silicon](https://docs.docker.com/desktop/setup/install/mac-install/), l'ouvrir et attendre que le moteur soit prêt. Placer le dépôt dans votre dossier personnel. Sur Linux, utiliser Docker Engine avec le plugin Compose v2 récent ou supérieur. Le lanceur utilise aussi curl et OpenSSL. Aucun PHP ou serveur SQL à installer sur le poste.

Ouvrir un terminal à la racine du dépôt et exécuter sans sudo

```sh
./dev start
```

Le premier lancement nécessite Internet pour télécharger les archives et construire l'image PHP. Attendre la confirmation des tests avant d'ouvrir [Dolibarr](http://localhost:8080). Utiliser le compte **admin** et la valeur de **ADMIN_PASSWORD** dans le fichier caché `.env` à la racine du projet. Pour afficher uniquement cette ligne dans votre terminal personnel, utiliser `grep '^ADMIN_PASSWORD=' .env`.

Conserver ce fichier sur le poste. Sa suppression désynchroniserait les identifiants de la base persistante. Chaque développeur génère son propre fichier au premier démarrage.

## Choisir une version

| Usage | Démarrage | Dolibarr | Mailpit |
| --- | --- | --- | --- |
| Développement courant | `./dev start` | [24.0.5](http://localhost:8080) | [Courriels](http://localhost:8025) |
| Vérification WooSync | `./dev start 23` | [23.0.4](http://localhost:8081) | [Courriels](http://localhost:8026) |

[WooSync 14.0.77](https://git.open-dsi.fr/dolibarr-extension/ecommerceng/-/blob/14.0.77/.opendsi_info.json) déclare Dolibarr 14 à 23 et PHP jusqu'à 8.4. Son utilisation avec [Dolibarr 24.0.5](https://github.com/Dolibarr/dolibarr/releases/tag/24.0.5) est expérimentale. Le projet utilise PHP 8.3, MariaDB 11.4 et les sources officielles de chaque version. Les deux modules ModuleBuilder et WooSync sont activés au démarrage.

Pour économiser la mémoire, lancer une seule version à la fois. Si les deux tournent, utiliser deux profils de navigateur pour éviter le partage de cookies sur localhost.

## Créer un premier module

1. Ouvrir [ModuleBuilder](http://localhost:8080/modulebuilder/index.php) après connexion. Renseigner une société fictive si Dolibarr demande de finir la configuration.
2. Créer un module avec un nom technique unique, par exemple `suivifuts`. Choisir le répertoire externe `custom`.
3. Ouvrir le nouveau dossier dans l'éditeur. Les modifications PHP sont visibles après actualisation de la page. Pour ajouter un module existant, placer son dossier directement sous `custom/`.
4. Activer le module dans **Configuration → Modules/Applications**. Tester avec des données fictives. Refaire l'activation dans l'autre version si nécessaire.
5. Exécuter `./dev test`. Vérifier les fichiers avec `git status` avant tout partage. Le générateur peut aussi produire un ZIP pour la recette.

La [documentation ModuleBuilder](https://wiki.dolibarr.org/index.php/Module_ModuleBuilder) décrit les objets, menus et permissions. Le dossier `custom/ecommerceng` est réservé au volume WooSync en lecture seule. Il apparaît vide sur le poste. Les dépendances PHP sont installées dans l'image avec le fichier composer.lock du module.

## Commandes courantes

| Commande | Effet |
| --- | --- |
| `./dev status` | Afficher les services et leur état |
| `./dev logs` | Afficher les dernières traces du serveur web |
| `./dev test` | Vérifier les pages locales, les modules actifs, l'écriture et la syntaxe PHP des extensions |
| `./dev stop` | Arrêter en conservant les données |
| `./dev start` | Démarrer ou reconstruire si nécessaire |

Ajouter `23` à chaque commande pour cibler l'autre instance. Exemple avec `./dev stop 23`. Éviter `docker compose down -v` qui supprime les volumes de données.

## Limites et dépannage

- Les ports sont liés à 127.0.0.1. Seul Nginx publie les interfaces. PHP, Mailpit et MariaDB restent sur un réseau Docker interne. Les courriels PHP arrivent dans Mailpit. Aucune boutique WooCommerce ou tâche de synchronisation n'est configurée. Ne jamais saisir de clés réelles.
- En cas de port occupé, vérifier les services locaux avant de relancer. Sur Mac, autoriser Docker Desktop à partager le dossier du dépôt en cas d'erreur de montage.
- Si une empreinte diffère, vérifier la provenance de l'archive dans `scripts/download.sh` avant de renouveler le cache. Les archives sont exclues de Git.
- Les contrôles automatiques ne couvrent pas les règles métier. Vérifier la version cible et tester en recette avant tout déploiement.


Créer un nouveau module aller sur 
http://localhost:8080/modulebuilder/index.php?module=initmodule