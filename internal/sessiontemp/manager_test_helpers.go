package sessiontemp

import filelock "github.com/chaohuiyangjia/bolingcode/internal/identitylock"

func tryLockForTest(path string) (func(), error) {
	return filelock.Acquire(nilContext(), path)
}
