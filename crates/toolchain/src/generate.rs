use std::{
    ffi::OsString,
    fs::{self, DirEntry, File, OpenOptions},
    io::{self, Write},
    path::{self, Path, PathBuf},
    vec,
};

use clap::{
    ArgMatches, Command, arg,
    builder::{OsStr, Str},
    error::Result,
};
use constcat::concat;
use duct::cmd;
use map_self::MapSelfExt;
use thiserror::Error;
use tracing::{info, warn};

use crate::{
    config::Config,
    secrets::{self, SecretsPaths},
};

const COMPOSE_FILE_NAME: &str = "compose.yaml";
const NIXOS_MODULE_FILE_SUFFIX: &str = ".nixos.nix";

const NIXOS_MODULE_DIR_RELATIVE_PATH: &str = "nixos/modules/containers/";

const NIXOS_MODULE_FILE_RELATIVE_PATH: &str = concat!(
    NIXOS_MODULE_DIR_RELATIVE_PATH,
    "+mod",
    NIXOS_MODULE_FILE_SUFFIX
);

const CONTAINERS_DIR_RELATIVE_PATH: &str = "containers";

const COMPOSE_2_NIX_OPTION_PREFIX: &str = "rad.containers";

pub(crate) fn generate_files(config: &Config) -> io::Result<()> {
    info!("Generating NixOS module for Compose containers");
    let root_path = config.root_path();
    let nixos_module_dir_path = crate::append_to_path(NIXOS_MODULE_DIR_RELATIVE_PATH, root_path);

    let compose_paths = get_compose_paths(root_path)?;

    fs::create_dir_all(nixos_module_dir_path)?;
    secrets::encrypt(config)?;

    create_module_file(&compose_paths, root_path)?;
    generate_compose_2_nix_files(&compose_paths, root_path, config)?;

    Ok(())
}

fn get_compose_paths(root_path: &Path) -> io::Result<Vec<PathBuf>> {
    let mut compose_paths = vec![];

    for entry in fs::read_dir(crate::append_to_path(
        CONTAINERS_DIR_RELATIVE_PATH,
        root_path,
    ))? {
        let entry = entry?;
        if !entry.file_type()?.is_dir() {
            warn!(
                file_name = ?entry.file_name(),
                "Found a file in the containers directories"
            );

            continue;
        }

        let compose_path = entry.path().map_self_mut(|x| x.push(COMPOSE_FILE_NAME));
        compose_paths.push(compose_path);
    }

    Ok(compose_paths)
}

fn create_module_file(compose_paths: &[PathBuf], root_path: &Path) -> io::Result<()> {
    let mut module_file = OpenOptions::new()
        .write(true)
        .create(true)
        .truncate(true)
        .open(crate::append_to_path(
            NIXOS_MODULE_FILE_RELATIVE_PATH,
            root_path,
        ))?;

    let containers_modules_paths = compose_paths
        .iter()
        .filter_map(|path| path.parent()?.file_name())
        .map(|name| name.to_string_lossy().to_string())
        .fold(String::new(), |acc, x| {
            acc + "./" + &x + NIXOS_MODULE_FILE_SUFFIX + "\n"
        });

    writeln!(
        module_file,
        "
        # MACHINE GENERATE FILE, DO NOT EDIT!
        #
        # Regenerate it by running: `toolchain generate`

        {{...}}: {{
            imports = [
                {containers_modules_paths}
            ];
        }}"
    )?;

    Ok(())
}

fn generate_compose_2_nix_files(
    compose_paths: &[PathBuf],
    root_path: &Path,
    config: &Config,
) -> io::Result<()> {
    let paths = SecretsPaths::new(config);

    for compose_path in compose_paths {
        let container_name = compose_path
            .parent()
            .expect("The compose files should always be inside a directory")
            .file_name()
            .expect("The path should exist")
            .to_string_lossy()
            .to_string();

        let nixos_module_path = crate::append_to_path(NIXOS_MODULE_DIR_RELATIVE_PATH, root_path)
            .map_self_mut(|x| x.push(container_name.clone() + NIXOS_MODULE_FILE_SUFFIX));

        cmd! {
            "compose2nix",

            "-project",
            &container_name,

            "-runtime",
            "docker",

            "--sops_file",
            &paths.encrypted_data,

            "-enable_option=true",
            "-option_prefix",
            COMPOSE_2_NIX_OPTION_PREFIX,

            "-use_upheld_by=true",
            "-warnings_as_errors=true",

            "-write_nix_setup=false",

            "-inputs",
            compose_path,

            "-output",
            nixos_module_path
        }
        .run()?;
    }

    Ok(())
}
