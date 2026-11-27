# RUNTIME=compose (default, docker compose) | podman (plain podman run)
# COMPOSE="podman compose" also works for the compose path.
RUNTIME ?= compose
COMPOSE ?= docker compose

-include .env
export

ifeq ($(RUNTIME),podman)
FCLI = ./scripts/fcli-podman.sh
else
FCLI = $(COMPOSE) run --rm fcli
endif

REPO_URL ?= https://github.com/Kheav-Kienghok/foodexpress-api.git
SRC_DIR  ?= ./target
APP_VERSION ?= FoodExpressAPI:1.0

.PHONY: help init clone pull version login appversion scan upload issues report logout clean
help:
	@echo "make init       - create .env from .env.example"
	@echo "make clone      - clone foodexpress-api into $(SRC_DIR)"
	@echo "make version    - check fcli image works"
	@echo "make login      - SSC login (session kept in fcli_session volume)"
	@echo "make appversion - create $(APP_VERSION)"
	@echo "make scan PACKAGE=out/package.zip   - ScanCentral SAST scan from a package"
	@echo "make upload FPR=out/results.fpr     - upload a local .fpr"
	@echo "make issues     - list issues"
	@echo "make report     - PDF report to ./out"
	@echo "make logout     - end session"
	@echo "Podman: add RUNTIME=podman   (or COMPOSE='podman compose')"

init:
	@test -f .env || cp .env.example .env
	@echo ".env ready - edit it"

clone:
	@test -d $(SRC_DIR)/.git && git -C $(SRC_DIR) pull || git clone $(REPO_URL) $(SRC_DIR)

version:
	$(FCLI) --version

login:
	$(FCLI) ssc session login --url "$(SSC_URL)" -u "$(SSC_USER)" -p "$(SSC_PASS)"

appversion:
	$(FCLI) ssc appversion create "$(APP_VERSION)" --auto-required-attrs --skip-if-exists

scan:
	@test -n "$(PACKAGE)" || (echo "Usage: make scan PACKAGE=out/package.zip"; exit 1)
	$(FCLI) sc-sast session login --ssc-url "$(SSC_URL)" -u "$(SSC_USER)" -p "$(SSC_PASS)" -c "$(SC_CLIENT_TOKEN)"
	$(FCLI) sc-sast scan start --publish-to "$(APP_VERSION)" --package-file "/$(PACKAGE)" --store scan

upload:
	@test -n "$(FPR)" || (echo "Usage: make upload FPR=out/results.fpr"; exit 1)
	$(FCLI) ssc artifact upload --appversion "$(APP_VERSION)" -f "/$(FPR)"

issues:
	$(FCLI) ssc issue list --appversion "$(APP_VERSION)"

report:
	$(FCLI) ssc report create --appversion "$(APP_VERSION)" --template 3 -f /out/FoodExpressAPI-Report.pdf

logout:
	$(FCLI) ssc session logout

clean:
	-$(COMPOSE) down -v
	-podman volume rm fcli_session
