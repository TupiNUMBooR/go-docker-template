#!/usr/bin/env bash
# go-check.sh
set -euo pipefail

mkdir -p ./user

(
  cd src

  printf '\n=== Vet ===\n'
  go vet ./...

  printf '\n=== Verify dependencies ===\n'
  go mod verify

  printf '\n=== Check module files ===\n'
  go mod tidy -diff

  printf '\n=== Tests ===\n'
  go test -v -coverpkg=./... -coverprofile=../user/coverage.out ./...

  printf '\n=== Coverage ===\n'
  go tool cover -func=../user/coverage.out

  printf '\n=== HTML report ===\n'
  go tool cover -html=../user/coverage.out -o ../user/coverage.html

  printf '\nAll checks passed.\n'
)
