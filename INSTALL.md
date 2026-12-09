# INSTALL : développement et déploiement

Les deux se font par le Makefile, comme pour card-api : `make` seul liste
les cibles. Prérequis : Docker et le plugin compose v2, `git` et `curl`.

## Développement

```bash
make up        # .env créé au premier appel, puis construction et lancement
make status    # conteneurs, et nombre de concepts servis
```

Le thésaurus est sur http://127.0.0.1:8002/ (port réglable,
`THESAURUS_PORT`). `PUBLIC_URL` reste vide en développement.

Ce que fait `make up` : résoudre `CARD_REF` (par défaut `main`) en
commit, télécharger le `docs/card.ttl` de ce commit dans `build/`,
construire les deux images et les lancer. Fuseki charge le fichier à la
construction, avec `fuseki/labels.ttl`, puis applique `fuseki/links.rq`.
Un changement de card ne se voit donc qu'au `make up` ou `make update`
suivant.

## Déploiement (VM)

La VM a déjà Docker et l'Apache qui sert card-api (cf. l'INSTALL de
card-api). Le thésaurus n'a pas encore son propre nom : il prend un
chemin dans le site HTTPS de card-api, derrière un mot de passe.

```bash
# à côté de /opt/card-api, et de la même façon
sudo mkdir -p /opt/card-thesaurus && sudo chown "$USER": /opt/card-thesaurus
git clone https://github.com/lou-heraut/card-thesaurus.git /opt/card-thesaurus
cd /opt/card-thesaurus
ss -ltn | grep ':8002 '   # rien ne doit répondre, sinon régler THESAURUS_PORT
free -h                   # il faut environ 350 Mio de libre (cf. plus bas)
make env       # puis éditer .env : PUBLIC_URL, et THESAURUS_PORT si 8002 est pris
make up
make status
make apache    # deux fois la première fois, cf. ci-dessous
```

`make up` doit joindre GitHub (`github.com`,
`raw.githubusercontent.com`), Quay (`quay.io`, l'image de Skosmos),
Maven Central (`repo1.maven.org`, Fuseki) et Docker Hub (l'image Java).
card-api n'emploie que les premiers et le dernier : si la VM filtre ses
sorties, l'erreur nomme l'adresse refusée. Les recettes n'exigent pas
BuildKit, essayé avec l'ancien constructeur de Docker le 2026-12-09.

**Les ports.** Sur une machine, chaque programme qui attend des
connexions écoute sur un numéro qui lui est propre. Apache écoute le
monde sur 80 et 443, et passe chaque demande au service concerné, qui
écoute sur la boucle locale (`127.0.0.1`), invisible de l'extérieur. Sur
la VM de card-api, 8000 et 8001 sont déjà pris par deux autres services
(relevé dans leurs dépôts le 2026-12-09), d'où 8002 pour Skosmos. Fuseki
n'en prend aucun : seul Skosmos lui parle, par le réseau privé que
Docker crée entre les conteneurs d'un même projet, où il le joint sous
le nom `fuseki`. Personne d'autre ne peut donc l'interroger, et il ne
peut entrer en conflit avec aucun port.

`PUBLIC_URL` est l'adresse complète, par exemple
`https://api.example.org/thesaurus/`. `make apache` en tire le site
(`api.example.org`) et le chemin (`/thesaurus`). La cible :

1. écrit `/etc/apache2/card-thesaurus.conf`, le chemin vers
   `127.0.0.1:THESAURUS_PORT`, fermé par un mot de passe et marqué
   `X-Robots-Tag: noindex`
2. demande le mot de passe s'il n'existe pas encore (compte `card`,
   fichier `/etc/apache2/card-thesaurus.htpasswd`). Il se change par
   `sudo htpasswd /etc/apache2/card-thesaurus.htpasswd card`
3. cherche le site HTTPS actif de ce nom et vérifie qu'il inclut le
   bloc. La première fois, il ne l'inclut pas : la cible dit quel
   fichier ouvrir (celui que certbot a écrit pour card-api, en
   `-le-ssl.conf`), quelle ligne ajouter dans `<VirtualHost *:443>`, et
   s'arrête sans rien recharger :

   ```apache
   IncludeOptional /etc/apache2/card-thesaurus.conf
   ```

   Relancer alors `make apache`, qui vérifie la configuration et recharge
   Apache.

La ligne s'ajoute à la main parce que ce fichier appartient au site de
card-api, et qu'une cible d'un dépôt ne modifie pas celui d'un autre.
`IncludeOptional` ne casse rien si le bloc disparaît. Le chemin passe
avant le reste du site, où que soit la ligne. Ces points ont été essayés
le 2026-12-09 sur un Apache local qui reproduit le site de card-api :
mot de passe demandé, `/thesaurus` redirigé vers `/thesaurus/`,
`/thesaurusfoo` et le reste du site toujours servis par l'API.

Mettre à jour (le dépôt, puis card.ttl à la révision de `CARD_REF`) :

```bash
make update
```

Retirer le thésaurus : `make down`, supprimer
`/etc/apache2/card-thesaurus.conf`, puis `sudo systemctl reload apache2`.
La ligne d'inclusion peut rester.

## Ce que ça coûte

Mesuré le 2026-12-09 en local, sur le corpus de `main` :

| conteneur | mémoire         | image  |
|-----------|-----------------|--------|
| fuseki    | ~300 Mio        | 580 Mo |
| skosmos   | ~45 Mio         | 430 Mo |

Fuseki est plafonné à 512 Mio (`FUSEKI_JAVA_OPTIONS`). Une page répond
en 40 à 130 ms. Celle d'un concept aligné sur un vocabulaire extérieur
attend en plus son éditeur, environ 1,7 s.

## Variables d'environnement

Toutes dans `.env`, commentées dans `.env.example`.

| variable              | défaut                  | rôle                                              |
|-----------------------|-------------------------|---------------------------------------------------|
| `PUBLIC_URL`          | vide                    | adresse publique complète ; requise en production |
| `CARD_API_URL`        | le service public       | cible des renvois de `fuseki/links.rq`            |
| `THESAURUS_PORT`      | 8002                    | port hôte de Skosmos, en boucle locale            |
| `FUSEKI_JAVA_OPTIONS` | `-Xmx512m`              | mémoire de Fuseki                                 |
| `CARD_REF`            | `main`                  | révision de card servie (branche, tag ou commit)  |
