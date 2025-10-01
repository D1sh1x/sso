.PHONY: run runmigrate

run:
	go run cmd/sso/main.go --config=./config/local.yaml

runmigrate:
	go run cmd/migrator/main.go --storage-path=./storage/sso.db --migrations-path=./migrations