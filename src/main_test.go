package main

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"testing"
)

func TestHello(t *testing.T) {
	t.Setenv("CHAOS_LEVEL", "")
	os.Unsetenv("CHAOS_LEVEL")

	rec := httptest.NewRecorder()
	hello(rec, httptest.NewRequest(http.MethodGet, "/", nil))

	if rec.Code != http.StatusOK {
		t.Fatalf("Unexpected status: %d", rec.Code)
	}

	if rec.Body.String() != "Hello, World!\n" {
		t.Fatalf("Unexpected body: %q", rec.Body.String())
	}
}

func TestHelloChaos(t *testing.T) {
	t.Setenv("CHAOS_LEVEL", "42")

	rec := httptest.NewRecorder()
	hello(rec, httptest.NewRequest(http.MethodGet, "/", nil))

	if rec.Body.String() != "Hello, World!\nCHAOS_LEVEL=42\n" {
		t.Fatalf("Unexpected body: %q", rec.Body.String())
	}
}

func TestRunInvalidAddress(t *testing.T) {
	if err := run(context.Background(), "invalid"); err == nil {
		t.Fatal("Expected startup error")
	}
}

func TestRunShutdown(t *testing.T) {
	ctx, cancel := context.WithCancel(context.Background())
	cancel()

	if err := run(ctx, "127.0.0.1:0"); err != nil {
		t.Fatal(err)
	}
}

func TestHealth(t *testing.T) {
	rec := httptest.NewRecorder()
	health(rec, httptest.NewRequest(http.MethodGet, "/health", nil))

	if rec.Code != http.StatusOK {
		t.Fatalf("Unexpected status: %d", rec.Code)
	}
}

func TestCheckHealth(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(health))
	defer server.Close()

	if err := checkHealth(server.URL); err != nil {
		t.Fatal(err)
	}
}

func TestCheckHealthFailure(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(
		func(w http.ResponseWriter, r *http.Request) {
			w.WriteHeader(http.StatusServiceUnavailable)
		},
	))
	defer server.Close()

	if err := checkHealth(server.URL); err == nil {
		t.Fatal("Expected healthcheck error")
	}
}
