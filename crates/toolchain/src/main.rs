//! Toolchain to make operating on the repository easier.

mod config;
mod install;
mod vm;

use std::{env, io};

use clap::{ArgMatches, Command, command};
use thiserror::Error;
use tracing::{error, info};

use crate::config::Config;
use crate::config::ConfigError;
use crate::install::InstallError;

const TMP_PATH: &str = "/tmp/dev.dobon.rad/";

fn get_matches() -> ArgMatches {
    // HACK: Force the compiler to recompile the crate when Cargo.toml changes so
    //       the data retrived by `command!()` is always up to date.
    include_str!("../Cargo.toml");

    command!()
        .subcommand(vm::get_subcommand())
        .subcommand(install::get_subcommand())
        .arg_required_else_help(true)
        .get_matches()
}

#[derive(Error, Debug)]
enum RunError {
    #[error("Config error: {0}")]
    Config(#[from] ConfigError),

    #[error("Install error: {0}")]
    Install(#[from] InstallError),

    #[error("IO error: {0}")]
    Io(#[from] io::Error),
}

fn run() -> Result<(), RunError> {
    logging::setup();
    let matches = get_matches();

    let config = Config::try_new()?;
    info!("Config found and loaded:");
    info!("- Config file path: {:?}", config.loaded_from_path);
    info!("- OVMF UEFI code path: {:?}", config.vm.ovmf.code_path);
    info!(
        "- OVMF UEFI default efivars path: {:?}",
        config.vm.ovmf.vars_path
    );

    if let Some(matches) = matches.subcommand_matches("vm") {
        vm::dispatch_command(matches, &config)?;
    }

    if let Some(matches) = matches.subcommand_matches("install") {
        install::dispatch_command(matches, &config)?;
    }

    Ok(())
}

fn main() {
    if let Err(err) = run() {
        error!("Unexpected error: {err}")
    }
}
