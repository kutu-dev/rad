//! Toolchain to make operating on the repository easier.

mod config;
mod deploy;
mod generate;
mod install;
mod secrets;
mod vm;

use std::path::{Path, PathBuf};
use std::{env, io};

use clap::{ArgMatches, Command, command};
use map_self::MapSelfExt;
use serde::de;
use thiserror::Error;
use tracing::{error, info};

use crate::config::Config;
use crate::config::ConfigError;
use crate::deploy::DeployError;
use crate::install::InstallError;

fn append_to_path(relative_path: &str, root_path: &Path) -> PathBuf {
    root_path
        .to_path_buf()
        .map_self_mut(|x| x.push(relative_path))
}

fn get_matches() -> ArgMatches {
    // HACK: Force the compiler to recompile the crate when Cargo.toml changes so
    //       the data retrived by `command!()` is always up to date.
    include_str!("../Cargo.toml");

    let generate = Command::new("generate").about("Generate files for the repository");

    command!()
        .subcommand(vm::get_subcommand())
        .subcommand(install::get_subcommand())
        .subcommand(secrets::get_subcommand())
        .subcommand(deploy::get_subcommand())
        .subcommand(generate)
        .arg_required_else_help(true)
        .get_matches()
}

#[derive(Error, Debug)]
enum RunError {
    #[error("Config error: {0}")]
    Config(#[from] ConfigError),

    #[error("Install error: {0}")]
    Install(#[from] InstallError),

    #[error("Deploy error: {0}")]
    Deploy(#[from] DeployError),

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

    if let Some(matches) = matches.subcommand_matches("secrets") {
        secrets::dispatch_command(matches, &config)?;
    }

    if let Some(matches) = matches.subcommand_matches("deploy") {
        deploy::dispatch_command(matches, &config)?;
    }

    if let Some(_matches) = matches.subcommand_matches("generate") {
        generate::generate_files(&config)?;
    }

    Ok(())
}

fn main() {
    if let Err(err) = run() {
        error!("Unexpected error: {err}")
    }
}
