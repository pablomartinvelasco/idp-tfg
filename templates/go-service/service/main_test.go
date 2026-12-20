package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestServiceExposesIdentityAndMetrics(t *testing.T) {
	handler := serviceHandler("svc-test", "staging")
	request := httptest.NewRecorder()
	handler.ServeHTTP(request, httptest.NewRequest(http.MethodGet, "/", nil))
	if request.Code != http.StatusOK || !strings.Contains(request.Body.String(), `"entorno":"staging"`) {
		t.Fatalf("unexpected service response: %d %s", request.Code, request.Body)
	}
	metrics := httptest.NewRecorder()
	handler.ServeHTTP(metrics, httptest.NewRequest(http.MethodGet, "/metrics", nil))
	if !strings.Contains(metrics.Body.String(), "http_requests_total 1") {
		t.Fatalf("unexpected metrics: %s", metrics.Body)
	}
}
