.PHONY: backend check-backend check-architecture

backend:
	cd backend && go build -o kalumirud ./cmd/kalumirud

check-backend:
	cd backend && go test ./...
	cd backend && go vet ./...

check-architecture:
	python3 scripts/check_architecture.py
