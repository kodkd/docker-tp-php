# syntax=docker/dockerfile:1
# Image officielle PHP avec Apache
FROM php:8.2-apache

# Version de l'image, fournie au build : --build-arg VERSION=1.1.0
ARG VERSION=1.0.0

# Métadonnées
LABEL org.opencontainers.image.title="tp-docker-php" \
      org.opencontainers.image.description="Application pédagogique PHP Apache" \
      org.opencontainers.image.version="${VERSION}"

# Version figée dans l'image (permet de vérifier l'image réellement exécutée)
ENV IMAGE_VERSION=${VERSION}

WORKDIR /var/www/html
COPY index.php info.php health.php ./
RUN chown -R www-data:www-data /var/www/html

EXPOSE 80

# Vérification périodique du service
HEALTHCHECK --interval=20s --timeout=3s --start-period=10s --retries=3 \
  CMD curl -fsS http://localhost/health.php || exit 1
