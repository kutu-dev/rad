use std::{
    ffi::OsString,
    fs::{self, DirEntry, File, OpenOptions},
    io::{self, Write},
    path::{self, Path, PathBuf},
    vec,
};

use clap::{ArgMatches, Command, arg, builder::Str};
use constcat::concat;
use duct::cmd;
use map_self::MapSelfExt;
use thiserror::Error;
use tracing::{info, warn};

use crate::{
    config::Config,
    secrets::{self, SecretsPaths},
};

const COMPOSE_FILE_SUFFIX: &str = ".compose.yaml";
const NIXOS_MODULE_FILE_SUFFIX: &str = ".nixos.nix";

const NIXOS_MODULE_DIR_RELATIVE_PATH: &str = "nixos/_containers/";

const NIXOS_MODULE_FILE_RELATIVE_PATH: &str = concat!(
    NIXOS_MODULE_DIR_RELATIVE_PATH,
    "+mod",
    NIXOS_MODULE_FILE_SUFFIX
);

const COMPOSE2NIX_OUTPUT_RELATIVE_PATH: &str = concat!(
    NIXOS_MODULE_DIR_RELATIVE_PATH,
    "compose2nix",
    NIXOS_MODULE_FILE_SUFFIX
);

const CONTAINERS_DIR_RELATIVE_PATH: &str = "containers";

pub(crate) fn generate_files(config: &Config) -> io::Result<()> {
    info!("Generating NixOS module for Compose containers");
    let root_path = config.root_path();

    fs::create_dir_all(crate::append_to_path(
        NIXOS_MODULE_DIR_RELATIVE_PATH,
        root_path,
    ))?;

    let mut compose_paths_with_commas = String::new();
    let mut sidecar_nixos_modules = vec![];

    for entry in fs::read_dir(crate::append_to_path(
        CONTAINERS_DIR_RELATIVE_PATH,
        root_path,
    ))? {
        let entry = entry?;
        let container_name = entry.file_name().to_string_lossy().to_string();

        if !entry.file_type()?.is_dir() {
            warn!(
                file_name = ?entry.file_name(),
                "Found a file with the containers directories"
            );

            continue;
        }

        sidecar_nixos_modules.push(
            entry
                .path()
                .map_self_mut(|x| x.push(container_name.clone() + NIXOS_MODULE_FILE_SUFFIX)),
        );

        let compose_path = entry
            .path()
            .map_self_mut(|x| x.push(container_name + COMPOSE_FILE_SUFFIX))
            .to_string_lossy()
            .to_string()
            .map_self(|x| x + ",");

        compose_paths_with_commas += &compose_path;
    }

    let paths = SecretsPaths::new(config);
    secrets::encrypt(config)?;

    // The last character is always going to be a invalid trailing comma (`,`)
    compose_paths_with_commas.pop();

    cmd! {
        "compose2nix",

        "-project=rad",

        "-runtime",
        "docker",

        "--sops_file",
        paths.encrypted_data,

        "-inputs",
        compose_paths_with_commas,

        "-output",
        crate::append_to_path(COMPOSE2NIX_OUTPUT_RELATIVE_PATH, root_path)
    }
    .run()?;

    create_module_file(root_path, sidecar_nixos_modules)?;

    Ok(())
}

fn create_module_file(root_path: &Path, sidecar_nixos_modules: Vec<PathBuf>) -> io::Result<()> {
    let mut module_file = OpenOptions::new()
        .write(true)
        .create(true)
        .truncate(true)
        .open(crate::append_to_path(
            NIXOS_MODULE_FILE_RELATIVE_PATH,
            root_path,
        ))?;

    let sidecar_nixos_modules = sidecar_nixos_modules
        .iter()
        .map(|path| {
            path.strip_prefix(root_path)
                .expect("The sidecar files should always be subpaths of the root path")
                .to_string_lossy()
                .to_string()
        })
        .fold(String::new(), |acc, x| acc + "../../" + &x + "\n");

    writeln!(
        module_file,
        "
        # MACHINE GENERATE FILE, DO NOT EDIT!
        #
        # Generate it again running: `toolchain generate`

        {{...}}: {{
            imports = [
                ./compose2nix.nixos.nix
                {sidecar_nixos_modules}
            ];
        }}"
    )?;

    Ok(())
}
