package plugin

import "github.com/wodeshijieya/bolingcode/internal/tool"

func findToolByName(tools []tool.Tool, name string) tool.Tool {
	for _, candidate := range tools {
		if candidate.Name() == name {
			return candidate
		}
	}
	return nil
}
