DOCKER_COMPOSE=docker compose
DOCKER_NODE_CONTAINER=node
EXEC_NODE=$(DOCKER_COMPOSE) exec --user=node -T $(DOCKER_NODE_CONTAINER)
EXEC_NODE_WITH_TTY=$(DOCKER_COMPOSE) exec --user=node $(DOCKER_NODE_CONTAINER)
RUN_NODE=$(DOCKER_COMPOSE) run --rm --user=node $(DOCKER_NODE_CONTAINER)

##
###--------------#
###    Docker    #
###--------------#
##
network: ## Create the esv network if it does not exist
	docker network inspect esv >/dev/null 2>&1 || docker network create esv

build: ## Build all images
	$(DOCKER_COMPOSE) build

start: ## Start all containers
	$(DOCKER_COMPOSE) up -d

stop: ## Stop all containers
	$(DOCKER_COMPOSE) stop

down: ## Stop and remove containers and networks
	$(DOCKER_COMPOSE) down

down-clean: ## Stop and remove containers, networks and volumes (destructive)
	$(DOCKER_COMPOSE) down --volumes

pull: ## Pull service images
	$(DOCKER_COMPOSE) pull

sh: ## Connect to node container
	$(EXEC_NODE_WITH_TTY) sh

logs: ## Follow node container logs (since 1s)
	$(DOCKER_COMPOSE) logs -f $(DOCKER_NODE_CONTAINER) --since 1s

bash: sh ## Alias for sh
up: start ## Alias for up

install: pull compose.override.yaml network build node_modules start  ## Install the project

.PHONY: network build start stop down down-clean pull sh logs bash up install

##
###----------------------------#
###    Rules based on files    #
###----------------------------#
##

node_modules: ## Create node_modules
	$(RUN_NODE) pnpm install --frozen-lockfile

compose.override.yaml: ## Create compose.override.yaml
	cp compose.override.yaml.dist compose.override.yaml

##
###--------------------#
###    Help & Others   #
###--------------------#
##

.DEFAULT_GOAL := help

help: ## Display help messages from Makefile
	@grep -E '(^[a-zA-Z_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[32m%-20s\033[0m %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'

.PHONY: help
