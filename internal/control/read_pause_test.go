package control

import (
	"fmt"
	"testing"

	"github.com/chaohuiyangjia/bolingcode/internal/agent"
	"github.com/chaohuiyangjia/bolingcode/internal/event"
)

func TestReadPauseKeepsItsTerminalOutcome(t *testing.T) {
	err := fmt.Errorf("wrapped: %w", &agent.IncompleteReadError{Reason: "page budget"})
	if turnOutcome(err) != event.TurnOutcomeIncompleteRead {
		t.Fatal("read pause lost its outcome")
	}
}
