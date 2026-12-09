# Décisions

Les repères de ce dépôt, avec leur date et leur raison. Un repère se
suit tant que sa raison tient ; quand elle ne tient plus, on le change ou
on le retire, en le disant.

## Le thésaurus est hébergé ici, pas chez Theia (2026-12-09)

Décidé par Lou le 2026-12-09, pour montrer le thésaurus et ses liens à la
présentation du 2026-12-10 sans attendre personne. Jusque-là, card
préférait un dépôt dans le Skosmos de Theia/OZCAR, puis EarthPortal, et
ne déployait aucun serveur (`../card/dev/plans/2026-08-11_site-skos.md`).
Ce qui reste : l'alignement vers Theia, à affiner dans card. Les
documents de card qui disent le contraire sont à reprendre depuis card
(`ROADMAP.md`).

## Docker en production, comme card-api (2026-12-09)

bdoh-legacy tourne en production sur les paquets de sa distribution.
Ici ce n'est pas possible : ni Skosmos ni Fuseki ne sont des paquets
d'Ubuntu 24.04, seule la bibliothèque Jena l'est (`apt-cache`, mesuré le
2026-12-09). L'image de Skosmos est celle de ses auteurs
(`quay.io/natlibfi/skosmos`), Fuseki est le jar publié par Apache, à
version et empreinte fixées.

Note du 2026-12-09 : la tentative d'août 2026, dans card, avait été
abandonnée faute d'image officielle. Elle existe depuis Skosmos 3.0
(décembre 2025), et une copie de la 3.0 était déjà sur le poste de Lou.

## Les données entrent à la construction, et Fuseki est en lecture seule (2026-12-09)

Une image sert un état de card désigné par son commit, que Skosmos
publie comme fichier du vocabulaire. Aucun point d'écriture n'existe,
donc aucun à protéger. Mettre à jour, c'est reconstruire
(`make update`), en quelques secondes pour ce volume.

Fuseki démarre sans son interface web (`FusekiServerPlainCmd`), que
personne ne consulte ici et qui voudrait écrire dans son dossier. Pas
d'index plein texte non plus : Skosmos cherche par filtres SPARQL
(dialecte `Generic`), ce qui répond en une centaine de millisecondes sur
quelques centaines de concepts (`INSTALL.md`, "Ce que ça coûte").

## Un chemin dans le site de card-api, en attendant un nom (2026-12-09)

Le thésaurus n'a pas de nom de domaine à lui. Son identité sera celle
que card publiera sous w3id, quel que soit l'hébergement
(`../card/dev/decisions.md`, "Le thésaurus a ses propres adresses").
D'ici là, un chemin sous le nom de card-api évite une demande de DNS,
avec le HTTPS déjà en place.

Le prix est une ligne ajoutée à la main dans le site HTTPS de card-api.
`make apache` ne la pose pas elle-même : une cible d'un dépôt ne modifie
pas la configuration d'un autre. Le chemin passe avant le
`ProxyPass /` de card-api parce qu'un `ProxyPass` écrit dans un
`<Location>` est examiné avant ceux du site (documentation de
mod_proxy), essayé le 2026-12-09 sur un Apache local (`INSTALL.md`).

## Les notations s'affichent en propriété (2026-12-09)

Une variable porte plusieurs `skos:notation` (celle de card, celles du
SCHAPI), et Skosmos n'en met qu'une devant le libellé, la première
venue (`Concept::getNotation`). VCN10 s'affichait `Qm10J-N`. On les
montre donc toutes, en propriété (`showNotation false`,
`showNotationAsProperty true`), ce qui demande un libellé pour
`skos:notation` (`fuseki/labels.ttl`).

## Les libellés des vocabulaires alignés sont lus chez eux (2026-12-09)

`loadExternalResources` est actif : Skosmos va chercher chez Theia/OZCAR
ou au NERC le libellé d'un concept aligné, au moment d'afficher la page.
Mesuré le 2026-12-09 : environ 1,7 s pour une page alignée, au lieu de
0,1 s. Le gain est de lire "1 day mean river discharge" au lieu d'une
adresse. Si un éditeur devient lent, l'éteindre dans
`skosmos/config.ttl`.
