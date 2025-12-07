# Utiliser l'image officielle Ubuntu comme base
FROM ubuntu:22.04

# Définit les variables d'environnement
ENV DEBIAN_FRONTEND=noninteractive
ENV PASSWORD=code

# Mettre à jour le système et installer les dépendances de base
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y \
    sudo \
    curl \
    wget \
    git \
    vim \
    unzip \
    software-properties-common \
    build-essential \
    pkg-config \
    libssl-dev \
    libffi-dev \
    python3 \
    python3-pip \
    python3-venv \
    locales && \
    locale-gen en_US.UTF-8

# Créer un utilisateur 'coder' avec mot de passe et accès sudo
RUN useradd -m coder && echo "coder:${PASSWORD}" | chpasswd && adduser coder sudo

# Passer à l'utilisateur 'coder'
USER coder
WORKDIR /home/coder

# Installer code-server
RUN curl -fsSL https://code-server.dev/install.sh | sh

# Passer à root pour installer QEMU
USER root

# Installer QEMU et tous ses paquets
RUN apt-get update && apt-get install -y \
    qemu \
    qemu-kvm \
    qemu-utils \
    qemu-system \
    qemu-system-arm \
    qemu-system-x86 \
    qemu-system-misc \
    qemu-user \
    qemu-user-static \
    && rm -rf /var/lib/apt/lists/*

# Passer à l'utilisateur 'coder' par défaut
USER coder

# Exposer le port de code-server
EXPOSE 8080

# Lancer code-server à l'ouverture du conteneur
CMD ["code-server", "--bind-addr", "0.0.0.0:8080", "--auth", "password"]
