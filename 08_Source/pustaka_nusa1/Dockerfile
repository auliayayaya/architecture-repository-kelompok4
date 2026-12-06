
FROM php:8.3-apache

# Ekstensi PHP yang dibutuhkan Laravel + MySQL
RUN apt-get update && apt-get install -y git unzip libzip-dev libonig-dev \
    && docker-php-ext-install pdo_mysql mbstring zip \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Menggunakan konfigurasi PHP untuk lingkungan produksi
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

# Konfigurasi keamanan Apache
RUN printf 'ServerTokens Prod\nServerSignature Off\n' \
    > /etc/apache2/conf-available/security-hardening.conf \
    && a2enconf security-hardening

# Apache membaca folder public/
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY . .

RUN composer install --no-dev --optimize-autoloader --no-interaction \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 80

# Membuat symbolic link storage sebelum Apache dijalankan
CMD ["sh", "-c", "php artisan storage:link || true; apache2-foreground"]
