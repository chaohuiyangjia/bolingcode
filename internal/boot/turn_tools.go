package boot

import (
	"github.com/wodeshijieya/bolingcode/internal/agent"
	"github.com/wodeshijieya/bolingcode/internal/tool"
)

func registerInteractiveAgentTools(reg *tool.Registry) {
	reg.Add(agent.NewAskTool())
}
