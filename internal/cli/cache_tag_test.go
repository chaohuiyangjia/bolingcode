package cli

import (
	"strings"
	"testing"

	"github.com/chaohuiyangjia/bolingcode/internal/control"
	"github.com/chaohuiyangjia/bolingcode/internal/provider"
)

// cacheTagCtrl stubs the two SessionAPI reads cacheTag performs; every other
// method panics via the embedded nil interface, which is exactly what we want
// from a focused status-line test.
type cacheTagCtrl struct {
	control.SessionAPI
	last      *provider.Usage
	hit, miss int
}

func (s cacheTagCtrl) LastUsage() *provider.Usage { return s.last }
func (s cacheTagCtrl) SessionCache() (int, int)   { return s.hit, s.miss }

func TestCacheTagShowsZeroHitWhenProviderReportsNoCacheFields(t *testing.T) {
	// BolingCode keeps CACHE visible from the first turn. Local llama.cpp
	// reports cached_tokens=0 on a cold turn with no hit/miss fields, so a
	// PromptTokens fallback renders an honest "turn hit 0.00%" instead of
	// hiding the metric until a later turn populates the fields.
	m := chatTUI{ctrl: cacheTagCtrl{last: &provider.Usage{PromptTokens: 1000}}}
	if got := m.cacheTag(); !strings.Contains(got, "0.00%") {
		t.Fatalf("cacheTag with no cache fields = %q, want 0.00%% rendered", got)
	}
}

func TestCacheTagShowsRealZeroHit(t *testing.T) {
	// A genuine full miss (provider reports the fields, hit is zero) is
	// informative and must still render.
	m := chatTUI{ctrl: cacheTagCtrl{last: &provider.Usage{PromptTokens: 1000, CacheMissTokens: 1000}}}
	if got := m.cacheTag(); !strings.Contains(got, "0.00%") {
		t.Fatalf("cacheTag with a real full miss = %q, want 0.00%% rendered", got)
	}
}

func TestCacheTagRendersHitRateAndSessionAverage(t *testing.T) {
	m := chatTUI{ctrl: cacheTagCtrl{
		last: &provider.Usage{CacheHitTokens: 80, CacheMissTokens: 20},
		hit:  700, miss: 300,
	}}
	got := m.cacheTag()
	if !strings.Contains(got, "80.00%") {
		t.Fatalf("cacheTag = %q, want turn rate 80.00%%", got)
	}
	if !strings.Contains(got, "70.00%") {
		t.Fatalf("cacheTag = %q, want session average 70.00%%", got)
	}
}
