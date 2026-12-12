package appidentity

const (
	// AppUserModelID belongs to Desktop, independently of installed Studio versions.
	// Keep it stable across upgrades and aligned with the Electron shell.
	AppUserModelID = "io.bolingcode.desktop"
	DisplayName    = "BolingCode"

	// Old Desktop and Wails Studio shared this ID; ownership must precede migration.
	legacyAppUserModelID      = "BolingCode"
	studioAppUserModelID      = "io.bolingcode.studio"
	legacyTauriAppUserModelID = "dev.bolingcode.desktop"
)
