# Docker Development Environment for cshc-web

## Prerequisites

- Docker
- Docker Compose
- AWS credentials configured in `~/.aws/` (see development.md)

## Setup

1. Create your environment file:

```bash
cp .env.example .env
```

2. Edit `.env` and add your actual secrets and configuration

3. Build the Docker image:

```bash
docker-compose build
```

4. Start the containers:

```bash
docker-compose up -d
```

5. Run initial setup (first time only):

```bash
docker-compose exec web bash
```

Inside the container:

```bash
cd src
python manage.py migrate
python manage.py init_site
```

## Running the Development Environment

Start all services:

```bash
docker-compose up
```

The application will be available at:
- Django: http://localhost:8000
- Webpack dev server: http://localhost:3000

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

### Rebuild after dependency changes:

```bash
docker-compose down
docker-compose build --no-cache
docker-compose up
```

## Importing Production Data

From inside the container:

```bash
cd deployment
fab -H sphinx.mythic-beasts.com database.import-prod-data
cd ../src
python manage.py migrate
```

## Environment Variables

All secrets and configuration should be stored in the `.env` file (not committed to git).
See `.env.example` for required variables.

## Notes

- The container mounts your local codebase, so changes are reflected immediately
- AWS credentials are mounted read-only from your host machine
- Memcached runs as a separate service
- Webpack and Django run in separate containers for better isolation
- `node_modules` is preserved in the container and not overwritten by the host mount