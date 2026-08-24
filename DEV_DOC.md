# Developer Documentation — Inception

## Environment setup from scratch

### Prerequisites
- A VM running Debian or Ubuntu.
- Docker Engine installed: https://docs.docker.com/engine/install/debian/
- Docker Compose plugin: included with recent Docker installations.
- `sudo` privileges.

### Configuration files

| File | Purpose |
|---|---|
| `srcs/.env` | Non-sensitive environment variables (domain, DB name, usernames) |
| `secrets/*.txt` | Sensitive data (passwords) — passed to containers via Docker Secrets |
| `srcs/docker-compose.yml` | Service definitions, volumes, network |
| `Makefile` | Build/run/clean entrypoint |

### Secrets setup

Before the first build, populate `secrets/` with strong passwords:

```bash
echo 'MyDbPass42!' > secrets/db_password.txt
echo 'MyRootPass42!' > secrets/db_root_password.txt
echo 'MyAdminPass42!' > secrets/wp_admin_password.txt
echo 'MyEditorPass42!' > secrets/wp_user_password.txt
```

Make sure `secrets/` is listed in `.gitignore`.

### Domain name

Add the domain to `/etc/hosts` (the `make` target does this automatically):
```
127.0.0.1   <login>.42.fr
```

Update `DOMAIN_NAME` in `srcs/.env` with your actual 42 login.

---

## Build and launch

```bash
# First build and start
make

# Rebuild after changes
make re

# Stop and remove containers (data kept)
make down

# Full clean: containers + images + data directories
make fclean
```

The Makefile calls:
```bash
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
```

---

## Container and volume management

### Useful commands

```bash
# List running containers
docker ps

# Enter a running container
docker exec -it nginx bash
docker exec -it wordpress bash
docker exec -it mariadb bash

# View logs
docker logs -f wordpress

# List volumes
docker volume ls

# Inspect a volume
docker volume inspect srcs_wp_files
docker volume inspect srcs_db_data
```

### Check the database directly

```bash
docker exec -it mariadb mysql -u root -p
# Enter the root password from secrets/db_root_password.txt
```

---

## Data persistence

| Volume name | Host path | Content |
|---|---|---|
| `srcs_wp_files` | `/home/<login>/data/wordpress` | WordPress PHP files, themes, uploads |
| `srcs_db_data` | `/home/<login>/data/mariadb` | MariaDB database files |

Both volumes use the `local` driver with `type: none, o: bind`, making them named Docker volumes that are stored at a known host path (as required by the subject).

Data persists across `make down` / `make up` cycles. Only `make fclean` removes it.

---

## Architecture overview

```
Internet
    |
  [443] HTTPS
    |
 [nginx container]       -- TLSv1.2/1.3, self-signed cert
    |
  [9000] FastCGI
    |
 [wordpress container]   -- php-fpm, WP-CLI setup
    |
  [3306] MySQL protocol
    |
 [mariadb container]     -- custom init script
    |
 [named volumes: wp_files, db_data]
```

All containers are connected through the `inception_net` bridge network. NGINX is the only container with a port published to the host (`443:443`). WordPress and MariaDB are reachable only from within the Docker network.
