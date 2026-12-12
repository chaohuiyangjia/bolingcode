package sessiontemp

import filelock "github.com/wodeshijieya/bolingcode/internal/identitylock"

func tryLockForTest(path string) (func(), error) {
	return filelock.Acquire(nilContext(), path)
}
