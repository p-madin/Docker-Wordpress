FROM ubuntu:latest

RUN apt-get update && apt-get install -y \
    build-essential \
    pkg-config \
    wget tar \
    vim less

RUN apt install libxml2-dev -y
RUN apt install libsqlite3-dev -y
RUN apt install libssl-dev -y
RUN apt install libcurl4-openssl-dev -y
RUN apt install libonig-dev -y
RUN apt install libreadline-dev -y
RUN apt install zlib1g-dev -y
RUN apt install libpcre3-dev -y
RUN apt install libzip-dev -y
RUN apt install libpng-dev -y
RUN apt install libwebp-dev -y
RUN apt install libfreetype6-dev -y

#apache
RUN apt install libapr1-dev -y
RUN apt install libaprutil1-dev -y

RUN mkdir -p /usr/src/apache && \
    wget -O apache.tar.gz https://dlcdn.apache.org/httpd/httpd-2.4.66.tar.gz && \
    tar -xf apache.tar.gz -C /usr/src/apache --strip-components=1 && \
    rm apache.tar.gz && \
    cd /usr/src/apache && \
    ./configure --prefix=/opt/apache_custom --enable-ssl --enable-rewrite --with-apxs2 && \
    make -j$(nproc) && \
    make install

RUN mkdir -p /usr/src/php && \
    wget -O php.tar.gz https://www.php.net/distributions/php-8.4.13.tar.gz && \
    tar -xf php.tar.gz -C /usr/src/php --strip-components=1 && \
    rm php.tar.gz && \
    cd /usr/src/php && \
    ./configure \
        --prefix=/usr/local \
        --with-config-file-path=/usr/local/etc/php \
        --with-config-file-scan-dir=/usr/local/etc/php/conf.d \
        --enable-fpm \
        --with-fpm-user=www-data \
        --with-fpm-group=www-data \
        --enable-mbstring \
        --enable-mysqlnd \
        --with-mysqli \
        --with-pdo-mysql=mysqlnd \
        --with-openssl \
        --with-curl \
        --with-zip \
        --enable-gd \
        --with-webp \
        --with-freetype \
        --enable-exif \
        --enable-bcmath \
        --enable-intl \
        --with-readline && \
    make -j$(nproc) && \
    make install

WORKDIR /opt/apache_custom/htdocs

RUN wget https://wordpress.org/latest.tar.gz

RUN tar zxf latest.tar.gz
RUN cp -r ./wordpress/* ./
RUN rm -R ./wordpress/

COPY ./conf/php-fpm.conf /usr/local/etc/php-fpm.conf
COPY ./conf/www.conf /usr/local/etc/php-fpm.d/www.conf
COPY ./conf/php.ini /usr/local/etc/php/php.ini
COPY ./conf/httpd.ext.conf /opt/apache_custom/conf/
COPY ./conf/wp-config.php /opt/apache_custom/htdocs/
COPY ./conf/.htaccess /opt/apache_custom/htdocs/


RUN echo "Include ./conf/httpd.ext.conf" >> /opt/apache_custom/conf/httpd.conf

EXPOSE 80

RUN chown -R daemon:daemon /opt/apache_custom/htdocs
COPY ./startup.sh /usr/local/startup.sh
RUN chmod +x /usr/local/startup.sh
WORKDIR /usr/local/
CMD ["/usr/local/startup.sh"]
#CMD ["tail", "-f", "/dev/null"]