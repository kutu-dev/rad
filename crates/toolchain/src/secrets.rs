use std::{
    env, fs,
    io::{self, Write},
    path::{Path, PathBuf},
};

use clap::{ArgMatches, Command};
use duct::cmd;
use map_self::MapSelfExt;
use serde::de;
use ssh_to_age::convert;
use thiserror::Error;
use tracing::info;

use crate::config::{self, Config};

const RELATIVE_PUBLIC_SSH_KEY_PATH: &str = "secrets/keys.ssh.pub";
const HOME_PRIVATE_SSH_KEY_PATH: &str = ".ssh/id_ed25519";

const RELATIVE_AGE_PUBLIC_KEY_PATH: &str = "secrets/key.age.pub";
const RELATIVE_AGE_PRIVATE_KEY_PATH: &str = "secrets/key.age.priv";

const RELATIVE_DECRYPTED_DATA_PATH: &str = "secrets/data.dec.yaml";
const RELATIVE_ENCRYPTED_DATA_PATH: &str = "secrets/data.enc.yaml";

pub(crate) fn get_subcommand() -> Command {
    let encrypt = Command::new("encrypt").about("Encrypt the data file");
    let decrypt = Command::new("decrypt").about("Decrypt the data file");
    let generate = Command::new("generate").about("Generate the public-private `age` key pair");

    Command::new("secrets")
        .about("Handle the repository stored secret data")
        .arg_required_else_help(true)
        .subcommand(encrypt)
        .subcommand(decrypt)
        .subcommand(generate)
}

pub(crate) fn dispatch_command(matches: &ArgMatches, config: &Config) -> io::Result<()> {
    if matches.subcommand_matches("encrypt").is_some() {
        encrypt(config)?
    }

    if matches.subcommand_matches("decrypt").is_some() {
        decrypt(config)?
    }

    if matches.subcommand_matches("generate").is_some() {
        generate(config)?
    }

    Ok(())
}

pub(crate) struct SecretsPaths {
    pub(crate) public_ssh_keys: PathBuf,
    pub(crate) private_ssh_key: PathBuf,

    pub(crate) public_age_key: PathBuf,
    pub(crate) private_age_key: PathBuf,

    pub(crate) encrypted_data: PathBuf,
    pub(crate) decrypted_data: PathBuf,
}

impl SecretsPaths {
    pub fn new(config: &Config) -> Self {
        let root_path = config.root_path();
        let home_path = env::home_dir().expect("No HOME directory available");

        let public_ssh_keys = crate::append_to_path(RELATIVE_PUBLIC_SSH_KEY_PATH, root_path);
        let private_ssh_key = crate::append_to_path(HOME_PRIVATE_SSH_KEY_PATH, &home_path);

        let public_age_key = crate::append_to_path(RELATIVE_AGE_PUBLIC_KEY_PATH, root_path);
        let private_age_key = crate::append_to_path(RELATIVE_AGE_PRIVATE_KEY_PATH, root_path);

        let encrypted_data = crate::append_to_path(RELATIVE_ENCRYPTED_DATA_PATH, root_path);
        let decrypted_data = crate::append_to_path(RELATIVE_DECRYPTED_DATA_PATH, root_path);

        Self {
            public_ssh_keys,
            private_ssh_key,
            public_age_key,
            private_age_key,
            encrypted_data,
            decrypted_data,
        }
    }
}

pub(crate) fn encrypt(config: &Config) -> io::Result<()> {
    let paths = SecretsPaths::new(config);

    let age_public_key = fs::read_to_string(paths.public_age_key)?;

    if paths.encrypted_data.is_file() {
        info!("Data already encrypted, skipping SOPS invokation");
        return Ok(());
    }

    cmd! {
        "sops",
        "encrypt",
        "--age",
        age_public_key,
        "--output",
        paths.encrypted_data,
        &paths.decrypted_data
    }
    .run()?;

    fs::remove_file(paths.decrypted_data)?;

    Ok(())
}

pub(crate) fn decrypt(config: &Config) -> io::Result<()> {
    let paths = SecretsPaths::new(config);

    if paths.decrypted_data.is_file() {
        info!("Data already decrypted, skipping SOPS invokation");
        return Ok(());
    }

    cmd! {
        "sops",
        "decrypt",
        "--output",
        paths.decrypted_data,
        &paths.encrypted_data
    }
    .env("SOPS_AGE_KEY_FILE", paths.private_age_key)
    .run()?;

    fs::remove_file(paths.encrypted_data)?;

    Ok(())
}

fn generate(config: &Config) -> io::Result<()> {
    let paths = SecretsPaths::new(config);

    info!("Please provide the SSH private passphrase: ");
    let passphrase = rpassword::prompt_password("  SSH Passphrase: ")?;
    let passphrase = passphrase.trim_end_matches("\n");

    info!("Converting SSH to AGE keys...");
    cmd! {
        "ssh-to-age",
        "-i",
        paths.public_ssh_keys,
        "-o",
        paths.public_age_key
    }
    .run()?;

    cmd! {
        "ssh-to-age",
        "-i",
        paths.private_ssh_key,
        "-o",
        paths.private_age_key,
        "-private-key"
    }
    .env("SSH_TO_AGE_PASSPHRASE", passphrase)
    .run()?;

    info!("SSH to AGE conversion finished");

    Ok(())
}
