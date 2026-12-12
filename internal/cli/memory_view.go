package cli

import (
	"time"

	"github.com/wodeshijieya/bolingcode/internal/control"
	"github.com/wodeshijieya/bolingcode/internal/memory"
)

func renderMemory(width int, set *memory.Set) string {
	return viewProtectLines(control.RenderMemorySummary(set, time.Now().UTC()), width)
}
