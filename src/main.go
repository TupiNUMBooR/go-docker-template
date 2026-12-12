package main

import (
	"context"
	"fmt"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"
)

var version = "dev"

func hello(w http.ResponseWriter, r *http.Request) {
	log.Printf("Request: %s %s", r.Method, r.URL.Path)
	fmt.Fprintln(w, "Hello, World!")

	if chaos, ok := os.LookupEnv("CHAOS_LEVEL"); ok {
		fmt.Fprintf(w, "CHAOS_LEVEL=%s\n", chaos)
	}
}

func run(ctx context.Context, addr string) error {
	mux := http.NewServeMux()
	mux.HandleFunc("/", hello)

	server := &http.Server{
		Addr:              addr,
		Handler:           mux,
		ReadHeaderTimeout: 5 * time.Second,
	}

	errCh := make(chan error, 1)

	go func() {
		log.Printf("Listening on %s (version=%s)", addr, version)

		if chaos, ok := os.LookupEnv("CHAOS_LEVEL"); ok {
			log.Printf("CHAOS_LEVEL=%s", chaos)
		}

		errCh <- server.ListenAndServe()
	}()

	select {
	case err := <-errCh:
		return err
	case <-ctx.Done():
		log.Println("Shutting down...")
	}

	timeout, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if err := server.Shutdown(timeout); err != nil {
		return err
	}

	if err := <-errCh; err != http.ErrServerClosed {
		return err
	}

	log.Println("Server stopped")
	return nil
}

func main() {
	log.SetFlags(log.LstdFlags | log.LUTC | log.Lmicroseconds | log.Lshortfile)

	ctx, stop := signal.NotifyContext(
		context.Background(), os.Interrupt, syscall.SIGTERM,
	)
	defer stop()

	if err := run(ctx, ":8080"); err != nil {
		log.Fatal(err)
	}
}
