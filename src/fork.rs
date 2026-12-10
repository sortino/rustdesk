//! Settings that belong to this fork, kept in one file so upstream merges stay clean.

/// The name shown in the interface. The internal app name stays "RustDesk":
/// it sets the config folder, the device ID, the service and the install paths.
pub const DISPLAY_NAME: &str = "Remote Desktop";
