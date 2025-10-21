//! Implemention of a plugin that sets up a logger using the
//! [Tracing](https://lib.rs/crates/tracing) library.

use tracing_subscriber::{EnvFilter, fmt};
use tracing_subscriber::filter::LevelFilter;

/// Set up the main logger for both [Tracing](https://lib.rs/crates/tracing)
/// and [Log](https://docs.rs/log/latest/log/)
pub fn setup() {
    let filter = EnvFilter::builder()
        .with_default_directive(LevelFilter::INFO.into())
        .from_env_lossy();

    tracing_subscriber::fmt()
        .with_env_filter(filter)
        .init();
}
