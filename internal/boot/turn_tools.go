package boot

import (
	"github.com/chaohuiyangjia/bolingcode/internal/agent"
	"github.com/chaohuiyangjia/bolingcode/internal/tool"
)

func registerInteractiveAgentTools(reg *tool.Registry) {
	reg.Add(agent.NewAskTool())
}
