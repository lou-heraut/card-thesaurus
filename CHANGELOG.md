# Journal des modifications

Évolutions notables de `card-thesaurus`, qui sert le thésaurus de card
par Skosmos. Format inspiré de [Keep a
Changelog](https://keepachangelog.com/fr/1.1.0/).

**Numérotation.** Comme card-api, le service suit `main` de card, et ce
qui désigne un état est le commit de card servi, que Skosmos publie
comme fichier du vocabulaire. Pas encore de numéro : le premier viendra
avec l'ouverture au public (`ROADMAP.md`).

## Non publié

- Le dépôt, public sur GitHub (`lou-heraut/card-thesaurus`), cloné en
  HTTPS par la VM comme card-api.
- Le thésaurus de card servi par Skosmos 3.6 et Fuseki 6.3, construit
  depuis le `docs/card.ttl` d'un commit de card résolu au déploiement.
  Fuseki en lecture seule et sans port publié, Skosmos en boucle locale,
  derrière un chemin de l'Apache de la VM fermé par un mot de passe
  (`INSTALL.md`). Les choix et leur raison : `dev/decisions.md`.
- Deux compléments provisoires pour l'affichage, en attendant le
  générateur de card : les libellés des propriétés employées
  (`fuseki/labels.ttl`), et les renvois de chaque variable vers sa fiche
  dans card-api, son YAML et son archive (`fuseki/links.rq`).
- Essayé le 2026-12-09 en local, derrière un Apache qui reproduit le site
  de card-api : 573 concepts et 68 tableaux servis, mot de passe demandé,
  en-tête `noindex`, ressources et API REST de Skosmos servies sous le
  chemin, reste du site intact. Les deux recettes se construisent aussi
  sans BuildKit, pour ne pas dépendre de la version de Docker de la VM.
