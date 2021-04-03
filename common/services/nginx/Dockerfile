FROM nginx:1.18.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        vim \
        joe \
        inetutils-ping \
        inetutils-traceroute \
        curl \
    && rm -rf /var/lib/apt/lists/*

ADD ./nginx.conf /etc/nginx