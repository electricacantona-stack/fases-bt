<#
  Servicio local del agente · Fases y salidas BT · v1.1.0

  Deja que la aplicación web (GitHub Pages) use el agente de descarga de ESTE PC:
    - actualizar las descargas del FTP al momento,
    - abrir la carpeta de descargas en el Explorador,
    - leer los archivos descargados de cada concentrador sin elegir la carpeta a mano.

  Solo escucha en http://localhost (nadie de fuera del PC puede conectarse) y solo atiende peticiones
  que traen la clave de vinculación (clave_servicio.txt) desde un origen permitido.

  Uso:
    iniciar_servicio_local.bat                         arranca el servicio (deja la ventana abierta)
    powershell -File .\servicio_local.ps1 -Instalar    lo arranca solo al iniciar sesión en Windows
    powershell -File .\servicio_local.ps1 -Desinstalar
#>
param(
  [int]$Puerto = 8770,
  [switch]$Instalar,
  [switch]$Desinstalar
)
$ErrorActionPreference = 'Stop'
$VersionServicio = '1.1.0'
$Aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$Config = Join-Path $Aqui 'ftp_config.json'
$Script = Join-Path $Aqui 'descarga_ftp.ps1'
$ClaveFile = Join-Path $Aqui 'clave_servicio.txt'
$Tarea = 'Fases BT - servicio local del agente'

if ($Desinstalar) {
  Unregister-ScheduledTask -TaskName $Tarea -Confirm:$false -ErrorAction SilentlyContinue
  Write-Host 'Arranque automático quitado.'; exit 0
}
if ($Instalar) {
  $a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$($MyInvocation.MyCommand.Path)`"" -WorkingDirectory $Aqui
  $t = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
  $s = New-ScheduledTaskSettingsSet -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Seconds 0)
  Register-ScheduledTask -TaskName $Tarea -Action $a -Trigger $t -Settings $s -Description 'Servicio local para la aplicación Fases y salidas BT' -Force | Out-Null
  Start-ScheduledTask -TaskName $Tarea
  Write-Host "Instalado: arrancará solo al iniciar sesión. Ya está en marcha en http://localhost:$Puerto"; exit 0
}

# ---------- Configuración ----------
if (-not (Test-Path $Config)) { throw "No encuentro $Config" }
$cfg = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json
$Root = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($(if ($cfg.carpeta_local) { $cfg.carpeta_local } else { 'C:\FasesBT\datos' })))
$Origenes = @('https://electricacantona-stack.github.io', 'null')
if ($cfg.origenes_permitidos) { $Origenes = @($cfg.origenes_permitidos) }

# Clave de vinculación: se crea la primera vez y se copia al portapapeles
if (-not (Test-Path $ClaveFile)) {
  $b = New-Object byte[] 18; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
  $k = ([Convert]::ToBase64String($b) -replace '[+/=]', 'x')
  Set-Content -Path $ClaveFile -Value $k -Encoding ASCII
}
$Clave = (Get-Content $ClaveFile -Raw).Trim()

# ---------- Tarea de descarga en segundo plano ----------
$job = @{ proc = $null; inicio = $null; fin = $null; offset = 0; codigo = $null; tipo = '' }
$logFile = Join-Path $Root '_estado\descargas.log'
function Estado-Tarea {
  $lineas = @()
  if ($job.inicio -and (Test-Path $logFile)) {
    try {
      $fs = New-Object IO.FileStream($logFile, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
      [void]$fs.Seek([Math]::Min($job.offset, $fs.Length), [IO.SeekOrigin]::Begin)
      $sr = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8); $txt = $sr.ReadToEnd(); $sr.Close(); $fs.Close()
      $lineas = @($txt -split "`r?`n" | Where-Object { $_ })
    } catch { }
  }
  $st = 'sin_iniciar'
  if ($job.proc) {
    if ($job.proc.HasExited) { if (-not $job.fin) { $job.fin = Get-Date; $job.codigo = $job.proc.ExitCode }; $st = $(if ($job.codigo -eq 0) { 'terminada' } else { 'error' }) }
    else { $st = 'en_curso' }
  }
  return @{ estado = $st; tipo = $job.tipo; inicio = $(if ($job.inicio) { $job.inicio.ToString('s') } else { '' }); fin = $(if ($job.fin) { $job.fin.ToString('s') } else { '' }); codigo = $job.codigo; lineas = $lineas }
}
function Iniciar-Descarga([string]$extra = '') {
  if ($job.proc -and -not $job.proc.HasExited) { return $false }
  New-Item -ItemType Directory -Force -Path (Join-Path $Root '_estado') | Out-Null
  $job.offset = $(if (Test-Path $logFile) { (Get-Item $logFile).Length } else { 0 })
  $job.inicio = Get-Date; $job.fin = $null; $job.codigo = $null; $job.tipo = $(if ($extra) { 'diagnostico' } else { 'descarga' })
  $job.proc = Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Script`" $extra" -WorkingDirectory $Aqui -WindowStyle Hidden -PassThru
  return $true
}
function Resumen-Ftp {
  # Datos de acceso al FTP de ftp_config.json, para revisarlos en la aplicación. Nunca la contraseña.
  try { $f = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return @{ error = "No se puede leer ftp_config.json: $($_.Exception.Message)" } }
  $clave = Join-Path $Aqui 'clave.dat'
  return @{ config = $Config; protocolo = $f.protocolo; servidor = $f.servidor; puerto = $f.puerto; usuario = $f.usuario; carpeta_remota = $f.carpeta_remota; carpeta_local = $f.carpeta_local
    ftp_activo = [bool]$f.ftp_activo; ftp_epsv = [bool]$f.ftp_epsv; aceptar_certificado = [bool]$f.aceptar_certificado; usar_proxy = [bool]$f.usar_proxy
    clave_guardada = (Test-Path $clave); clave_fecha = $(if (Test-Path $clave) { (Get-Item $clave).LastWriteTime.ToString('s') } else { '' }) }
}
function Concentradores {
  if (-not (Test-Path $Root)) { return ,@() }
  $r = @(Get-ChildItem $Root -Directory | Where-Object { $_.Name -notmatch '^_' } | ForEach-Object {
    $fs = @(Get-ChildItem $_.FullName -File -Recurse)
    @{ cnc = $_.Name; archivos = $fs.Count; ultima = $(if ($fs.Count) { ($fs | Sort-Object LastWriteTime | Select-Object -Last 1).LastWriteTime.ToString('s') } else { '' }) }
  })
  return ,$r
}
function Archivos-De($cnc) {
  # Solo nombres de carpetas que existen: evita rutas inventadas (../ etc.)
  $dirs = @(Get-ChildItem $Root -Directory | ForEach-Object { $_.Name })
  if ($dirs -notcontains $cnc) { return $null }
  $base = Join-Path $Root $cnc
  $r = @(Get-ChildItem $base -File -Recurse | Where-Object { $_.Extension -notmatch '^\.(zip|log|tmp)$' } | ForEach-Object {
    @{ nombre = $_.FullName.Substring($base.Length + 1) -replace '\\', '/'; bytes = $_.Length; fecha = $_.LastWriteTime.ToString('s') }
  })
  return ,$r
}

