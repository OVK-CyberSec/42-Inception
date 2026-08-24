# User Documentation — Inception

## Services provided

The Inception stack runs three services:

- **NGINX** — HTTPS reverse proxy, the only public entry point (port 443).
- **WordPress** — the website and its admin panel, running via PHP-FPM.
- **MariaDB** — the database storing all WordPress content.

## Start and stop the project

**Start everything:**
```bash
make
```

**Stop containers (data preserved):**
```bash
make down
```

**Stop without removing containers:**
```bash
make stop
```

## Access the website

Open your browser and go to:
```
https://<login>.42.fr
```

Accept the self-signed TLS certificate warning (normal for a local dev setup).

**WordPress admin panel:**
```
https://<login>.42.fr/wp-admin
```

Log in with the credentials defined in `secrets/wp_admin_password.txt` and the admin username set in `srcs/.env` (`WP_ADMIN_USER`).

## Locate and manage credentials

| What | Where |
|---|---|
| Database user password | `secrets/db_password.txt` |
| Database root password | `secrets/db_root_password.txt` |
| WordPress admin password | `secrets/wp_admin_password.txt` |
| WordPress editor password | `secrets/wp_user_password.txt` |
| Usernames, domain, DB name | `srcs/.env` |

> ⚠️ Never commit the `secrets/` folder or `srcs/.env` to a public Git repository.

## Check that services are running

```bash
make ps
```

All three services (`nginx`, `wordpress`, `mariadb`) should show status **Up**.

To see live logs:
```bash
make logs
```

To check a specific service:
```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```
