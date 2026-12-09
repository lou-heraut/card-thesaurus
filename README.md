# card-thesaurus

Le thésaurus de [card](https://github.com/lou-heraut/card), servi par
[Skosmos](https://skosmos.org/) : une page par concept, la hiérarchie,
la recherche, les alignements vers les vocabulaires extérieurs
(Theia/OZCAR, conventions CF, unités QUDT, notations du SCHAPI), et les
renvois de chaque variable vers sa fiche dans
[card-api](https://github.com/lou-heraut/card-api), sur GitHub et dans
Software Heritage.

**En construction, et fermé par un mot de passe.** Le contenu est celui
de `docs/card.ttl` dans card, que ce dépôt ne modifie jamais : ses
adresses sont provisoires (`https://example.invalid/card/`) tant que card
n'a pas publié les siennes, et ses noms changent avec la nomenclature en
cours. Ce qui reste à faire : [ROADMAP.md](ROADMAP.md). Déploiement et
développement : [INSTALL.md](INSTALL.md).

## Comment les pièces s'emboîtent

```mermaid
flowchart LR
  CARD["card<br/>docs/card.ttl<br/><i>le vocabulaire</i>"] -->|make up| FUSEKI
  FUSEKI["Fuseki<br/><i>base RDF, lecture seule</i>"] --> SKOSMOS
  SKOSMOS["Skosmos<br/><i>pages, recherche</i>"] --> APACHE["Apache de la VM<br/><i>HTTPS, mot de passe</i>"]
  SKOSMOS -. renvois .-> API["card-api<br/>GitHub<br/>Software Heritage"]
  SKOSMOS -. alignements .-> EXT["Theia/OZCAR<br/>CF, QUDT"]
```

Le vocabulaire vient de card, à un commit résolu au déploiement, et
Skosmos publie le fichier exact qu'il sert. Fuseki ne reçoit rien
d'autre et n'accepte aucune écriture. Les libellés des vocabulaires
alignés sont lus chez leurs éditeurs au moment d'afficher une page.

Deux fichiers complètent `card.ttl` pour l'affichage, en attendant que
le générateur de card les produise lui-même :

- `fuseki/labels.ttl` nomme les propriétés que Skosmos tairait sans
  libellé (notation, unité, décomposition I-ADOPT)
- `fuseki/links.rq` rattache à chaque variable sa fiche dans card-api,
  son fichier YAML et son archive

## Licence

Code sous GPL-3 ([LICENSE](LICENSE)). Le vocabulaire servi est celui de
card, sous Licence Ouverte 2.0 (Etalab), que `card.ttl` déclare.
Skosmos est développé par la Bibliothèque nationale de Finlande (MIT),
Fuseki par la fondation Apache (Apache 2.0).
