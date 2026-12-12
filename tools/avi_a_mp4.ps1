# Convierte el AVI que graba Godot a MP4 (H.264 + AAC, 1080p), que es lo que pide Steam para el trailer.
# Usa el conversor que ya trae Windows: no hace falta instalar ffmpeg.
# Uso: powershell -ExecutionPolicy Bypass -File tools\avi_a_mp4.ps1 entrada.avi salida.mp4
param([Parameter(Mandatory)][string]$Entrada, [Parameter(Mandatory)][string]$Salida, [int]$Mbps = 16)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[void][Windows.Storage.StorageFile, Windows.Storage, ContentType = WindowsRuntime]
[void][Windows.Media.Transcoding.MediaTranscoder, Windows.Media.Transcoding, ContentType = WindowsRuntime]
[void][Windows.Media.MediaProperties.MediaEncodingProfile, Windows.Media.MediaProperties, ContentType = WindowsRuntime]
$ext = [System.WindowsRuntimeSystemExtensions].GetMethods()
$op = $ext | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
$prog = $ext | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncActionWithProgress`1' } | Select-Object -First 1
function Wait-Op($o, [Type]$t) { $k = $op.MakeGenericMethod($t).Invoke($null, @($o)); $k.Wait(); $k.Result }

$Entrada = (Resolve-Path $Entrada).Path
$Salida = [IO.Path]::GetFullPath([IO.Path]::Combine((Get-Location).Path, $Salida))
if (-not (Test-Path $Salida)) { New-Item -ItemType File $Salida | Out-Null }
$src = Wait-Op ([Windows.Storage.StorageFile]::GetFileFromPathAsync($Entrada)) ([Windows.Storage.StorageFile])
$dst = Wait-Op ([Windows.Storage.StorageFile]::GetFileFromPathAsync($Salida)) ([Windows.Storage.StorageFile])
$perfil = [Windows.Media.MediaProperties.MediaEncodingProfile]::CreateMp4([Windows.Media.MediaProperties.VideoEncodingQuality]::HD1080p)
$perfil.Video.Bitrate = $Mbps * 1000000
$perfil.Video.FrameRate.Numerator = 30
$perfil.Video.FrameRate.Denominator = 1
$perfil.Audio = [Windows.Media.MediaProperties.AudioEncodingProperties]::CreateAac(48000, 2, 192000)
$tr = New-Object Windows.Media.Transcoding.MediaTranscoder
$prep = Wait-Op ($tr.PrepareFileTranscodeAsync($src, $dst, $perfil)) ([Windows.Media.Transcoding.PrepareTranscodeResult])
if (-not $prep.CanTranscode) { throw "Windows no puede convertir este video: $($prep.FailureReason)" }
$t = $prog.MakeGenericMethod([double]).Invoke($null, @($prep.TranscodeAsync()))
$t.Wait()
Write-Output ("listo: {0} ({1:N1} MB)" -f $Salida, ((Get-Item $Salida).Length / 1MB))
