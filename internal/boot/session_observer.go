package boot

import (
	"github.com/wodeshijieya/bolingcode/internal/agent"
	"github.com/wodeshijieya/bolingcode/internal/history"
)

func newObservedSession(systemPrompt string) *agent.Session {
	session := agent.NewSession(systemPrompt)
	session.SetPersistObserver(history.PersistObserver())
	return session
}
