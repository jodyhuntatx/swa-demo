# check=skip=SecretsUsedInArgOrEnv
###########################################
# Official Image Ubuntu with OpenSSH server
# Allow SSH connection to the container
# Installed: openssh-server, mc, htop, zip,
# tar, iotop, ncdu, nano, vim, bash, sudo
# for net: ping, traceroute, telnet, host,
# nslookup, iperf, nmap
# From: https://github.com/devdotnetorg/docker-openssh-server
###########################################

ARG IMAGE_VERSION="ubuntu:24.04"
ARG USER_NAME="demo"
ARG USER_PASSWORD="demo"
# NOTE: SSH_PUB_KEYFILE should be relative path to Dockerfile
ARG SSH_PUB_KEYFILE="id_rsa.pub"

FROM $IMAGE_VERSION

# Build arguments can override defaults above
ARG IMAGE_VERSION
ARG USER_NAME
ARG USER_PASSWORD
ARG SSH_PUB_KEYFILE

# Label docker image
LABEL maintainer="DevDotNet.Org <anton@devdotnet.org>"
LABEL build_version="Image version:- ${IMAGE_VERSION}"

# Base
# Set the locale

ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US.UTF-8

# Install
RUN apt-get update && apt-get -y upgrade \
	&& apt-get install -y openssh-server \
# Utils
	&& apt-get install -y mc htop iotop ncdu tar zip nano vim bash sudo sed \
# Net utils
	&& apt-get install -y iputils-ping traceroute telnet dnsutils iperf nmap \
# Deleting keys
	&& rm -rf /etc/ssh/ssh_host_dsa* /etc/ssh/ssh_host_ecdsa* /etc/ssh/ssh_host_ed25519* /etc/ssh/ssh_host_rsa* \
# Config SSH
	&& sed -ri "s|^#PermitRootLogin|PermitRootLogin|" /etc/ssh/sshd_config \
	&& sed -i "s|PermitRootLogin without-password|PermitRootLogin yes|" /etc/ssh/sshd_config \
	&& sed -i "s|PermitRootLogin prohibit-password|PermitRootLogin yes|" /etc/ssh/sshd_config \
	&& sed -ri "s|^#?PermitRootLogin\s+.*|PermitRootLogin yes|" /etc/ssh/sshd_config \
	&& sed -ri "s|^#PasswordAuthentication|PasswordAuthentication|" /etc/ssh/sshd_config \
	&& sed -ri "s|^PasswordAuthentication no|PasswordAuthentication yes|" /etc/ssh/sshd_config \
	&& sed -ri "s|UsePAM yes|#UsePAM yes|g" /etc/ssh/sshd_config \
# Folder Data
	&& mkdir -p /data \
# Cleaning
	&& apt-get clean autoclean -y \
	&& apt-get autoremove -y \
	&& rm -rf /var/lib/{apt,dpkg,cache,log}/ \
	&& rm -rf /var/lib/apt/lists/*.lz4 \
	&& rm -rf /var/log/* \
	&& rm -rf /tmp/* \
	&& rm -rf /var/tmp/* \
	&& rm -rf /usr/share/doc/ \
	&& rm -rf /usr/share/man/ \
	&& rm -rf $HOME/.cache

# Port SSH
EXPOSE 22/tcp

# Setup SSH user
RUN useradd -m -s /usr/bin/bash -d /home/${USER_NAME} ${USER_NAME} \
	&& usermod --password ${USER_PASSWORD} ${USER_NAME}            \
	&& echo "${USER_NAME} ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers \
    && mkdir -p /home/${USER_NAME}/.ssh
COPY ${SSH_PUB_KEYFILE} /home/${USER_NAME}/.ssh/authorized_keys
RUN chown -R ${USER_NAME}:${USER_NAME} /home/${USER_NAME}/.ssh \
	&& chmod 700 /home/${USER_NAME}/.ssh                       \
	&& chmod 600 /home/${USER_NAME}/.ssh/authorized_keys

COPY entrypoint.sh /
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

CMD ["/usr/sbin/sshd", "-D"]
