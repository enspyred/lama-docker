FROM redis:5.0.3

# Update system and install usefull stuff
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        apt-utils \
        dialog \
        inetutils-ping \
        inetutils-traceroute \
        joe \
        less \
        locate \
        psmisc \
        screen \
        strace \
        sysstat \
        vim \
    && rm -rf /var/lib/apt/lists/*

# Add startup script
ADD etc /etc
RUN sed -i '2 a \\n#Run local startup script' /usr/local/bin/docker-entrypoint.sh && \
    sed -i '3 a /etc/rc.local' /usr/local/bin/docker-entrypoint.sh
