//! The build step of WittyVisualizer: reads the effect sources in `src/` and writes the data
//! the apps load into `dist/`. See `docs/RUST-PORT.md`.

pub mod build;
pub mod shader;
/// The effect file format, which the apps check own effects with too.
pub use witty_visualizer_core::effect_file as format;
