FROM php:8.6-apache AS base

RUN apt-get update && \
    apt-get install -y --no-install-recommends unzip wget curl ca-certificates gettext \
        libcurl4-openssl-dev libzip-dev libfreetype6-dev libjpeg62-turbo-dev \
        libpng-dev libwebp-dev libxpm-dev && \
    docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp --with-xpm && \
    docker-php-ext-install -j$(nproc) mysqli pdo pdo_mysql gd curl zip && \
    docker-php-ext-enable mysqli pdo_mysql gd curl zip && \
    a2enmod rewrite

RUN bash -c "wget -O- https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer"

FROM base AS development

RUN apt-get install -y --no-install-recommends bash gpg git
WORKDIR /workspace

FROM base AS production
ARG OSCLASS_VERSION=latest

RUN apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* /var/cache/apt/*

RUN cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini

WORKDIR /var/www/html
COPY --chown=www-data:www-data .docker/setup_osclass.sh .docker/setup_osclass.sh
RUN .docker/setup_osclass.sh ${OSCLASS_VERSION} --rm

COPY --chmod=755 .docker/entrypoint.sh .docker/entrypoint.sh
COPY --chown=www-data:www-data .docker/config.php .docker/config.php
COPY --chown=www-data:www-data .htaccess .htaccess
COPY --chown=www-data:www-data plugins oc-content/plugins
COPY --chown=www-data:www-data theme/patch oc-content/themes/sigma
RUN cd /var/www/html/oc-content/plugins/oidc && \
    composer install --no-interaction --prefer-dist && \
    cd /var/www/html/oc-content/themes/sigma && \
    bash ./apply_patch.sh --source . --target .

COPY .docker/security.ini /usr/local/etc/php/conf.d/security.ini

RUN find /var/www/html -type f -exec chmod 644 {} \; && \
    find /var/www/html -type d -exec chmod 555 {} \; && \
    chmod 700 /var/www/html/.docker/entrypoint.sh && \
    chmod 755 /var/www/html && \
    touch /var/www/html/config.php && \
    chmod 640 /var/www/html/config.php && \
    chown -R www-data:www-data /var/www/html/oc-content && \
    find /var/www/html/oc-content -type d -exec chmod 755 {} \; && \
    find /var/www/html/oc-content -type f -exec chmod 644 {} \;

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost/index.php || exit 1

EXPOSE 80

USER www-data

ENTRYPOINT ["/var/www/html/.docker/entrypoint.sh"]
CMD ["apache2-foreground"]
