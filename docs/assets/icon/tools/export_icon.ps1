# Renders the icon sources to the PNGs that flutter_launcher_icons reads.
# Needs Google Chrome and ImageMagick. Run from anywhere: pwsh docs/assets/icon/tools/export_icon.ps1

$ErrorActionPreference = 'Stop'
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$iconDir = Split-Path $PSScriptRoot
$source = Join-Path $iconDir 'source'
$export = Join-Path $iconDir 'export'
New-Item -ItemType Directory -Force $export | Out-Null

# Renders one SVG to a PNG with headless Chrome, which draws SVG exactly like the browser preview.
function Export-Svg($svg, $png, $scale) {
    $url = 'file:///' + ((Resolve-Path $svg).Path -replace '\\', '/')
    & $chrome --headless --disable-gpu --hide-scrollbars --default-background-color=00000000 `
        --force-device-scale-factor=$scale --window-size=1024,1024 --screenshot="$png" $url 2>$null | Out-Null
    # Chrome returns before the file is flushed, so wait for it.
    for ($i = 0; $i -lt 50 -and -not (Test-Path $png); $i++) { Start-Sleep -Milliseconds 200 }
}

# Adaptive icon foreground: the whole 108 dp layer on a transparent background.
Export-Svg (Join-Path $source 'foreground.svg') (Join-Path $export 'foreground.png') 1

# Legacy and web icon: the central 72 dp that launchers show, rendered larger so the crop stays sharp.
$big = Join-Path $export 'icon-108dp.png'
Export-Svg (Join-Path $source 'icon.svg') $big 1.5
magick $big -gravity center -crop 1024x1024+0+0 +repage -alpha off (Join-Path $export 'icon.png')
Remove-Item $big

Get-ChildItem $export -Filter *.png | ForEach-Object { "$($_.Name): $(magick identify -format '%wx%h %[channels]' $_.FullName)" }