# ---------- HTTP ----------
$http = New-Object Net.HttpListener
$http.Prefixes.Add("http://localhost:$Puerto/")
try { $http.Start() } catch {
  Write-Host "No se pudo abrir http://localhost:$Puerto : $($_.Exception.Message)" -ForegroundColor Red
  Write-Host '- Si ya hay otra ventana del servicio abierta, usa esa.'
  Write-Host '- Si dice "Acceso denegado", ejecuta UNA vez en PowerShell como administrador:'
  Write-Host "    netsh http add urlacl url=http://localhost:$Puerto/ user=$env:USERDOMAIN\$env:USERNAME"
  Read-Host 'Pulsa Enter para salir'; exit 1
}
try { Set-Clipboard -Value $Clave } catch { }
Write-Host "Servicio local del agente v$VersionServicio en http://localhost:$Puerto" -ForegroundColor Green
Write-Host "Configuración: $Config"
Write-Host "Carpeta de datos: $Root"
Write-Host "Clave de vinculación (copiada al portapapeles): $Clave"
Write-Host 'Pégala una vez en la aplicación: 3. Cargar datos → Agente de descarga de este PC → Vincular.'
Write-Host 'Deja esta ventana abierta mientras uses la aplicación (Ctrl+C para parar).'

function Responder($ctx, [int]$code, $obj, [string]$tipo) {
  $res = $ctx.Response; $origin = $ctx.Request.Headers['Origin']
  if ($origin -and ($Origenes -contains $origin)) { $res.Headers['Access-Control-Allow-Origin'] = $origin; $res.Headers['Vary'] = 'Origin' }
  $res.Headers['Access-Control-Allow-Headers'] = 'X-Clave-Agente, Content-Type'
  $res.Headers['Access-Control-Allow-Methods'] = 'GET, POST, OPTIONS'
  $res.Headers['Access-Control-Allow-Private-Network'] = 'true'
  $res.Headers['Cache-Control'] = 'no-store'
  $res.StatusCode = $code
  if ($obj -is [byte[]]) { $bytes = $obj; $res.ContentType = $(if ($tipo) { $tipo } else { 'application/octet-stream' }) }
  elseif ($null -ne $obj) { $bytes = [Text.Encoding]::UTF8.GetBytes(($obj | ConvertTo-Json -Depth 6 -Compress)); $res.ContentType = 'application/json; charset=utf-8' }
  else { $bytes = New-Object byte[] 0 }
  $res.ContentLength64 = $bytes.Length
  if ($bytes.Length) { $res.OutputStream.Write($bytes, 0, $bytes.Length) }
  $res.OutputStream.Close()
}

