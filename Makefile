.PHONY: test build docker-build docker-up

test:
	cargo test

build:
	cargo build --release

docker-build:
	docker build -t $(notdir $(CURDIR)):latest .

docker-up:
	docker compose up --build
