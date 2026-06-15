FROM php:8.2-fpm-alpine

# 1. Install paket sistem: Nginx, extension PHP untuk MySQL, dan tools pendukung
RUN apk update && apk add --no-cache \
    nginx \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    zip \
    unzip \
    git \
    curl \
    bash \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo_mysql gd

# 2. SALIN FILE NGINX.CONF LU TADI KE DALAM DIREKTORI DEFAULT NGINX CONTAINER
COPY ./nginx.conf /etc/nginx/http.d/default.conf

# 3. Salin source code aplikasi Laravel parkir lu
COPY ./website-app/parkir /var/www/html

WORKDIR /var/www/html

# 4. Install Composer, jalankan install, dan berikan hak akses permission folder
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
    && composer install --no-dev --optimize-autoloader --no-interaction \
    && mkdir -p storage bootstrap/cache \
    && chown -R www-data:www-data storage bootstrap/cache /var/lib/nginx /var/log/nginx

EXPOSE 80

# 5. JALANKAN PHP-FPM (Background) DAN NGINX (Foreground) SEKALIGUS
CMD ["sh", "-c", "php-fpm -D && nginx -g 'daemon off;'"]
