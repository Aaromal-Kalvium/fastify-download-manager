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
        text.strip_prefix("Fastify-Windows-x64 ")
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
try { $msg = Install-Preview $env:FASTIFY_TARGET $env:FASTIFY_VERSION $env:FASTIFY_PUBLIC $env:FASTIFY_PID }
catch { $msg = $_.Exception.Message }
if ($msg) { [Windows.Forms.MessageBox]::Show($msg,'Fastify updates') | Out-Null }
"#
    );
    let bytes: Vec<u8> = script.encode_utf16().flat_map(u16::to_le_bytes).collect();
    let shell = std::path::PathBuf::from(std::env::var_os("SystemRoot").unwrap_or_default())
        .join(r"System32\WindowsPowerShell\v1.0\powershell.exe");
    std::process::Command::new(shell)
        .args(["-NoProfile", "-STA", "-EncodedCommand"])
        .arg(base64::engine::general_purpose::STANDARD.encode(bytes))
        .env("FASTIFY_TARGET", std::env::current_exe()?)
        .env("FASTIFY_VERSION", VERSION.trim())
        .env("FASTIFY_PID", std::process::id().to_string())
        .env(
            "FASTIFY_PUBLIC",
            include_str!("../../../tools/fastify-public.xml"),
        )
        .creation_flags(0x08000000)
        .spawn()?;
    Ok(())
}
