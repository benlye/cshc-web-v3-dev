FROM python:3.6-buster

# Set environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    DEBIAN_FRONTEND=noninteractive \
    NODE_VERSION=10.15.0 \
    CSHC_WEB_REPO=https://raw.githubusercontent.com/cshc/cshc-web/refs/heads/master

# Update sources.list to use Debian archive for Buster
RUN sed -i 's/deb.debian.org/archive.debian.org/g' /etc/apt/sources.list && \
    sed -i 's|security.debian.org|archive.debian.org|g' /etc/apt/sources.list && \
    sed -i '/buster-updates/d' /etc/apt/sources.list

# Install system dependencies including build tools
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    make \
    build-essential \
    python-dev \
    python \
    libjpeg-dev \
    libpq-dev \
    default-libmysqlclient-dev \
    libssl-dev \
    zlib1g-dev \
    libffi-dev \
    libyaml-dev \
    gettext \
    memcached \
    git \
    curl \
    wget \
    xz-utils \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

# Install Node.js from official binaries
RUN curl -fsSLO https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz \
    && tar -xJf node-v${NODE_VERSION}-linux-x64.tar.xz -C /usr/local --strip-components=1 \
    && rm node-v${NODE_VERSION}-linux-x64.tar.xz \
    && ln -s /usr/local/bin/node /usr/local/bin/nodejs

# Configure npm to use Python 2 for node-gyp
RUN npm config set python /usr/bin/python2.7

# Set working directory
WORKDIR /app

# Download the requirement and package files from the cshc-web repository
RUN mkdir -p /app/requirements \
    && curl -fsSL ${CSHC_WEB_REPO}/package.json -o /app/package.json \
    && curl -fsSL ${CSHC_WEB_REPO}/package-lock.json -o /app/package-lock.json \
    && curl -fsSL ${CSHC_WEB_REPO}/requirements/base.txt -o /app/requirements/base.txt \
    && curl -fsSL ${CSHC_WEB_REPO}/requirements/local.txt -o /app/requirements/local.txt

# Install Python dependencies
# Use /usr/local/src for editable packages to avoid conflicts with mounted volumes
# Fix version conflicts
RUN mkdir -p /usr/local/src \
    && pip install --upgrade pip \
    && sed -i 's/django-contrib-comments==1.8.0/django-contrib-comments==1.9.0/g' requirements/base.txt \
    && pip install 'graphene<3.0' \
    && pip install --src /usr/local/src -r requirements/local.txt

# Install the certifi CA bundle (match the prod version)
# Not entirely sure why this isn't in the Python requirements files.
RUN pip install certifi==2018.10.15

# Install npm dependencies
RUN npm install

# Download mysql2sqlite script and make it executable
RUN curl -fsSL https://raw.githubusercontent.com/dumblob/mysql2sqlite/refs/heads/master/mysql2sqlite -o /usr/local/bin/mysql2sqlite \
&& chmod +x /usr/local/bin/mysql2sqlite

# Default command
CMD ["/bin/bash"]
