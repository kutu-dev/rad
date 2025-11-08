use std::io;

use clap::{ArgMatches, Command, arg};
use duct::cmd;
use thiserror::Error;

use crate::{config::Config, generate};

#[derive(Error, Debug)]
pub(crate) enum DeployError {
    #[error("The host '{0}' is not listed in the configuration file")]
    HostNotFound(String),

    #[error("IO error: {0}")]
    Io(#[from] io::Error),
}

pub(crate) fn get_subcommand() -> Command {
    Command::new("deploy")
        .about("Deploy and switch to a new NixOS configuration derivation for the given machine")
        .arg_required_else_help(true)
        .arg(arg!(<MACHINE> "the machine where NixOS should be installed"))
}

pub(crate) fn dispatch_command(matches: &ArgMatches, config: &Config) -> Result<(), DeployError> {
    generate::generate_files(config)?;

    let machine_name = matches
        .get_one::<String>("MACHINE")
        .expect("This argument is required");

    let machine = config
        .get_machine_by_name(machine_name)
        .ok_or(DeployError::HostNotFound(machine_name.to_string()))?;

    let host = "main@".to_string() + &machine.host;
    let flake_uri = config.root_path().to_string_lossy().to_string() + "#" + &machine.name;

    cmd! {
        "nixos-rebuild",

        "--target-host",
        host,

        "--use-remote-sudo",
        "switch",

        "--flake",
        flake_uri
    }
    .env("NIX_SSHOPTS", format!("-p {}", machine.port))
    .run()?;

    Ok(())
}