while ($http.IsListening) {
  $ctx = $http.GetContext()
  try {
    $req = $ctx.Request; $ruta = $req.Url.AbsolutePath; $m = $req.HttpMethod
    # ftp_config.json se vuelve a leer en cada petición: si cambias "carpeta_local" no hace falta reiniciar
    try { $cf2 = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json; if ($cf2.carpeta_local) { $Root = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($cf2.carpeta_local)); $logFile = Join-Path $Root '_estado\descargas.log' } } catch { }
    $origin = $req.Headers['Origin']
    if ($m -eq 'OPTIONS') { Responder $ctx 204 $null; continue }
    if ($origin -and ($Origenes -notcontains $origin)) { Responder $ctx 403 @{ error = "Origen no permitido: $origin" }; continue }
    if ($req.Headers['X-Clave-Agente'] -ne $Clave) { Responder $ctx 401 @{ error = 'Falta la clave de vinculación o no es correcta.' }; continue }
    $q = $req.QueryString
    switch -regex ($ruta) {
      '^/api/info$' {
        $est = $null; $ef = Join-Path $Root '_estado\estado.json'
        if (Test-Path $ef) { try { $est = Get-Content $ef -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }
        $va = ''; try { $va = ((Select-String -Path $Script -Pattern "VersionAgente = '([\d.]+)'" | Select-Object -First 1).Matches[0].Groups[1].Value) } catch { }
        Responder $ctx 200 @{ version_servicio = $VersionServicio; version_agente = $va; carpeta = $Root; equipo = $env:COMPUTERNAME; usuario_windows = $env:USERNAME; ftp = (Resumen-Ftp); concentradores = (Concentradores); estado = $est; tarea = (Estado-Tarea) }
        break
      }
      '^/api/descargar$' { if ($m -ne 'POST') { Responder $ctx 405 @{ error = 'Usa POST' }; break }; $ok = Iniciar-Descarga; Responder $ctx 200 @{ iniciada = $ok; tarea = (Estado-Tarea) }; break }
      '^/api/diagnostico$' {
        if ($m -eq 'POST') { $ok = Iniciar-Descarga '-Diagnostico'; Responder $ctx 200 @{ iniciada = $ok; tarea = (Estado-Tarea) }; break }
        $df = Join-Path $Root '_estado\diagnostico.json'
        if (-not (Test-Path $df)) { Responder $ctx 404 @{ error = 'Todavía no hay diagnóstico' }; break }
        Responder $ctx 200 (Get-Content $df -Raw -Encoding UTF8 | ConvertFrom-Json); break
      }
      '^/api/tarea$' { Responder $ctx 200 (Estado-Tarea); break }
      '^/api/abrir$' {
        if ($m -ne 'POST') { Responder $ctx 405 @{ error = 'Usa POST' }; break }
        $dest = $Root; $c = $q['cnc']
        if ($c) { if (@(Get-ChildItem $Root -Directory | ForEach-Object { $_.Name }) -contains $c) { $dest = Join-Path $Root $c } else { Responder $ctx 404 @{ error = 'No existe esa carpeta' }; break } }
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        Start-Process explorer.exe -ArgumentList "`"$dest`""
        Responder $ctx 200 @{ abierta = $dest }; break
      }
      '^/api/archivos$' { $l = Archivos-De $q['cnc']; if ($null -eq $l) { Responder $ctx 404 @{ error = 'No existe ese concentrador en la carpeta' } } else { $com = Archivos-De '_comunes'; Responder $ctx 200 @{ cnc = $q['cnc']; archivos = $l; comunes = $(if ($com) { $com } else { @() }) } }; break }
      '^/api/archivo$' {
        $c = $q['cnc']; $n = $q['nombre']; $l = Archivos-De $c
        if ($null -eq $l -or -not ($l | Where-Object { $_.nombre -eq $n })) { Responder $ctx 404 @{ error = 'Archivo no encontrado' }; break }
        Responder $ctx 200 ([IO.File]::ReadAllBytes((Join-Path (Join-Path $Root $c) ($n -replace '/', '\')))) 'application/octet-stream'; break
      }
      default { Responder $ctx 404 @{ error = 'No encontrado' } }
    }
  } catch {
    try { Responder $ctx 500 @{ error = $_.Exception.Message } } catch { }
  }
}
