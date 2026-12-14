param([string]$Package)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/install-preview.ps1"
Add-Type -AssemblyName System.Windows.Forms
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class PreviewPromptTest {
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindow(string cls,string title);
 [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd,out uint pid);
 [DllImport("user32.dll")] static extern bool PostMessage(IntPtr hwnd,uint msg,IntPtr w,IntPtr l);
 public static bool Answer(int owner,int button){
    IntPtr h=FindWindow("#32770","RillFetch updates");
    uint pid;
    return h!=IntPtr.Zero && GetWindowThreadProcessId(h,out pid)!=0 && pid==owner &&
        PostMessage(h,0x111,(IntPtr)button,IntPtr.Zero);
 }
}
"@
$dir=Join-Path $env:TEMP ([guid]::NewGuid().ToString())
New-Item -ItemType Directory "$dir/updates" | Out-Null
Copy-Item "$Package/*" "$dir/updates"
$target=Join-Path $dir 'RillFetch-Latest.exe'
Set-Content $target 'old preview'
$old=(Get-FileHash $target).Hash
$key=Get-Content "$PSScriptRoot/rillfetch-public.xml" -Raw
foreach($button in 7,6) {
    $child=Start-Process powershell.exe -WindowStyle Hidden -PassThru -ArgumentList '-NoProfile -Command "Start-Sleep 5"'
    $timer=New-Object Windows.Forms.Timer
    $timer.Interval=100
    $timer.add_Tick({
        if ([PreviewPromptTest]::Answer($PID,$button)) { $timer.Stop() }
    })
    $timer.Start()
    try { $msg=Install-Preview $target 9 $key $child.Id }
    finally { $timer.Stop(); $timer.Dispose() }
    if ($button -eq 7) {
        if ($msg -or (Get-FileHash $target).Hash -ne $old) { throw 'Decline failed' }
    } elseif (!$child.HasExited -or $msg -notlike '*installed*' -or (Get-FileHash $target).Hash -ne (Get-FileHash "$dir/updates/RillFetch.exe").Hash) {
        throw 'Approval or wait failed'
    }
}
Remove-Item -LiteralPath $target,"$dir/updates/RillFetch.exe"
'Native decline, approval and process-exit checks passed.'
