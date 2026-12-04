ARG PHP_VERSION=8.5
ARG NODE_VERSION=24
ARG COMPOSER_VERSION=2

FROM composer:${COMPOSER_VERSION} AS composer

# Node is pulled from a trixie variant to match the base image's Debian release, so the copied
# binary finds the glibc it was built against. The tag floats within the major: frontend builds
# and release tooling only ever constrain the major via the projects' package.json "engines".
FROM node:${NODE_VERSION}-trixie-slim AS node

FROM php:${PHP_VERSION} AS slim
LABEL authors="move elevator GmbH"
COPY --from=composer /usr/bin/composer /usr/local/bin/composer

RUN apt-get update -y \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends \
    git \
    libavif-dev \
    libfreetype6-dev \
    libicu-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libsodium-dev \
    libwebp-dev \
    openssh-client \
    rsync \
    sshpass \
    unzip \
    wget \
    zip \
    && docker-php-ext-configure gd --with-avif --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-configure intl \
    && docker-php-ext-install gd intl sodium \
    && apt-get -y purge \
    libavif-dev \
    libfreetype6-dev \
    libicu-dev \
    libjpeg62-turbo-dev \
    libpng-dev \
    libsodium-dev \
    libwebp-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /usr/src/*

# Legacy db-sync-tool/file-sync-tool, superseded by konradmichalik/php-sync-tool
FROM slim AS full
RUN apt-get update -y \
    && apt-get install -y --no-install-recommends python3-pip \
    && pip3 install --break-system-packages --no-cache-dir \
    db-sync-tool-kmi \
    file-sync-tool-kmi \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

FROM slim AS slim-node
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

FROM full AS full-node
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
