use std::{
    cell::LazyCell,
    env, fs,
    io::{self, ErrorKind},
    path::PathBuf,
};

use crate::TMP_PATH;
use crate::config::Config;
use clap::{Arg, ArgMatches, Command, command, error};
use cmd_lib::{run_cmd, run_fun};
use map_self::MapSelfExt;
use serde::Deserialize;
use thiserror::Error;
use tracing::{error, info, warn};

const VM_PATH: &str = constcat::concat!(TMP_PATH, "vm/");

const VM_DRIVE_PATH: &str = constcat::concat!(VM_PATH, "disk.qcow2");
const VM_EFIVARS_PATH: &str = constcat::concat!(VM_PATH, "efivars.fd");

pub(crate) fn get_subcommand() -> Command {
    let run = Command::new("run").about("Run the virtual machine with the installer ISO mounted");
    let clean = Command::new("clean").about("Clean the virtual machine data");

    Command::new("vm")
        .about("Manage the dev environment local Qemu virtual machine")
        .arg_required_else_help(true)
        .subcommand(run)
        .subcommand(clean)
}

pub(crate) fn dispatch_command(matches: &ArgMatches, config: &Config) -> io::Result<()> {
    if matches.subcommand_matches("run").is_some() {
        run(config)?
    }

    if matches.subcommand_matches("clean").is_some() {
        clean()?
    }

    Ok(())
}

fn run(config: &Config) -> io::Result<()> {
    info!("Evaluating NixOS installer ISO");
    let iso_path = PathBuf::from(
        run_fun!(nixos-rebuild build-image --flake .#installer --image-variant iso-installer)?,
    );

    info!(?iso_path, "NixOS installer ISO built and ready");

    let drive_path = PathBuf::from(VM_DRIVE_PATH);
    if !drive_path.is_file() {
        info!("The disk drive file is missing, creating a new one");

        drive_path
            .parent()
            .expect("This path doesn't point to the root of the filesystem")
            .map_self(fs::create_dir_all)?;

        run_cmd!(qemu-img create -f qcow2 $VM_DRIVE_PATH 40G)?
    }

    let efivars_path = PathBuf::from(VM_EFIVARS_PATH);
    if !efivars_path.is_file() {
        info!("The EFI vars file is missing, creating a new one");

        fs::copy(&config.vm.ovmf.vars_path, efivars_path.clone())?;

        let permissions = efivars_path
            .metadata()?
            .permissions()
            .map_self_mut(|x| x.set_readonly(false));

        fs::set_permissions(VM_EFIVARS_PATH, permissions)?;
    }

    info!("Spinning up the virtual machine, port 22 (SSH) available at 22220...");

    let uefi_code_path = &config.vm.ovmf.code_path;
    run_cmd!(
        "qemu-system-x86_64"
        -enable-kvm
        -m 4G
        -net nic -net user,hostfwd=tcp::22220-:22
        -cdrom $iso_path
        -drive file=$VM_DRIVE_PATH
        -drive if=pflash,format=raw,readonly=on,file=$uefi_code_path
        -drive if=pflash,format=raw,file=$VM_EFIVARS_PATH
    )?;

    Ok(())
}

fn clean() -> io::Result<()> {
    info!("Removing all virtual machine data");

    if let Err(err) = fs::remove_dir_all(VM_PATH) {
        if let ErrorKind::NotFound = err.kind() {
            warn!("No virtual machine data found, no files where removed")
        } else {
            return Err(err);
        }
    };

    Ok(())
}
