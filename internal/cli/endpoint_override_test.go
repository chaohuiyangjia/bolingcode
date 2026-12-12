package cli

import (
	"strings"
	"testing"

	"github.com/chaohuiyangjia/bolingcode/internal/config"
)

func TestApplyEndpointOverride(t *testing.T) {
	cfg := config.Default()
	cfg.Providers = []config.ProviderEntry{{Name: "existing", Kind: "openai"}}
	cfg.DefaultModel = "existing"

	model, err := applyEndpointOverride(cfg, "http://127.0.0.1:8080/v1/", "qwen2.5:7b")
	if err != nil {
		t.Fatalf("applyEndpointOverride: %v", err)
	}
	if model != endpointProviderName {
		t.Fatalf("model = %q, want %q", model, endpointProviderName)
	}
	if len(cfg.Providers) != 2 || cfg.Providers[0].Name != endpointProviderName {
		t.Fatalf("synthetic provider not prepended: %+v", cfg.Providers)
	}
	p := cfg.Providers[0]
	if p.BaseURL != "http://127.0.0.1:8080/v1" {
		t.Fatalf("base_url = %q (trailing slash must be trimmed)", p.BaseURL)
	}
	if p.Kind != "openai" || len(p.Models) != 1 || p.Models[0] != "qwen2.5:7b" || p.Default != "qwen2.5:7b" {
		t.Fatalf("provider payload wrong: %+v", p)
	}
	if cfg.Providers[1].Name != "existing" {
		t.Fatal("configured provider was displaced")
	}
	if cfg.DefaultModel != endpointProviderName {
		t.Fatalf("default_model = %q", cfg.DefaultModel)
	}
}

func TestApplyEndpointOverrideRejectsBadURL(t *testing.T) {
	for _, endpoint := range []string{"", "ftp://x/v1", "127.0.0.1:8080/v1"} {
		cfg := config.Default()
		if _, err := applyEndpointOverride(cfg, endpoint, "m"); err == nil {
			t.Fatalf("endpoint %q should be rejected", endpoint)
		}
	}
}

func TestEndpointFlagRecognizedAsInteractive(t *testing.T) {
	for _, arg := range []string{"--endpoint", "--endpoint=http://x/v1", "--model-id", "--model-id=qwen"} {
		if !isDefaultInteractiveFlag(arg) {
			t.Fatalf("%s should route to interactive session", arg)
		}
	}
	_ = strings.TrimSpace
}
