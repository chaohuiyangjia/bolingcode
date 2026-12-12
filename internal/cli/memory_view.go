package cli

import (
	"time"

	"github.com/chaohuiyangjia/bolingcode/internal/control"
	"github.com/chaohuiyangjia/bolingcode/internal/memory"
)

func renderMemory(width int, set *memory.Set) string {
	return viewProtectLines(control.RenderMemorySummary(set, time.Now().UTC()), width)
}
