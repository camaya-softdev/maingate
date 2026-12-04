FROM php:7.4-fpm-alpine

ARG UID=1000
ARG GID=1000

ENV UID=${UID} \
    GID=${GID}

WORKDIR /var/www/html

RUN apk add --no-cache \
        libpng \
        libjpeg-turbo \
        freetype \
        libzip \
        zip \
    && apk add --no-cache --virtual .build-deps \
        $PHPIZE_DEPS \
        libpng-dev \
        libjpeg-turbo-dev \
        freetype-dev \
        libzip-dev \
    && docker-php-ext-configure gd \
        --with-freetype \
        --with-jpeg \
    && docker-php-ext-install -j"$(nproc)" \
        gd \
        zip \
        pdo \
        pdo_mysql \
    && apk del .build-deps \
    && rm -rf /tmp/* /var/cache/apk/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY . .

RUN chmod +x /var/www/html/entrypoint.sh \
    && mkdir -p \
        /var/www/html/storage \
        /var/www/html/bootstrap/cache \
    && chown -R www-data:www-data \
        /var/www/html/storage \
        /var/www/html/bootstrap/cache \
    && chmod -R 775 \
        /var/www/html/storage \
        /var/www/html/bootstrap/cache

EXPOSE 9000 6001

ENTRYPOINT ["sh", "/var/www/html/entrypoint.sh"]

CMD ["php-fpm"]
