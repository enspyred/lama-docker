# FROM mysql:5.6
FROM mysql:8.0.23

# Some apps we might want in this container
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        curl \
        vim

# Custom Prefs
RUN echo "\
[client]\n\
default-character-set=utf8mb4\n\
\n\
[mysql]\n\
default-character-set=utf8mb4\n\
\n\
[mysqld]\n\
character_set_server=utf8mb4\n\
collation_server=utf8mb4_unicode_ci\n\
max_allowed_packet=10G\n\
" > /etc/my.cnf