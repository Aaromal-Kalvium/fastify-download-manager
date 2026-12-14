pub(crate) const VERSION: &str = include_str!("../../../tools/preview-version.txt");

pub(super) fn pending() -> bool {
    static FOUND: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *FOUND.get_or_init(|| {
        use std::io::Read;
        let Ok(exe) = std::env::current_exe() else {
            return false;
        };
        let Ok(file) = std::fs::File::open(exe.with_file_name("updates").join("release.txt"))
        else {
            return false;
        };
        let mut text = String::new();
        if file.take(2048).read_to_string(&mut text).is_err() {
            return false;
        }
        text.strip_prefix("RillFetch-Windows-x64 ")
            .and_then(|s| s.split_once(' '))
            .and_then(|(v, _)| v.parse::<u32>().ok())
            .is_some_and(|v| v > VERSION.trim().parse().unwrap())
    })
}

#[cfg(windows)]
pub(super) fn check() -> std::io::Result<()> {
    use base64::Engine;
    use std::os::windows::process::CommandExt;
    let script = concat!(
        include_str!("../../../tools/install-preview.ps1"),
        r#"
Add-Type -AssemblyName System.Windows.Forms
try { $msg = Install-Preview $env:RILLFETCH_TARGET $env:RILLFETCH_VERSION $env:RILLFETCH_PUBLIC $env:RILLFETCH_PID }
catch { $msg = $_.Exception.Message }
if ($msg) { [Windows.Forms.MessageBox]::Show($msg,'RillFetch updates') | Out-Null }
"#
    );
    let bytes: Vec<u8> = script.encode_utf16().flat_map(u16::to_le_bytes).collect();
    let shell = std::path::PathBuf::from(std::env::var_os("SystemRoot").unwrap_or_default())
        .join(r"System32\WindowsPowerShell\v1.0\powershell.exe");
    std::process::Command::new(shell)
        .args(["-NoProfile", "-STA", "-EncodedCommand"])
        .arg(base64::engine::general_purpose::STANDARD.encode(bytes))
        .env("RILLFETCH_TARGET", std::env::current_exe()?)
        .env("RILLFETCH_VERSION", VERSION.trim())
        .env("RILLFETCH_PID", std::process::id().to_string())
        .env(
            "RILLFETCH_PUBLIC",
            include_str!("../../../tools/rillfetch-public.xml"),
        )
        .creation_flags(0x08000000)
        .spawn()?;
    Ok(())
}
