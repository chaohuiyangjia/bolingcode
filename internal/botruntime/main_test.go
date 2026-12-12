package botruntime

import (
	"testing"

	"github.com/wodeshijieya/bolingcode/internal/testenv"
)

func TestMain(m *testing.M) {
	testenv.RunWithIsolatedUserState(m)
}
