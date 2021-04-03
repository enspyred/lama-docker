FROM php:7.3-fpm AS release
ENV PHP_VERSION 73

# Configure postfix installation
RUN echo "postfix postfix/mailname string \"''\"" | debconf-set-selections
RUN echo "postfix postfix/main_mailer_type string 'Internet Site'" | debconf-set-selections

# Update system and install useful stuff
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        apt-utils \
        curl \
        default-mysql-client \
        dialog \
        g++ \
        git \
        gnupg \
        inetutils-ping \
        inetutils-traceroute \
        joe \
        less \
        libevent-dev \
        libfreetype6-dev \
        libicu-dev \
        libjpeg62-turbo-dev \
        libmemcached-dev \
        libpng-dev \
        libssl-dev \
        libtidy-dev \
        libxml2-dev \
        libzip-dev \
        locate \
        logrotate \
        memcached \
        openssl \
        postfix \
        psmisc \
        screen \
        software-properties-common \
        ssh \
        strace \
        syslog-ng \
        sysstat \
        unzip \
        vim \
        zlib1g-dev

# Install Node stable (hence NPM) and Yarn
RUN curl -sL https://deb.nodesource.com/setup_10.x | bash - && \
    apt install -y nodejs && \
    npm install -g yarn

# Clear dpkg lists to save a lil' space
RUN rm -rf /var/lib/apt/lists/*

# Install PHP extensions
RUN docker-php-ext-install pdo pdo_mysql mysqli soap mbstring sockets zip pcntl opcache fileinfo && \
    docker-php-ext-install intl && docker-php-ext-configure intl && \
    docker-php-ext-install tidy && docker-php-ext-configure tidy

# PECLs
RUN pecl channel-update pecl.php.net && \
    pecl install redis && docker-php-ext-enable redis && \
    pecl install memcached && docker-php-ext-enable memcached && \
    pecl install mongodb && docker-php-ext-enable mongodb && \
    pecl install ev && docker-php-ext-enable ev

# XDebug is compiled, but not enabled or configured yet.
# It's only turned on if BUILD_TARGET is set to dev in Docker's .env file.
# Currently Xdebug 3.0 deprecates/changes props for debugging.
RUN pecl install xdebug

# ^^^ PLEASE PLACE ALL PACKAGE INSTALL/COMPILATION TASKS ABOVE THIS LINE ^^^

# Import values set in docker-compose, some of which are from .env
ARG DISPLAY_ENVIRONMENT
ARG SERVICE_USER_ID
ARG SERVICE_GROUP_ID

# Copy HJost SSH to www-data user folder
RUN pwd

# RUN mkdir -p /var/www/.ssh
# COPY .ssh/ /var/www/.ssh/

# Change www-data to run on correct UID/GID, so we don't get permission errors
RUN usermod -u ${SERVICE_USER_ID} www-data && \
    groupmod -g ${SERVICE_GROUP_ID} www-data && \
    mkdir -p /var/www/.ssh && \
    chown -R www-data:www-data /var/www

# Configuration: System
RUN sed -i -e "s/ -nobackup/-nobackup/g" /etc/joe/joerc

# Configuration: General
RUN mkdir -p /usr/local/etc/php/conf.d
COPY usr/local/etc/php/conf.d /usr/local/etc/php/conf.d

# Configuration: PHP-FPM
# RUN sed -i 's/9000/\/sock\/php${PHP_VERSION}-fpm\.sock/' /usr/local/etc/php-fpm.d/zz-docker.conf && \
#     echo 'listen.owner = www-data' >> /usr/local/etc/php-fpm.d/zz-docker.conf && \
#     echo 'listen.group = www-data' >> /usr/local/etc/php-fpm.d/zz-docker.conf && \
#     echo 'listen.mode = 0666' >> /usr/local/etc/php-fpm.d/zz-docker.conf

# Configuration: Time Zone
RUN printf '[PHP]\ndate.timezone = "America/Los_Angeles"\n' > /usr/local/etc/php/conf.d/tzone.ini

# Configuration: Sendmail (postfix)
RUN printf "[mail function]\nsendmail_path=\"/usr/sbin/sendmail -t\"" >> /usr/local/etc/php/conf.d/sendmail.ini

# Directory for error logs and syslogs
RUN mkdir -p /var/log/php-fpm/phpfpm${PHP_VERSION} && \
    chown www-data:www-data /var/log/php-fpm && \
    chown www-data:www-data /var/log/php-fpm/phpfpm${PHP_VERSION}

# Configure error_log
# TODO: this does not look right, given WF and NAV both use PHP73, and all others will in the future.
RUN echo "\
error_log = /logs/ltr-front-end/error.log\n\
display_errors = On\n\
display_startup_errors = On\n\
error_reporting = E_ALL\n\
html_errors = Off\n\
ignore_repeated_errors = Off\n\
ignore_repeated_source = Off\n\
log_errors_max_len = 0\n\
log_errors = On\n\
report_memleaks = On\n\
syslog.facility = LOG_USER\n\
syslog.ident = php\n\
" > /usr/local/etc/php/conf.d/error_log.ini

# Configure memory_limit /usr/local/etc/php/conf.d/memory_limit.ini
RUN echo "\
memory_limit = -1\n\
" > /usr/local/etc/php/conf.d/memory_limit.ini

# Configuration: Error Logging
RUN sed -i -e "s/;log_level = notice/log_level = error/g" /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -e "s/;syslog.facility/syslog.facility/g" /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -e "s/;syslog.ident/syslog.ident/g" /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -e "s/;catch_workers_output = yes/catch_workers_output = yes/g" /usr/local/etc/php-fpm.d/www.conf


# Syslog setup
COPY etc/syslog-ng /etc/syslog-ng
RUN sed -i -e "s/NN/${PHP_VERSION}/g" /etc/syslog-ng/syslog-ng.conf

# Local binaries
COPY usr/local/bin /usr/local/bin/

# Log filtering
RUN sed -i -e 's/#SYSLOGNG_OPTS/SYSLOGNG_OPTS/g' /etc/default/syslog-ng

# Extra startup tasks
RUN sed -i -e 's/set -e/set -e\n\/usr\/local\/bin\/docker-php-extras/g' /usr/local/bin/docker-php-entrypoint

# opcache
RUN echo "\
opcache.enable=1\n\
opcache.enable_cli=1\n\
opcache.huge_code_pages=1\n\
opcache.interned_strings_buffer=16\n\
opcache.memory_consumption=256\n\
opcache.revalidate_freq=10\n\
opcache.save_comments=1\n\
opcache.use_cwd=1\n\
opcache.validate_timestamps=1\n\
\n\
; Optimization Passes\n\
; See https://confluence.montrosetravel.com/display/MICRO/Understanding+PHP+Script+Execution\n\
; for explanation of bitfield values.\n\
; All on: 0xFFFFFFFF\n\
opcache.optimization_level=0xFFFFFFFF\n"\
>> /usr/local/etc/php/conf.d/docker-php-ext-opcache.ini

# php-fpm performance tuning, per https://jira.montrosetravel.com/browse/CFBE-342
# This is tuned for a t2.medium. It can be changed in the future.
RUN sed -i -E 's/^pm = .*$/pm = static/g' /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -E 's/^pm\.max_children.*$/pm.max_children = 100/g' /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -E 's/^pm.start_servers.*$/;pm.start_servers = 2/g' /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -E 's/^pm.min_spare_servers.*$/;pm.min_spare_servers = 1/g' /usr/local/etc/php-fpm.d/www.conf && \
    sed -i -E 's/^pm.max_spare_servers.*$/;pm.max_spare_servers = 3/g' /usr/local/etc/php-fpm.d/www.conf

# Updated Composer from 1.8.0 -> v1.10.1
# v1.10 does not work with some libraries
# v2 breaks CTM libraries with composer.json names that do not comply
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer --version=1.10.1

# dshell
COPY common/dshell /usr/local/bin
COPY common/profile /etc/dshell/profile
RUN ln -s /etc/dshell/profile /var/www/.profile && \
    echo "source /etc/dshell/profile" >> /root/.bashrc && \
    echo "${DISPLAY_ENVIRONMENT}" > /etc/dshell/display-environment && \
    echo "www-data" > /etc/dshell/default-user && \
    echo "/var/www/html" > /etc/dshell/default-user-start-dir && \
    echo alias php73='php' >> /root/.bashrc

# This is the target docker-compose will try to reach if .env specifies BUILD_TARGET=non-dev.
# This should be used in QA, UAT, and Production.
FROM release AS non-dev

# If you specify BUILD_TARGET=dev, docker-compose will run everything after this point.
# This causes xdebug to be available in dev, but not in other environments.
FROM release AS dev

RUN echo "********** Setting up dev environment **********"

# XDebug
ARG XDEBUG_IDE_KEY
ARG XDEBUG_CLIENT_HOST
ARG XDEBUG_LOG_LEVEL

RUN mkdir -p /tmp/profiling && \
    chown www-data:www-data /tmp/profiling

RUN docker-php-ext-enable xdebug && \
    printf "%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n" \
    "xdebug.trigger_value=montrose9662445" \
    "xdebug.output_dir=/tmp/profiling" \
    "xdebug.profiler_output_name=cachegrind.out" \
    "xdebug.start_with_request=yes" \
    "xdebug.mode=debug" \
    "xdebug.remote_handler=dbgp" \
    "xdebug.discover_client_host=0" \
    "xdebug.client_host=${XDEBUG_CLIENT_HOST}" \
    "xdebug.log=/var/log/xdebug/xdebug.log" \
    "xdebug.log_level=${XDEBUG_LOG_LEVEL}" \
    "xdebug.idekey=${XDEBUG_IDE_KEY}" \
    >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini

RUN printf "[PHP]\nmax_input_vars = 10000" >> /usr/local/etc/php/conf.d/max_input_vars.ini
