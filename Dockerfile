FROM weda90/php-fpm:base

ARG PHP_VERSION
ENV PHP_VERSION=${PHP_VERSION}
ENV DEBIAN_FRONTEND=noninteractive

# PHP 7/8 via Sury
RUN if [ "$(echo "$PHP_VERSION" | cut -d. -f1)" = "7" ] || [ "$(echo "$PHP_VERSION" | cut -d. -f1)" = "8" ]; then \
      echo "Installing PHP $PHP_VERSION from Sury repo"; \
      apt-get update && apt-get install -y \
        lsb-release ca-certificates apt-transport-https wget gnupg && \
      wget -qO- https://packages.sury.org/php/apt.gpg | gpg --dearmor > /usr/share/keyrings/sury-php.gpg && \
      echo "deb [signed-by=/usr/share/keyrings/sury-php.gpg] https://packages.sury.org/php/ $(lsb_release -sc) main" \
        > /etc/apt/sources.list.d/sury-php.list && \
      apt-get update && \
      apt-get install -y \
        php${PHP_VERSION}-fpm \
        php${PHP_VERSION}-cli \
        php${PHP_VERSION}-mysql \
        php${PHP_VERSION}-xml \
        php${PHP_VERSION}-mbstring \
        php${PHP_VERSION}-curl \
        php${PHP_VERSION}-zip \
        php${PHP_VERSION}-gd \
        php${PHP_VERSION}-intl && \
      rm -rf /var/lib/apt/lists/*; \
    fi

# PHP 5.3 from source
RUN if [ "$PHP_VERSION" = "5.3" ]; then \
      echo "Building PHP 5.3 from source"; \
      apt-get update && apt-get install -y \
        build-essential libxml2-dev libssl-dev libcurl4-openssl-dev \
        libjpeg-dev libpng-dev libmcrypt-dev wget libxslt-dev libreadline-dev libicu-dev && \
      wget https://museum.php.net/php5/php-5.3.29.tar.gz && \
      tar -xzf php-5.3.29.tar.gz && cd php-5.3.29 && \
      ./configure --enable-fpm --with-mysqli --with-zlib --with-curl --with-openssl \
                --with-gd --enable-mbstring && \
      make -j"$(nproc)" && make install && make clean && cd .. && \
      rm -rf /var/lib/apt/lists/* php-5.3.29 php-5.3.29.tar.gz; \
    fi

EXPOSE 9000
CMD ["/usr/local/bin/php-fpm", "-F"]