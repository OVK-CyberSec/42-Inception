#!/bin/bash
set -e

WP_PATH="/var/www/html"

# Read passwords from Docker secrets
DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

# Wait for MariaDB to be ready
echo "Waiting for MariaDB..."
until wp db check \
	--dbhost=mariadb \
	--dbname="${MYSQL_DATABASE}" \
	--dbuser="${MYSQL_USER}" \
	--dbpass="${DB_PASSWORD}" \
	--allow-root 2>/dev/null; do
	sleep 2
done
echo "MariaDB is ready."

# Install WordPress if not already installed
if [ ! -f "${WP_PATH}/wp-config.php" ]; then
	echo "Downloading WordPress..."
	wp core download \
		--path="${WP_PATH}" \
		--allow-root

	echo "Creating wp-config.php..."
	wp config create \
		--path="${WP_PATH}" \
		--dbname="${MYSQL_DATABASE}" \
		--dbuser="${MYSQL_USER}" \
		--dbpass="${DB_PASSWORD}" \
		--dbhost=mariadb \
		--dbprefix=wp_ \
		--allow-root

	echo "Installing WordPress..."
	wp core install \
		--path="${WP_PATH}" \
		--url="https://${DOMAIN_NAME}" \
		--title="${WP_TITLE}" \
		--admin_user="${WP_ADMIN_USER}" \
		--admin_password="${WP_ADMIN_PASSWORD}" \
		--admin_email="${WP_ADMIN_EMAIL}" \
		--skip-email \
		--allow-root

	echo "Creating second WordPress user..."
	wp user create \
		"${WP_USER}" \
		"${WP_USER_EMAIL}" \
		--role=editor \
		--user_pass="${WP_USER_PASSWORD}" \
		--path="${WP_PATH}" \
		--allow-root

	chown -R www-data:www-data "${WP_PATH}"
	echo "WordPress setup complete."
fi

# Start php-fpm in foreground
echo "Starting php-fpm..."
exec php-fpm8.2 -F
