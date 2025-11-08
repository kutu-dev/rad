use std::{
    env, fs, io,
    path::{Path, PathBuf},
};

use map_self::MapSelfExt;
use serde::Deserialize;
use thiserror::Error;
use tracing::error;

const CONFIG_FILENAME: &str = "toolchain.toml";

#[derive(Deserialize, Debug)]
pub(crate) struct Ovmf {
    pub(crate) code_path: PathBuf,
    pub(crate) vars_path: PathBuf,
}

#[derive(Deserialize, Debug)]
pub(crate) struct Vm {
    pub(crate) ovmf: Ovmf,
}

#[derive(Deserialize, Debug)]
pub(crate) struct Machine {
    pub(crate) name: String,
    pub(crate) dangerous: bool,

    pub(crate) host: String,
    pub(crate) port: u16,
}

#[derive(Deserialize, Debug)]
pub(crate) struct Config {
    #[serde(skip)]
    pub(crate) loaded_from_path: PathBuf,

    pub(crate) vm: Vm,
    pub(crate) machines: Vec<Machine>,
}

#[derive(Error, Debug)]
pub(crate) enum ConfigError {
    #[error("Unable to find the config file, are you inside the repository directory?")]
    ConfigFileNotFound(),

    #[error("Unable to parse the TOML config file, invalid data: {0}")]
    InvalidToml(#[from] toml::de::Error),

    #[error("IO error: {0}")]
    IoError(#[from] io::Error),
}

impl Config {
    pub(crate) fn try_new() -> Result<Self, ConfigError> {
        let from_path = env::current_dir()?.map_self(Self::find_config_file_path)?;

        from_path
            .clone()
            .map_self(fs::read_to_string)?
            .map_self(|x| toml::from_str::<Self>(&x))?
            .map_self_mut(|x| x.loaded_from_path = from_path)
            .map_self(Ok)
    }

    pub(crate) fn find_config_file_path(dir_path: PathBuf) -> Result<PathBuf, ConfigError> {
        for entry in fs::read_dir(&dir_path)? {
            let entry = entry?;

            if !entry.file_type()?.is_file() {
                continue;
            }

            if entry.file_name() == CONFIG_FILENAME {
                return Ok(entry.path());
            }
        }

        let parent_dir_path = match dir_path.parent() {
            Some(path) => path,
            None => return Err(ConfigError::ConfigFileNotFound()),
        };

        Self::find_config_file_path(parent_dir_path.to_path_buf())
    }

    pub(crate) fn root_path(&self) -> &Path {
        self.loaded_from_path
            .parent()
            .expect("The config file is always inside a directory")
    }

    pub(crate) fn get_machine_by_name(&self, name: &str) -> Option<&Machine> {
        self.machines.iter().find(|x| x.name == *name)
    }
}
