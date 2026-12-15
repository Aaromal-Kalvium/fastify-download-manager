//! Bridge only the API minidump-unwind 0.27 uses. Remove with the workspace
//! patch when a released symbol reader supports the fixed zstd decoder.
//! Resolve interned handles against their own map before its lock is released.
use std::path::Path;
pub use upstream::{LookupAddress, SymbolManagerConfig};

pub struct SymbolManager(upstream::SymbolManager);
pub struct SymbolMap(upstream::SymbolMap);

impl SymbolManager {
    pub fn with_config(config: SymbolManagerConfig) -> Self {
        Self(upstream::SymbolManager::with_config(config))
    }

    pub async fn load_symbol_map_for_binary_at_path(
        &self,
        path: &Path,
        arch: Option<upstream::MultiArchDisambiguator>,
    ) -> Result<SymbolMap, upstream::Error> {
        self.0
            .load_symbol_map_for_binary_at_path(path, arch)
            .await
            .map(SymbolMap)
    }
}

pub struct AddressInfo {
    pub symbol: Symbol,
    pub frames: Option<Vec<Frame>>,
}

pub struct Symbol {
    pub name: String,
    pub address: u32,
}

pub struct Frame {
    pub function: Option<String>,
    pub file_path: Option<SourcePath>,
    pub line_number: Option<u32>,
}

pub struct SourcePath(String);

impl SourcePath {
    pub fn raw_path(&self) -> &str {
        &self.0
    }
}

impl SymbolMap {
    pub async fn lookup(&self, address: LookupAddress) -> Option<AddressInfo> {
        let map = &self.0;
        let info = map.lookup(address).await?;
        let symbol = Symbol {
            name: map.resolve_symbol_name(info.symbol.name).into_owned(),
            address: info.symbol.address,
        };
        let frames = info.frames.map(|frames| {
            frames
                .into_iter()
                .map(|f| Frame {
                    function: f
                        .function
                        .map(|h| map.resolve_function_name(h).into_owned()),
                    file_path: f
                        .file_path
                        .map(|h| SourcePath(map.resolve_source_file_path(h).raw_path().to_owned())),
                    line_number: f.line_number,
                })
                .collect()
        });
        Some(AddressInfo { symbol, frames })
    }
}
