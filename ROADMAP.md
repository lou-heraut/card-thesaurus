> **Statut : ce qui reste à faire, et seulement cela,** pour servir le
> thésaurus. Le vocabulaire lui-même a sa feuille de route dans card. Ce
> qui est fait en sort et devient une entrée de `CHANGELOG.md`.

# Feuille de route de card-thesaurus (mise à jour 2026-12-09)

## Pour la présentation du 2026-12-10

- Relire `fuseki/labels.ttl` : neuf libellés français et anglais, qui
  s'affichent sur chaque page de variable (Lou).
- Créer le dépôt `lou-heraut/card-thesaurus` sur GitHub et y pousser ce
  dépôt. La VM clone en HTTPS, comme pour card-api.
- Déployer sur la VM (`INSTALL.md`), dont la ligne d'inclusion dans le
  site HTTPS de card-api (Lou, dans son terminal).

## Rendre à card ce qui lui revient

À écrire dans `../card/dev/messages/` quand le chantier de nomenclature
n'y travaille plus.

- Les deux compléments de ce dépôt sont des manques de
  `scripts/generate_skos.py` : déclarer avec un libellé les propriétés
  que `card.ttl` emploie (`fuseki/labels.ttl`), et rattacher à la
  variable sa fiche dans card-api, son YAML et son archive
  (`fuseki/links.rq`). Une fois faits dans card, ils disparaissent d'ici.
- Les liens I-ADOPT vers Theia s'affichent en adresses brutes, faute de
  libellé : c'est le lot 1 du plan autoportant de card
  (`../card/dev/plans/2026-08-14_self-sufficiency.md`).
- Les documents de card qui écartent un serveur ou attendent Theia pour
  l'hébergement (`dev/decisions.md`, "Le thésaurus est hébergé ici").

Et dans `../card-api/dev/messages/` : son site HTTPS inclut désormais le
bloc du thésaurus, ce que sa documentation doit savoir.

## Un nom à lui

Un sous-domaine, demandé au gestionnaire du DNS. `make apache` écrirait
alors son propre site, comme celui de card-api, et la ligne d'inclusion
quitterait le site de card-api. Rien ne casse : l'identité des concepts
ne dépend pas de l'hébergement.

## Ouvrir au public

Quand card aura publié ses adresses w3id. Retirer le mot de passe,
décider pour les robots (bdoh-legacy a choisi Anubis, qui écarte les
robots d'IA), et décider où w3id envoie un navigateur, question ouverte
dans `../card/dev/plans/2026-12-06_stable-identifiers.md`.

## Ensuite

- Un contrôle à chaque envoi sur GitHub : construire les deux images et
  interroger Skosmos, comme `make status`.
- Le suivi commun aux services de la VM, noté dans la feuille de route
  de card-api.
- `CITATION.cff`, `codemeta.json` et l'archivage Software Heritage à la
  première version, comme les autres dépôts.
