package boot

import (
	"github.com/chaohuiyangjia/bolingcode/internal/agent"
	"github.com/chaohuiyangjia/bolingcode/internal/history"
)

func newObservedSession(systemPrompt string) *agent.Session {
	session := agent.NewSession(systemPrompt)
	session.SetPersistObserver(history.PersistObserver())
	return session
}
