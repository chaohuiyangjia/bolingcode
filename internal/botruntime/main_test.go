package botruntime

import (
	"testing"

	"github.com/chaohuiyangjia/bolingcode/internal/testenv"
)

func TestMain(m *testing.M) {
	testenv.RunWithIsolatedUserState(m)
}
