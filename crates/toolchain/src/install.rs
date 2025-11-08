use std::{fmt::format, fs, io};

use clap::{ArgMatches, Command, arg, command, error};
use duct::cmd;
use map_self::MapSelfExt;
use thiserror::Error;
use tracing::{error, info, warn};

use crate::{config::Config, generate};

const FACTER_REPORTS_DIRECTORY_RELATIVE_PATH: &str = "nixos/hosts/hardware/";
const FACTER_REPORT_FILE_EXTENSION: &str = ".facter.json";

const AGE_PRIVATE_KEY_FILENAME: &str = "key.age.priv";
const RELATIVE_AGE_PRIVATE_KEY_PATH: &str = constcat::concat!("secrets/", AGE_PRIVATE_KEY_FILENAME);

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
        .arg(arg!(--force "Force the installation on dangerous machines"))
}

pub(crate) fn dispatch_command(matches: &ArgMatches, config: &Config) -> Result<(), InstallError> {
    generate::generate_files(config)?;

    let root_path = config.root_path();

    let machine_name = matches
        .get_one::<String>("MACHINE")
        .expect("This argument is required");

    let force = matches.get_flag("force");

    let machine = config
        .get_machine_by_name(machine_name)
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

    let flake_uri = root_path.to_string_lossy().to_string() + "#" + &machine.name;

    let facter_file_path = root_path
        .to_owned()
        .map_self_mut(|x| x.push(FACTER_REPORTS_DIRECTORY_RELATIVE_PATH))
        .map_self_mut(|x| x.push(machine.name.clone() + FACTER_REPORT_FILE_EXTENSION));

    let ssh_host = "root".to_string() + "@" + &machine.host;
    let ssh_port = machine.port;

    let age_private_key_path = crate::append_to_path(RELATIVE_AGE_PRIVATE_KEY_PATH, root_path);

    let extra_files_path = cmd!("mktemp", "-d").read()?;

    let extra_files_etc_files_path = format!("{extra_files_path}/persist/etc");
    let extra_files_age_private_key_path =
        format!("{extra_files_etc_files_path}/{AGE_PRIVATE_KEY_FILENAME}");

    fs::create_dir_all(extra_files_etc_files_path)?;
    fs::copy(age_private_key_path, extra_files_age_private_key_path)?;

    cmd! {
        "nixos-anywhere",

        "--flake",
        flake_uri,

        "--generate-hardware-config",
        "nixos-facter",
        facter_file_path,

        "--target-host",
        ssh_host,

        "--ssh-port",
        ssh_port.to_string(),

        "--extra-files",
        extra_files_path
    }
    .run()?;

    Ok(())
}
