# Image Gophish construite à partir d'une release officielle épinglée.
# On évite les images tierces : on télécharge le binaire publié par le projet,
# on peut vérifier son empreinte, puis on génère la config au démarrage.
FROM debian:12-slim

ARG GOPHISH_VERSION=0.12.1
# Empreinte SHA-256 de l'archive linux-64bit (voir docs/01-deploiement.md pour la vérifier).
# Laissée vide par défaut : renseigne-la pour une build verrouillée, sinon la vérification est ignorée.
ARG GOPHISH_SHA256=""

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates unzip curl gettext-base \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/gophish

RUN set -eux; \
    url="https://github.com/gophish/gophish/releases/download/v${GOPHISH_VERSION}/gophish-v${GOPHISH_VERSION}-linux-64bit.zip"; \
    curl -fsSL -o /tmp/gophish.zip "$url"; \
    if [ -n "$GOPHISH_SHA256" ]; then echo "${GOPHISH_SHA256}  /tmp/gophish.zip" | sha256sum -c -; fi; \
    unzip -q /tmp/gophish.zip -d /opt/gophish; \
    rm /tmp/gophish.zip; \
    chmod +x /opt/gophish/gophish; \
    mkdir -p /data

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 3333 8080
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
