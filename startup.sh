#!/bin/sh
/opt/apache_custom/bin/apachectl -k start
php-fpm

tail -f /dev/null