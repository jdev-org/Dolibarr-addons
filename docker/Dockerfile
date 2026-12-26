FROM composer:2 AS woo
WORKDIR /module
COPY .cache/woosync.tar.gz /tmp/woo.tar.gz
RUN tar xzf /tmp/woo.tar.gz --strip-components=1 && \
    composer install --no-dev --no-interaction --no-scripts --no-plugins --prefer-dist

FROM php:8.3-apache-bookworm
RUN apt-get update && apt-get install -y --no-install-recommends \
    libfreetype6-dev libjpeg62-turbo-dev libpng-dev libzip-dev libicu-dev msmtp \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j3 mysqli gd zip intl \
    && rm -rf /var/lib/apt/lists/*
ARG VERSION
COPY .cache/ddv-core-${VERSION}.tar.gz /tmp/core.tar.gz
RUN tar xzf /tmp/core.tar.gz -C /var/www/html --strip-components=2 dolibarr-${VERSION}/htdocs \
    && rm /tmp/core.tar.gz && mkdir /var/www/documents \
    && printf 'account default\nhost mail\nport 1025\nfrom dev@example.test\n' > /etc/msmtprc \
    && printf 'memory_limit=256M\ndate.timezone=Europe/Paris\nsendmail_path=/usr/bin/msmtp -t\n' > /usr/local/etc/php/conf.d/local.ini
COPY --from=woo /module /var/www/html/custom/ecommerceng
COPY docker/conf.php /var/www/html/conf/conf.php
COPY docker/start.sh /usr/local/bin/start-local
CMD ["sh", "/usr/local/bin/start-local"]
