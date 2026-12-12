package cli

import (
	"fmt"
	"strings"
	"testing"

	"github.com/charmbracelet/x/ansi"

	"github.com/chaohuiyangjia/bolingcode/internal/control"
	"github.com/chaohuiyangjia/bolingcode/internal/provider"
)

type bolingVerifyAPI struct{ control.SessionAPI }

func (bolingVerifyAPI) ContextSnapshot() (int, int) { return 4200, 65536 }
func (bolingVerifyAPI) CompactRatio() float64       { return 0.8 }
func (bolingVerifyAPI) LastUsage() *provider.Usage {
	return &provider.Usage{PromptTokens: 4200, CompletionTokens: 100, TotalTokens: 4300, CacheHitTokens: 840, CacheMissTokens: 3360}
}
func (bolingVerifyAPI) SessionCache() (int, int) { return 840, 3360 }

func TestBolingVerifyFooterTelemetryOrderAndWorkspaceGreen(t *testing.T) {
	m := newTestChatTUI()
	base := newOwnedTestController(t, control.Options{})
	m.ctrl = bolingVerifyAPI{base}
	m.elapsed = 2
	groups := m.statusTelemetryGroups()
	plain := make([]string, len(groups))
	for i, g := range groups {
		plain[i] = ansi.Strip(g)
	}
	joined := strings.Join(plain, " ")
	t.Logf("TELEMETRY=%q", joined)
	t.Logf("WORKSPACE_COLOR=%v", statusAutoColor)

	for _, want := range []string{"CTX", "COMPACT", "SPEED", "CACHE"} {
		if !strings.Contains(joined, want) {
			t.Fatalf("footer missing %s in %q", want, joined)
		}
	}
	ctx := strings.Index(joined, "CTX")
	compact := strings.Index(joined, "COMPACT")
	speed := strings.Index(joined, "SPEED")
	cache := strings.Index(joined, "CACHE")
	if !(ctx < compact && compact < speed && speed < cache) {
		t.Fatalf("want CTX < COMPACT < SPEED < CACHE, got %q", joined)
	}
	if !strings.Contains(joined, "50.0 tok/s") || !strings.Contains(joined, "20.00%") {
		t.Fatalf("speed/cache values incorrect in %q", joined)
	}
	if !strings.Contains(fmt.Sprintf("%v", statusAutoColor), "#39ff14") {
		t.Fatalf("workspace tag must use neon green, got %v", statusAutoColor)
	}
	tag := modeTagStyle(statusAutoColor, modeTagDark).Render("Workspace")
	block := m.renderStatusBlock(m.primaryStatusLine(tag, false, false), 120)
	t.Logf("RENDERED FOOTER:\n%s", ansi.Strip(block))
}
