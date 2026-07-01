# Docker Development Environment for cshc-web

This is a Docker container and Docker Compose setup for the CSHC v3 website development environment. It is intended to serve a local copy of the `cshc-web` project with all necessary services (Django, Webpack, database, etc.) running in containers.

The containerized development environment is ideal for maintaining consistency across different development machines and simplifying onboarding for new team members.
- The requirements and packages are all pre-installed, elim­inating troublesome dependency conflicts.
- It provides a consistent development environment across all machines, reducing "works on my machine" issues.

## Docker Architecture
- `web`: Django application server running on port 8000
- `webpack`: Frontend asset bundler running on port 3000
- `memcached`: Memcached service for caching on port 11211

## Prerequisites
Docker and Docker Compose are required to run this development environment. On Windows, WSL2 is used as the Docker backend.
- Docker
- Docker Compose
- (Windows Only) Windows Subsystem for Linux v2 (WSL2)

A clone of the [cshc-web](https://github.com/cshc/cshc-web) repository is also required, and is expected to be in the parent directory of this repository, in a folder named `cshc-web`

### Windows
On Windows you will install the Docker Desktop application which includes Docker and Docker Compose.
1. Install WSL2
https://learn.microsoft.com/en-us/windows/wsl/install
2. Install Docker Desktop for Windows
https://docs.docker.com/desktop/setup/install/windows-install/

### Mac
Docker Desktop can be inst­alled on Mac with Intel or Apple Silicon processors.
1. Install Docker Desktop for Mac
https://docs.docker.com/desktop/setup/install/mac-install/

### Linux
On Linux you do not need the Docker Desktop application, just the Docker Engine and Docker Compose plugin.
1. Install the Docker Engine
https://docs.docker.com/engine/install/
2. Install the Docker Compose plugin
https://docs.docker.com/compose/install/linux/

## Development Environment Setup
The high-level setup process is:
* Clone this repository and the [cshc-web](https://github.com/cshc/cshc-web) project into your local development directory.
* Build the Docker container image.
* Configure your `.env` file with the required environment variables.
* Start the Docker containers using Docker Compose.
* Run initial database setup and site initialization.

In order for the containers to server your local copy of the `cshc-web` project, you need to ensure the project is cloned into the same parent directory as this repository.

Example directory structure:
```
development/
    ├── cshc-web/
    └── cshc-web-v3-dev/
```

**NB:** All `docker` and `docker-compose` commands must be run in the `cshc-web-v3-dev` directory.

### 1. Clone this project
```bash
mkdir development
cd development
git clone https://github.com/benlye/cshc-web-v3-dev.git
```

### 2. Clone the cshc-web project
**NB:** Skip this step if you already have `cshc-web` cloned in the parent directory.
```bash
git clone https://github.com/cshc/cshc-web.git
```

### 3. Create and configure your environment file:
Secrets are passed into the container via environment variables defined in the `.env` file. The file `.env.example` is a template that shows which variables are required.
```bash
cd cshc-web-v3-dev
cp .env.example .env
```

Edit `.env` and add your actual secrets and configuration.

### 4. (OPTIONAL) Build the Docker container image:
The container images can be built locally or pulled from Docker Hub. There is normally no need to build the image yourself, but if you prefer to, run:
```bash
cd cshc-web-v3-dev
docker build -t benlye/cshc-web-v3-dev .
```

If you skip this step, the published image will be automatically pulled from Docker Hub when you run `docker-compose up`.

### 5. Start the containers:
Start the containers using Docker Compose. Use the `-d` flag runs the containers in detached mode (in the background) o to run the containers in the foreground and see logs, simply omit the `-d` flag.

**Tip:** Run the containers in the foreground once to ensure that they start up without any errors (such as missing environmnent variables).

**NB:** If you run the containers in the foreground, use `Ctrl+C` twice to stop them. If running in detached mode, use `docker-compose down`.

```bash
docker-compose up -d
```

### 6. Check the containerers are running:
```bash
docker-compose ps
```

The output should show three containers running, similar to this:
```
$ docker-compose ps
NAME             IMAGE                           COMMAND                  SERVICE     CREATED          STATUS          PORTS
cshc-memcached   memcached:alpine                "docker-entrypoint.s…"   memcached   41 minutes ago   Up 41 minutes   0.0.0.0:11211->11211/tcp, [::]:11211->11211/tcp
cshc-web         benlye/cshc-web-v3-dev:latest   "/bin/bash -c 'cd sr…"   web         41 minutes ago   Up 41 minutes   0.0.0.0:8000->8000/tcp, [::]:8000->8000/tcp
cshc-webpack     benlye/cshc-web-v3-dev:latest   "npm run dev -- --ho…"   webpack     41 minutes ago   Up 41 minutes   0.0.0.0:3000->3000/tcp, [::]:3000->3000/tcp
$
```

### 7. Run initial setup commands
Once the containers are up we need to run some initial setup commands to initialize the database and site configuration. 

These steps are typically only needed one time, on first setup, but they can be used to refresh the database and local media files later if needed.

The commands are run inside the `web` container using `docker-compose exec`. The `-w /app/src` flag sets the working directory to `/app/src` where the Django application code is located.

#### 7.1. Import the latest database dump:
This command will copy the latest MySQL DB dump from the production Amazon S3 bucket to the local file system and convert it into a local SQLite3 database.

**NB:** The conversion phase takes several minutes to complete, so please be patient.
```bash
docker-compose exec -w /app/src web python manage.py import_db_dump
```

#### 7.2. Copy media files:
This command will create a local cache of media files from the production Amazon S3 bucket. It will also update the media files in the `cshc-v3-staging` bucket if needed.
```bash
docker-compose exec -w /app/src web python manage.py media_copy --local
```

#### 7.3. Initialize the site:
This command will initialize the site configuration and create and populate and necessary database tables for the stats. 

It should always be run after importing an updated database dump.
```bash
docker-compose exec -w /app/src web python manage.py init_site
```

## Running the Development Environment

### Start all services:

```bash
docker-compose up -d
```

The web site will now be available at http://localhost:8000

## Useful Commands

### Access the container shell:

```bash
docker-compose exec web bash
```

### Run Django management commands:

```bash
docker-compose exec web python src/manage.py <command>
```

### View logs:

```bash
docker-compose logs -f
```

### Stop services:

```bash
docker-compose down
```

### Check service status:

```bash
docker-compose ps
```

### Restart services:
```bash
docker-compose restart
```

### Restart services with new containers:
```bash
docker-compose restart --force-recreate
```

### Rebuild the container:

```bash
docker-compose down
docker build -t cshc-web-v3-dev .
docker-compose up -d
```

## Notes
- The container mounts your local `cshc-web` codebase, so changes are reflected immediately
- Memcached runs as a separate service
- Webpack and Django run in separate containers for better isolation
