use std::{
    cell::LazyCell,
    env,
    fmt::format,
    fs,
    io::{self, ErrorKind},
    path::PathBuf,
};

use crate::{config::Config, generate};
use clap::{Arg, ArgMatches, Command, command, error};
use duct::cmd;
use map_self::MapSelfExt;
use serde::Deserialize;
use thiserror::Error;
use tracing::{error, info, warn};

const RELATIVE_VM_PATH: &str = "vm/";

const RELATIVE_INSTALLER_ISO_PATH: &str = constcat::concat!(RELATIVE_VM_PATH, "installer.iso");
const RELATIVE_DRIVE_PATH: &str = constcat::concat!(RELATIVE_VM_PATH, "disk.qcow2");
const RELATIVE_EFIVARS_PATH: &str = constcat::concat!(RELATIVE_VM_PATH, "efivars.fd");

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
        clean(config)?
    }

    Ok(())
}

fn run(config: &Config) -> io::Result<()> {
    generate::generate_files(config)?;

    let root_path = config.root_path();
    fs::create_dir_all(crate::append_to_path(RELATIVE_VM_PATH, root_path))?;

    let iso_path = crate::append_to_path(RELATIVE_INSTALLER_ISO_PATH, root_path);
    if !iso_path.is_file() {
        info!("The installer ISO file is missing, evaluating a new one");
        
        let nix_store_iso_path = cmd! {
            "nixos-rebuild",
            "build-image",

            "--flake",
            format!("{}#installer", config.root_path().to_string_lossy()),

            "--image-variant",
            "iso-installer",
        }
        .read()?;

        fs::copy(nix_store_iso_path, &iso_path)?;
    }

    let drive_path = crate::append_to_path(RELATIVE_DRIVE_PATH, root_path);
    if !drive_path.is_file() {
        info!("The disk drive file is missing, creating a new one");
        cmd!("qemu-img", "create", "-f", "qcow2", &drive_path, "40G").run()?;
    }

    let efivars_path = crate::append_to_path(RELATIVE_EFIVARS_PATH, root_path);
    if !efivars_path.is_file() {
        info!("The EFI vars file is missing, creating a new one");

        fs::copy(&config.vm.ovmf.vars_path, efivars_path.clone())?;

        let permissions = efivars_path
            .metadata()?
            .permissions()
            .map_self_mut(|x| x.set_readonly(false));

        fs::set_permissions(&efivars_path, permissions)?;
    }

    info!(
        "Spinning up the virtual machine, port 22 (SSH), 80 (HTTP) and 443 (HTTPS) available at 2222, 8080 and 8443 respectively..."
    );

    let ssh_port_binding = "hostfwd=tcp::2222-:22";

    let http_port_binding = "hostfwd=tcp::8080-:80";

    let https_tcp_port_binding = "hostfwd=tcp::8443-:443";
    let https_udp_port_binding = "hostfwd=udp::8443-:443";

    let network_config = format!(
        "user,{ssh_port_binding},{http_port_binding},{https_tcp_port_binding},{https_udp_port_binding}"
    );

    let uefi_code_path = &config.vm.ovmf.code_path;
    cmd! {
        "qemu-system-x86_64",
        "-enable-kvm",
        
        "-m", "4G",
        
        "-net", "nic",
        "-net", network_config,
        
        "-cdrom", iso_path,
        
        "-drive", format!("file={}", drive_path.to_string_lossy()),
        "-drive", format!("if=pflash,format=raw,readonly=on,file={}", uefi_code_path.to_string_lossy()),
        "-drive", format!("if=pflash,format=raw,file={}", efivars_path.to_string_lossy())
    }
    .run()?;

    Ok(())
}

fn clean(config: &Config) -> io::Result<()> {
    info!("Removing all virtual machine data");

    let root_path = config.root_path();
    let vm_path = crate::append_to_path(RELATIVE_VM_PATH, root_path);

    if let Err(err) = fs::remove_dir_all(vm_path) {
        if let ErrorKind::NotFound = err.kind() {
            warn!("No virtual machine data found, no files where removed")
        } else {
            return Err(err);
        }
    };

    Ok(())
}
