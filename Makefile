# Interface de déploiement. Usage : make <cible>
# Prérequis : docker + docker compose, curl, fichier .env (cf. .env.example).

.PHONY: help env refs up apache update logs status down
.ONESHELL:

help:            ## liste des cibles
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | \
	  awk -F':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

env:             ## crée .env depuis l'exemple (à éditer ensuite)
	@test -f .env || (cp .env.example .env \
	  && echo ".env créé, éditer PUBLIC_URL en production, puis: make up")

# Même règle que card-api (son Makefile dit pourquoi) : `main` est une
# cible MOUVANTE, on la résout donc en commit ici. Le commit choisit le
# card.ttl téléchargé, et Skosmos le publie comme fichier du vocabulaire.
# Une image sert donc un état de card désigné, et `make update` en change.
refs:
	@set -e
	resoudre() {
	  depot=$$1; ref=$$2
	  case "$$ref" in
	    *[!0-9a-f]* | "" ) ;;
	    ????????????????????????????????????????) echo "$$ref"; return ;;
	  esac
	  sha=$$(git ls-remote "https://github.com/lou-heraut/$$depot" "$$ref" \
	         | grep -E "refs/(heads|tags)/$$ref(\^\{\})?$$" | tail -1 | cut -f1)
	  test -n "$$sha" || { echo "ref '$$ref' introuvable dans $$depot" >&2; exit 1; }
	  echo "$$sha"
	}
	CARD_REF=$${CARD_REF:-$$(sed -n 's/^CARD_REF=//p' .env 2>/dev/null || true)}
	CARD_REF=$${CARD_REF:-main}
	CARD_COMMIT=$$(resoudre card $$CARD_REF) || exit 1
	echo "card $$CARD_REF -> $$CARD_COMMIT"
	mkdir -p build
	curl -fsSL -o build/card.ttl.part \
	  "https://raw.githubusercontent.com/lou-heraut/card/$$CARD_COMMIT/docs/card.ttl"
	mv build/card.ttl.part build/card.ttl
	# L'espace d'adresses est celui que card.ttl déclare : il changera
	# quand card prendra ses adresses w3id, sans rien à modifier ici.
	URI_SPACE=$$(sed -n 's/^@prefix card: <\(.*\)> \.$$/\1/p' build/card.ttl)
	test -n "$$URI_SPACE" || { echo "préfixe card: absent de card.ttl" >&2; exit 1; }
	echo "adresses $$URI_SPACE"
	export CARD_COMMIT URI_SPACE
	docker compose up -d --build

up: env          ## construit et lance (première fois ou après modif locale)
	@$(MAKE) --no-print-directory refs

# Le thésaurus n'a pas (encore) son propre nom : il prend un chemin dans
# le site HTTPS de card-api, que PUBLIC_URL désigne. La cible écrit le
# bloc, pose le mot de passe s'il manque, et vérifie que le site l'inclut.
# Elle ne modifie pas le site d'un autre service : si la ligne d'inclusion
# manque, elle dit laquelle ajouter, et où, puis s'arrête.
apache:          ## le chemin dans le site de PUBLIC_URL, derrière un mot de passe (sudo)
	@set -e
	test -f .env || { echo "pas de .env : make env, puis éditer PUBLIC_URL"; exit 1; }
	URL=$$(sed -n 's/^PUBLIC_URL=//p' .env)
	case "$$URL" in
	  https://*/?*) ;;
	  *) echo "PUBLIC_URL doit être en https et finir par un chemin (https://nom/thesaurus/)"; exit 1 ;;
	esac
	HOTE=$$(echo "$$URL" | sed -E 's|^https://([^/]+)/.*|\1|')
	CHEMIN=$$(echo "$$URL" | sed -E 's|^https://[^/]+(/.*[^/])/*$$|\1|')
	PORT=$$(sed -n 's/^THESAURUS_PORT=//p' .env); PORT=$${PORT:-8002}
	sed -e "s|@PATH@|$$CHEMIN|g" -e "s|@PORT@|$$PORT|g" apache/location.conf \
	  | sudo tee /etc/apache2/card-thesaurus.conf >/dev/null
	echo "bloc écrit : /etc/apache2/card-thesaurus.conf ($$CHEMIN -> 127.0.0.1:$$PORT)"
	MDP=/etc/apache2/card-thesaurus.htpasswd
	if ! sudo test -s $$MDP; then
	  echo "Mot de passe d'accès, compte « card » (rien ne s'affiche pendant la frappe) :"
	  sudo htpasswd -c $$MDP card
	fi
	sudo a2enmod -q proxy proxy_http headers
	# sites-enabled ne tient que des liens : on nomme le vrai fichier, celui
	# de sites-available, pour que la ligne s'ajoute au bon endroit.
	SITE=$$(sudo grep -l -E "^\s*ServerName\s+$$HOTE\s*$$" /etc/apache2/sites-enabled/* 2>/dev/null \
	        | xargs -r sudo grep -l -E "<VirtualHost[^>]*:443" | xargs -r readlink -f || true)
	test -n "$$SITE" || { echo "aucun site HTTPS actif pour $$HOTE"; exit 1; }
	if ! sudo grep -q "card-thesaurus.conf" $$SITE; then
	  echo "Ajouter dans $$SITE, à l'intérieur de <VirtualHost *:443>, la ligne :"
	  echo "    IncludeOptional /etc/apache2/card-thesaurus.conf"
	  echo "puis relancer : make apache"
	  exit 1
	fi
	sudo apachectl configtest
	sudo systemctl reload apache2
	echo "thésaurus actif : $$URL (compte « card »)"

update:          ## met à jour le dépôt et card.ttl, puis redéploie
	git pull --ff-only
	@$(MAKE) --no-print-directory refs
	@$(MAKE) --no-print-directory status

logs:            ## suit les logs de Skosmos et de Fuseki
	docker compose logs -f

# La sonde passe par Skosmos, qui interroge Fuseki : elle répond donc pour
# les deux, avec le nombre de concepts servis.
status:          ## état des conteneurs + sonde (Skosmos, Fuseki, concepts)
	@docker compose ps
	@for i in 1 2 3 4 5 6 7 8 9 10; do \
	  docker compose exec -T skosmos \
	    curl -fsS http://localhost/rest/v1/card/vocabularyStatistics 2>/dev/null \
	    && echo && exit 0; \
	  sleep 1; \
	done; echo "thésaurus injoignable après 10 s"; exit 1

down:            ## arrête le service
	docker compose down
