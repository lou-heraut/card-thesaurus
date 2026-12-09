# Fuseki, la base RDF que Skosmos interroge. Elle sert card.ttl en
# lecture seule : les données entrent à la construction de l'image, et
# aucun point d'écriture n'est ouvert (pas d'option --update).

FROM eclipse-temurin:21-jre

# Version et empreinte fixées ensemble. Changer l'une sans l'autre fait
# échouer la construction, et c'est voulu. L'empreinte est le SHA-256 du
# fichier de Maven Central, relevé le 2026-12-09 après contrôle de son
# SHA-1 publié.
ARG JENA_VERSION=6.3.0
ARG JENA_SHA256=67f8b4f6ee0013ee46a8d8cc1a056513ecbb624aee545113f45538c7c1aacc96

WORKDIR /fuseki
# curl et sha256sum plutôt que `ADD --checksum` : ce dernier exige
# BuildKit, et la recette doit se construire avec le Docker de la VM,
# quel que soit son constructeur.
RUN curl -fsSL -o fuseki-server.jar \
      "https://repo1.maven.org/maven2/org/apache/jena/jena-fuseki-server/${JENA_VERSION}/jena-fuseki-server-${JENA_VERSION}.jar" \
 && echo "${JENA_SHA256}  fuseki-server.jar" | sha256sum -c -

RUN useradd --system --home-dir /fuseki fuseki

# build/card.ttl est téléchargé par `make up`, à la révision de card
# résolue en commit (Makefile, cible refs). Le jar de Fuseki contient les
# outils de TDB2 : un chargement, avec les libellés de labels.ttl, puis
# les renvois de links.rq.
COPY build/card.ttl fuseki/labels.ttl fuseki/links.rq ./
ARG CARD_API_URL
RUN test -n "$CARD_API_URL" \
 && sed -i "s|@CARD_API_URL@|${CARD_API_URL%/}|g" links.rq \
 && java -cp fuseki-server.jar tdb2.tdbloader --loc db card.ttl labels.ttl \
 && java -cp fuseki-server.jar tdb2.tdbupdate --loc db --update links.rq \
 && chown -R fuseki db

USER fuseki
EXPOSE 3030
# JAVA_OPTIONS vient de .env (FUSEKI_JAVA_OPTIONS, cf. compose.yaml).
# FusekiServerPlainCmd : le serveur sans son interface web, que personne
# ne consulte ici (Skosmos est l'interface), et qui voudrait écrire dans
# /fuseki. --ping ouvre /$/ping, pour une sonde.
CMD ["sh", "-c", "exec java $JAVA_OPTIONS -cp fuseki-server.jar org.apache.jena.fuseki.main.cmds.FusekiServerPlainCmd --ping --tdb2 --loc db /card"]
