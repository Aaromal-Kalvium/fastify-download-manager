# Original RillFetch fork icon. GPL-3.0-or-later. Run from the repository root.
Add-Type -AssemblyName System.Drawing
$base = 'crates/app/assets/icons/app'
$sizes = 16,20,24,32,48,64,128,256
$frames = @()
foreach ($size in $sizes) {
    $bitmap = [Drawing.Bitmap]::new($size,$size)
    $g = [Drawing.Graphics]::FromImage($bitmap)
    $g.SmoothingMode = 'AntiAlias'
    $g.ScaleTransform($size/64.0,$size/64.0)
    $tile = [Drawing.Drawing2D.GraphicsPath]::new()
    $tile.AddArc(0,0,28,28,180,90)
    $tile.AddArc(36,0,28,28,270,90)
    $tile.AddArc(36,36,28,28,0,90)
    $tile.AddArc(0,36,28,28,90,90)
    $tile.CloseFigure()
    $ink = [Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#18181B'))
    $blue = [Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#719AFF'))
    $g.FillPath($ink,$tile)
    $g.FillPolygon([Drawing.Brushes]::White,[Drawing.Point[]]@('14,14','34,14','34,31','27,38','27,21','14,21'))
    $g.FillPolygon($blue,[Drawing.Point[]]@('39,14','46,14','46,31','53,31','42,43','31,31','39,31'))
    $g.FillRectangle($blue,13,46,38,5)
    $g.FillRectangle([Drawing.Brushes]::White,13,26,10,5)
    $output = "$base/mdm-$size.png"
    $bitmap.Save($output,[Drawing.Imaging.ImageFormat]::Png)
    if ($size -in 16,32,48,128) { Copy-Item $output "extension/icons/icon-$size.png" -Force }
    $frames += ,([IO.File]::ReadAllBytes($output))
    $g.Dispose(); $bitmap.Dispose(); $tile.Dispose(); $ink.Dispose(); $blue.Dispose()
}
$writer=[IO.BinaryWriter]::new([IO.File]::Create("$base/mdm.ico"))
try {
    $writer.Write([uint16]0);$writer.Write([uint16]1);$writer.Write([uint16]$sizes.Count)
    $offset=6+16*$sizes.Count
    for($i=0;$i -lt $sizes.Count;$i++){
        $writer.Write([byte]($sizes[$i]%256));$writer.Write([byte]($sizes[$i]%256))
        $writer.Write([uint16]0);$writer.Write([uint16]1);$writer.Write([uint16]32)
        $writer.Write([int]$frames[$i].Length);$writer.Write([int]$offset);$offset+=$frames[$i].Length
    }
    foreach($frame in $frames){$writer.Write([byte[]]$frame)}
} finally {$writer.Dispose()}
