#!/bin/bash
set -e

# Read passwords from Docker secrets
DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

# Initialize the database if not already done
if [ ! -d "/var/lib/mysql/mysql" ]; then
	echo "Initializing MariaDB data directory..."
	mysql_install_db --user=mysql --datadir=/var/lib/mysql > /dev/null

	# Start MariaDB temporarily to set up the database
	mysqld_safe --skip-networking &
	MYSQL_PID=$!

	# Wait for MariaDB to be ready
	until mysqladmin ping --silent; do
		sleep 1
	done

	# Create database and users
	mysql -u root <<-EOSQL
		ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
		DELETE FROM mysql.user WHERE User='';
		DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
		DROP DATABASE IF EXISTS test;
		DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
		CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
		CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
		GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
		FLUSH PRIVILEGES;
	EOSQL

	# Stop the temporary instance
	mysqladmin -u root -p"${DB_ROOT_PASSWORD}" shutdown || true
	wait $MYSQL_PID 2>/dev/null || true
	echo "MariaDB initialized."
fi

# Start MariaDB in the foreground
exec mysqld_safe
