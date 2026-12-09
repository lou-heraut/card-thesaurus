# Skosmos, l'image officielle de la Bibliothèque nationale de Finlande,
# avec notre configuration. Changer de version : SKOSMOS_VERSION, après
# avoir lu les notes de version (https://github.com/NatLibFi/Skosmos/releases).
ARG SKOSMOS_VERSION=v3.6
FROM quay.io/natlibfi/skosmos:${SKOSMOS_VERSION}

COPY skosmos/config.ttl /tmp/config.ttl.in

# URI_SPACE et CARD_COMMIT viennent de `make up` (cible refs), PUBLIC_URL
# de .env. La barre finale de PUBLIC_URL est imposée : Skosmos la veut.
ARG PUBLIC_URL=
ARG URI_SPACE
ARG CARD_COMMIT
RUN test -n "$URI_SPACE" -a -n "$CARD_COMMIT" \
 && if [ -n "$PUBLIC_URL" ]; then \
        sed "s|@PUBLIC_URL@|${PUBLIC_URL%/}/|" /tmp/config.ttl.in; \
    else \
        sed '/@PUBLIC_URL@/d' /tmp/config.ttl.in; \
    fi \
    | sed -e "s|@URI_SPACE@|${URI_SPACE}|g" -e "s|@CARD_COMMIT@|${CARD_COMMIT}|g" \
    > /var/www/html/config.ttl
