# CLAUDE.md (card-thesaurus)

Le thésaurus de [card](../card/) servi par Skosmos et Fuseki, déployé
sur la même VM que [card-api](../card-api/) et selon les mêmes
pratiques : Makefile comme interface, `.env` depuis `.env.example`,
services en boucle locale derrière l'Apache de la VM, révision de card
résolue en commit à la construction.

## Où lire quoi

- `README.md` : ce que c'est, comment les pièces s'emboîtent.
- `INSTALL.md` : développement, déploiement, mesures, variables.
- `ROADMAP.md` : ce qui reste à faire. `CHANGELOG.md` : ce qui est fait.
- `dev/decisions.md` : les choix et leur raison.
- Principes documentaires communs à l'écosystème :
  `../card/dev/decisions.md`.

## Ce qu'il ne faut pas casser

- **Le vocabulaire appartient à card.** Ne jamais corriger ici ce qui se
  corrige dans `docs/card.ttl` ou dans son générateur. Les deux
  compléments (`fuseki/labels.ttl`, `fuseki/links.rq`) sont provisoires
  et repartent dans card (`ROADMAP.md`).
- **Fuseki ne publie aucun port** et n'accepte aucune écriture (pas
  d'`--update`). Skosmos n'écoute que sur `127.0.0.1`. Un port publié
  sans adresse passe par-dessus Apache, son mot de passe, et le pare-feu.
- **Version et empreinte de Fuseki changent ensemble**
  (`fuseki/Dockerfile`). La version de Skosmos se change après lecture
  de ses notes de version : les noms d'options de `config.ttl` bougent
  entre versions majeures.
- **Rien qui nomme la VM** : le domaine et le chemin vivent dans `.env`.
- **`make apache` ne modifie pas le site de card-api.** Elle dit la ligne
  à ajouter et s'arrête.
- **Vérifier après toute modification** : `make up` puis `make status`.
  Un changement de `apache/location.conf` se réessaie derrière un Apache
  local qui reproduit le site de card-api, comme le 2026-12-09
  (`INSTALL.md`) : le mot de passe, le chemin sans barre finale, et le
  reste du site qui doit rester à l'API.

État : livré dans `CHANGELOG.md`, ouvert dans `ROADMAP.md`, rien ici.

> ## À NE JAMAIS FAIRE
>
> - **`note.txt` (et tout fichier de notes de l'utilisateur) : NE PAS
>   L'OUVRIR.** Ni Read, ni `cat`, ni `grep`, ni au détour d'un `git add`.
> - **Pas de `git add -A` ni de `git add .`** : stager nommément les
>   fichiers que l'on a soi-même modifiés.
> - **Ne jamais signaler un fichier non suivi.** Il est à l'utilisateur.
>   Le répertoire `bac/` est ignoré par git, pour ce qu'il veut écarter.
> - **Jamais de fenêtre de choix à cocher.** Une décision s'expose en
>   prose, avec une recommandation.
> - **Pas de tiret quadratin** (—) dans la prose.
