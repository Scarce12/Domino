# Regenera las imagenes, las capturas (1920x1080) y el trailer de la tienda, en espanol y en ingles.
# Uso: powershell -ExecutionPolicy Bypass -File tools\media_tienda.ps1 [-Solo arte|capturas|trailer]
param([ValidateSet('todo', 'arte', 'capturas', 'trailer')][string]$Solo = 'todo')
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot
$godot = 'E:\tools\godot\Godot_v4.7.2-stable_win64_console.exe'
$tmp = Join-Path $env:TEMP ('dominoom_media_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $tmp, "$raiz\store\capturas", "$raiz\store\trailer" | Out-Null
$appdata = $env:APPDATA
try {
    if ($Solo -in 'todo', 'arte') { & $godot --path $raiz --script res://tools/store_art.gd -- "$raiz\store" | Select-String 'arte:' }
    # Perfil aparte (no toca tu partida) y ventana sin borde de 1920x1080
    $env:APPDATA = $tmp
    Set-Content "$raiz\override.cfg" "[display]`nwindow/size/window_width_override=1920`nwindow/size/window_height_override=1080`nwindow/size/borderless=true"
    foreach ($l in 'es', 'en') {
        if ($Solo -in 'todo', 'capturas') {
            & $godot --path $raiz --position '0,0' --script res://tools/media_tienda.gd -- capturas $l "$raiz\store\capturas" | Select-String 'captura:|SCRIPT ERROR'
        }
        if ($Solo -in 'todo', 'trailer') {
            & $godot --path $raiz --position '0,0' --fixed-fps 30 --write-movie "$tmp\$l.avi" --script res://tools/media_tienda.gd -- trailer $l $tmp | Select-String 'trailer|frames at|SCRIPT ERROR'
            & "$PSScriptRoot\avi_a_mp4.ps1" "$tmp\$l.avi" "$raiz\store\trailer\trailer_$l.mp4"
        }
    }
}
finally {
    $env:APPDATA = $appdata
    Remove-Item "$raiz\override.cfg" -ErrorAction SilentlyContinue
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
