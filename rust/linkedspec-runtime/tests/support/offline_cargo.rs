use std::{fs, io, path::Path};

pub(crate) fn seed_workspace_lock(workspace: &Path) -> io::Result<()> {
    // The parent fetches its locked dependencies. Cargo can resolve the child
    // package offline using those versions and update only the child's lockfile.
    fs::write(
        workspace.join("Cargo.lock"),
        include_bytes!("../../../Cargo.lock"),
    )
}
