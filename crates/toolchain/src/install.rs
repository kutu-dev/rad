use std::io;

use clap::{ArgMatches, Command, arg, command, error};
use cmd_lib::run_cmd;
use map_self::MapSelfExt;
use thiserror::Error;
use tracing::{error, info, warn};

use crate::config::Config;

const FACTER_REPORTS_DIRECTORY_RELATIVE_PATH: &str = "nixos/hosts/hardware/";
const FACTER_REPORT_FILE_EXTENSION: &str = ".facter.json";

#[derive(Error, Debug)]
pub(crate) enum InstallError {
    #[error("The host '{0}' is not listed in the configuration file")]
    HostNotFound(String),

    #[error("IO error: {0}")]
    Io(#[from] io::Error),
}

pub(crate) fn get_subcommand() -> Command {
    Command::new("install")
        .about("Install NixOS via connecting to a machine running the custom installer ISO")
        .arg_required_else_help(true)
        .arg(arg!(<MACHINE> "the machine where NixOS should be installed"))
        .arg(arg!(--force))
}

pub(crate) fn dispatch_command(matches: &ArgMatches, config: &Config) -> Result<(), InstallError> {
    let machine_name = matches
        .get_one::<String>("MACHINE")
        .expect("This argument is required");

    let force = matches.get_flag("force");

    let machine = config
        .machines
        .iter()
        .find(|x| x.name == *machine_name)
        .ok_or(InstallError::HostNotFound(machine_name.to_string()))?;

    if machine.dangerous {
        warn!("@@@@@@@@@@@@@@@@@@@");
        warn!("@  DATA AT RISK!  @");
        warn!("@@@@@@@@@@@@@@@@@@@");

        warn!("Trying to install NixOS on a dangerous machine!")
    }

    if machine.dangerous && !force {
        error!(
            "Tried to install NixOS on a dangerous machine without the '--force' flag, aborting..."
        );
        return Ok(());
    }

    let repository_root_path = config
        .loaded_from_path
        .parent()
        .expect("The config file is always stored inside a directory");

    let flake_uri = repository_root_path.to_string_lossy().to_string() + "#" + &machine.name;

    let facter_file_path = repository_root_path
        .to_owned()
        .map_self_mut(|x| x.push(FACTER_REPORTS_DIRECTORY_RELATIVE_PATH))
        .map_self_mut(|x| x.push(machine.name.clone() + FACTER_REPORT_FILE_EXTENSION));

    let ssh_host = "root".to_string() + "@" + &machine.host;
    let ssh_port = machine.port;

    run_cmd!(
        "nixos-anywhere"
        --flake $flake_uri
        --generate-hardware-config nixos-facter $facter_file_path
        --target-host $ssh_host
        --ssh-port $ssh_port
    )?;

    Ok(())
}
