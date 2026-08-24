*This project has been created as part of the 42 curriculum by <login>.*

# Inception

## Description

Inception is a system administration project from the 42 School curriculum. It consists of setting up a small infrastructure using Docker Compose inside a virtual machine. The stack includes three services — NGINX (reverse proxy with TLS), WordPress (PHP-FPM application), and MariaDB (database) — each running in its own dedicated container.

### Design choices

**Virtual Machines vs Docker**
- A VM emulates a full OS with its own kernel; it is heavier and slower to start.
- Docker containers share the host kernel and are lightweight, fast to start, and easily reproducible. For this project, Docker is the right tool: we want isolated, portable service definitions, not full OS virtualization.

**Secrets vs Environment Variables**
- Environment variables (`.env`) are suitable for non-sensitive configuration (domain name, usernames).
- Docker Secrets store sensitive data (passwords) as files in `/run/secrets/` inside the container, never exposed in environment variables or image layers. Used here for all passwords.

**Docker Network vs Host Network**
- `network: host` makes the container share the host's network namespace — no isolation, no DNS between containers.
- A custom bridge network (`inception_net`) gives each container a DNS name matching its service name, full isolation, and controlled port exposure. Only port 443 is published to the host.

**Docker Volumes vs Bind Mounts**
- Bind mounts link a host path directly; portable only if the path exists.
- Named volumes are managed by Docker and driver-configurable. The subject requires named volumes stored under `/home/<login>/data`, achieved with `driver_opts: type: none, o: bind`.

---

## Instructions

### Prerequisites
- Docker and Docker Compose installed on the VM.
- `sudo` access (to write to `/etc/hosts` and create `/home/<login>/data`).
- Replace `login` in `srcs/.env` and the Makefile with your 42 login.

### Setup secrets
Edit the files in `secrets/` with strong passwords before the first build:
```
secrets/db_password.txt
secrets/db_root_password.txt
secrets/wp_admin_password.txt
secrets/wp_user_password.txt
```

### Build and run
```bash
make
```

### Stop
```bash
make down
```

### Full reset (removes containers, images, data)
```bash
make fclean
```

### Access the site
Open `https://<login>.42.fr` in your browser (accept the self-signed TLS certificate).

---

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Docker Compose reference](https://docs.docker.com/compose/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/kb/en/)
- [WordPress CLI (WP-CLI)](https://wp-cli.org/)
- [PHP-FPM configuration](https://www.php.net/manual/en/install.fpm.configuration.php)
- [PID 1 in Docker containers](https://blog.phusion.nl/2015/01/20/docker-and-the-pid-1-zombie-reaping-problem/)
- [Docker Secrets](https://docs.docker.com/engine/swarm/secrets/)

### AI usage
Claude (claude.ai) was used to assist with: generating initial Dockerfile and shell script templates, reviewing configuration logic, and drafting documentation. All generated content was reviewed, understood, and adapted manually before inclusion.
