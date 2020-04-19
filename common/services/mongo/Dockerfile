FROM mongo:4.2
USER root

# Install packages
RUN apt-get update
RUN apt-get install -y apt-utils dialog
RUN apt-get install -y \
    inetutils-ping \
    inetutils-traceroute \
    vim \
    joe \
    locate \
    sysstat \
    psmisc \
    less \
    strace

# Set up Joe
RUN sed -i -e "s/ -nobackup/-nobackup/g" /etc/joe/joerc

# Comment this if you need root
#USER mongodb
