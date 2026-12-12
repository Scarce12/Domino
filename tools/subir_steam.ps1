# Sube un build a Steam con SteamPipe. Arma solo los archivos .vdf a partir de store\steam\ids.txt.
#
#   powershell -ExecutionPolicy Bypass -File tools\subir_steam.ps1 -Usuario tu_cuenta            (juego)
#   powershell -ExecutionPolicy Bypass -File tools\subir_steam.ps1 -Usuario tu_cuenta -Demo      (demo)
#   ... -SoloArmar   genera los .vdf y revisa todo, sin conectarse a Steam
#
# La clave y el codigo de Steam Guard los pide steamcmd en esta misma ventana: no se guardan aca.
# El build queda subido pero NO publicado: se activa a mano en Steamworks (SteamPipe > Builds).
param([string]$Usuario = '', [switch]$Demo, [switch]$SoloArmar, [string]$Ids = '')
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot
if (-not $Ids) { $Ids = "$raiz\store\steam\ids.txt" }
$c = @{}
Get-Content $Ids | Where-Object { $_ -match '^\s*([A-Z_]+)\s*=\s*(.*?)\s*$' } | ForEach-Object { $null = $_ -match '^\s*([A-Z_]+)\s*=\s*(.*?)\s*$'; $c[$Matches[1]] = $Matches[2] }

if ($Demo) { $app = $c.DEMO_APP_ID; $depot = $c.DEMO_DEPOT_ID; $carpeta = "$raiz\build\windows_demo"; $exe = 'Dominoom_Demo.exe' }
else { $app = $c.APP_ID; $depot = $c.DEPOT_ID; $carpeta = "$raiz\build\windows"; $exe = 'Dominoom.exe' }

if ($app -notmatch '^\d+$' -or $depot -notmatch '^\d+$') { throw "Faltan los numeros de app/depot en $Ids" }
if (-not (Test-Path "$carpeta\$exe")) { throw "No esta $carpeta\$exe. Corre antes tools\exportar.bat" }

$version = (Select-String -Path "$raiz\project.godot" -Pattern '^config/version="(.+)"').Matches[0].Groups[1].Value
$fecha = (Get-Item "$carpeta\$exe").LastWriteTime.ToString('yyyy-MM-dd HH:mm')
$salida = "$raiz\build\steam"
New-Item -ItemType Directory -Force "$salida\log" | Out-Null
$vdf = "$salida\app_$app.vdf"
$texto = @"
"AppBuild"
{
	"AppID" "$app"
	"Desc" "Dominoom $version ($fecha)"
	"ContentRoot" "$carpeta"
	"BuildOutput" "$salida\log"
	"Depots"
	{
		"$depot"
		{
			"FileMapping"
			{
				"LocalPath" "$exe"
				"DepotPath" "."
				"recursive" "0"
			}
		}
	}
}
"@
# Sin BOM: steamcmd no siempre lo entiende
[IO.File]::WriteAllText($vdf, $texto, (New-Object Text.UTF8Encoding $false))
Write-Output "Armado: $vdf  ($exe, $version, exportado el $fecha)"
if ($SoloArmar) { return }

$steamcmd = Join-Path $c.SDK 'tools\ContentBuilder\builder\steamcmd.exe'
if (-not (Test-Path $steamcmd)) { throw "No encuentro $steamcmd. Revisa la linea SDK= de $Ids" }
if (-not $Usuario) { throw 'Falta -Usuario (tu cuenta de Steamworks)' }
& $steamcmd +login $Usuario +run_app_build $vdf +quit
if ($LASTEXITCODE -ne 0) { throw "steamcmd termino con error $LASTEXITCODE. Mira $salida\log" }
Write-Output "Subido. Ahora activalo en https://partner.steamgames.com/apps/builds/$app"
