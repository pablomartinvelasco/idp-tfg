package main

import (
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"sync/atomic"
	"time"
)

var version = "dev"

func serviceHandler(name, environment string) http.Handler {
	var requests atomic.Uint64
	mux := http.NewServeMux()
	mux.HandleFunc("GET /{$}", func(w http.ResponseWriter, _ *http.Request) {
		requests.Add(1)
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(struct {
			Environment string `json:"entorno"`
			Version     string `json:"version"`
		}{environment, version})
	})
	health := func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusOK)
	}
	mux.HandleFunc("GET /healthz", health)
	mux.HandleFunc("GET /readyz", health)
	mux.HandleFunc("GET /metrics", func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "text/plain; version=0.0.4")
		fmt.Fprintf(w, "# TYPE app_build_info gauge\napp_build_info{environment=%q,service=%q,version=%q} 1\n", environment, name, version)
		fmt.Fprintf(w, "# TYPE http_requests_total counter\nhttp_requests_total %d\n", requests.Load())
	})
	return mux
}

func main() {
	name, environment := os.Getenv("APP_NAME"), os.Getenv("APP_ENV")
	if name == "" {
		name = "idp-service"
	}
	if environment == "" {
		environment = "local"
	}
	server := &http.Server{
		Addr:              ":8080",
		Handler:           serviceHandler(name, environment),
		ReadHeaderTimeout: 5 * time.Second,
	}
	log.Fatal(server.ListenAndServe())
}
