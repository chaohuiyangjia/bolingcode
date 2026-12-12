package remote

import "github.com/chaohuiyangjia/bolingcode/internal/config"

// defaultManagedKnownHosts is the BolingCode-managed known_hosts path. It is a
// thin indirection over config so tests can leave HostKeyPolicy.ManagedPath
// empty and still get an isolated file under BOLINGCODE_HOME.
func defaultManagedKnownHosts() string {
	return config.RemoteKnownHostsPath()
}
