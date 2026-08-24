NAME		= inception

DATA_DIR	= /home/$(LOGIN)/data
WP_DIR		= $(DATA_DIR)/wordpress
DB_DIR		= $(DATA_DIR)/mariadb

LOGIN		= $(shell whoami)

all: setup
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build

setup:
	@mkdir -p $(WP_DIR)
	@mkdir -p $(DB_DIR)
	@echo "127.0.0.1 $(LOGIN).42.fr" | sudo tee -a /etc/hosts > /dev/null || true

down:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env down

stop:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env stop

clean: down
	docker system prune -af
	sudo rm -rf $(DATA_DIR)

fclean: clean
	docker volume prune -f
	docker network prune -f

re: fclean all

logs:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env logs -f

ps:
	docker compose -f srcs/docker-compose.yml --env-file srcs/.env ps

.PHONY: all setup down stop clean fclean re logs ps
