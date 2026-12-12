package skill

import (
	"testing"

	"github.com/wodeshijieya/bolingcode/internal/skill/skillwatch"
	"github.com/wodeshijieya/bolingcode/internal/testenv"
)

func TestMain(m *testing.M) {
	// Watch tests spawn the helper by re-executing os.Executable(), which here
	// is this test binary. Serve the pipe instead of re-running the suite.
	if skillwatch.MaybeRunHelper() {
		return
	}
	testenv.RunWithIsolatedUserState(m)
}
