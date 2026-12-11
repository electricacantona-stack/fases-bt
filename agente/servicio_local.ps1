<#
  Servicio local del agente · Fases y salidas BT · v1.2.2

  Deja que la aplicación web (GitHub Pages) use el agente de descarga de ESTE PC:
    - actualizar las descargas de los FTP al momento,
    - configurar los FTP de cada distribuidora y guardar sus contraseñas (cifradas, solo en este PC),
    - abrir la carpeta de descargas en el Explorador,
    - leer los archivos descargados de cada concentrador sin elegir la carpeta a mano.

  Solo escucha en http://localhost (nadie de fuera del PC puede conectarse) y solo atiende peticiones
  que traen la clave de vinculación (clave_servicio.txt) desde un origen permitido.

  Uso:
    instalar_acceso.bat                                UNA vez: acceso directo «Fases y salidas BT» en el escritorio
                                                       y arranque del servicio desde la aplicación (fasesbt://)
    abrir_fases_bt.bat (o el acceso directo)           arranca el servicio en segundo plano y abre la aplicación;
                                                       el servicio se cierra solo al cerrar la aplicación
    iniciar_servicio_local.bat                         arranca el servicio en una ventana (para ver qué hace)
    powershell -File .\servicio_local.ps1 -Instalar    lo arranca solo al iniciar sesión en Windows (no se cierra)
    powershell -File .\servicio_local.ps1 -Desinstalar
#>
param(
  [int]$Puerto = 8770,
  [switch]$Instalar,
  [switch]$Desinstalar,
  [switch]$ConLaApp,
  [switch]$Abrir,
  [switch]$CrearAcceso,
  [switch]$QuitarAcceso
)
$ErrorActionPreference = 'Stop'
$VersionServicio = '1.2.2'
$Aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$Yo = $MyInvocation.MyCommand.Path
$Config = Join-Path $Aqui 'ftp_config.json'
$Script = Join-Path $Aqui 'descarga_ftp.ps1'
$ClaveFile = Join-Path $Aqui 'clave_servicio.txt'
$Tarea = 'Fases BT - servicio local del agente'
$ProtoKey = 'HKCU:\Software\Classes\fasesbt'
$UrlApp = 'https://electricacantona-stack.github.io/fases-bt/'
try { $u0 = (Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json).url_app; if ($u0) { $UrlApp = $u0 } } catch { }

# En PowerShell 5.1 @($null).Count vale 1: las listas que pueden no existir se cuentan con esta función
function Elementos($x) { if ($null -eq $x) { return ,@() }; return ,@(@($x) | Where-Object { $null -ne $_ }) }
function Servicio-Activo {
  try { $r = Invoke-WebRequest -Uri "http://localhost:$Puerto/api/info" -UseBasicParsing -TimeoutSec 2; return $true }
  catch { if ($_.Exception.Response) { return $true }; return $false }   # 401 = está en marcha
}
function Arrancar-Oculto {
  Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Yo`" -ConLaApp" -WorkingDirectory $Aqui -WindowStyle Hidden | Out-Null
}
if ($Abrir) {
  # Acceso directo: arranca el servicio (si no está ya) y abre la aplicación en el navegador predeterminado
  if (-not (Servicio-Activo)) { Arrancar-Oculto }
  Start-Process $UrlApp
  exit 0
}
if ($CrearAcceso) {
  # 1) La aplicación puede arrancar el servicio con el enlace fasesbt:// (el navegador pregunta la primera vez)
  New-Item -Path "$ProtoKey\shell\open\command" -Force | Out-Null
  Set-ItemProperty -Path $ProtoKey -Name '(default)' -Value 'URL:Fases y salidas BT - servicio local'
  Set-ItemProperty -Path $ProtoKey -Name 'URL Protocol' -Value ''
  Set-ItemProperty -Path "$ProtoKey\shell\open\command" -Name '(default)' -Value "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Yo`" -ConLaApp"
  # 2) Acceso directo en el escritorio
  $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Fases y salidas BT.lnk'
  $sh = New-Object -ComObject WScript.Shell; $s = $sh.CreateShortcut($lnk)
  $s.TargetPath = 'powershell.exe'; $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Yo`" -Abrir"
  $s.WorkingDirectory = $Aqui; $s.WindowStyle = 7; $s.IconLocation = "$env:SystemRoot\System32\shell32.dll,13"; $s.Description = 'Abre Fases y salidas BT y arranca el servicio local del agente'
  $s.Save()
  Write-Host "Listo:" -ForegroundColor Green
  Write-Host "  - Acceso directo en el escritorio: $lnk"
  Write-Host '  - La aplicación podrá arrancar el servicio sola (la primera vez el navegador pregunta si abrir «Fases y salidas BT»: marca «Permitir siempre»).'
  Write-Host '  - Al cerrar la aplicación, el servicio se cierra solo en un minuto.'
  exit 0
}
if ($QuitarAcceso) {
  Remove-Item -Path $ProtoKey -Recurse -Force -ErrorAction SilentlyContinue
  Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Fases y salidas BT.lnk') -Force -ErrorAction SilentlyContinue
  Write-Host 'Acceso directo y arranque desde la aplicación quitados.'; exit 0
}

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
  $job.inicio = Get-Date; $job.fin = $null; $job.codigo = $null; $job.tipo = $(if ($extra -match 'Diagnostico') { 'diagnostico' } else { 'descarga' })
  $job.proc = Start-Process -FilePath 'powershell.exe' -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$Script`" $extra" -WorkingDirectory $Aqui -WindowStyle Hidden -PassThru
  return $true
}
# ---------- Configuración de los FTP (una entrada por distribuidora) ----------
$CamposFtp = @('id', 'nombre', 'protocolo', 'servidor', 'puerto', 'usuario', 'carpeta_remota', 'ftp_activo', 'ftp_epsv', 'aceptar_certificado', 'usar_proxy', 'subcarpetas_remotas', 'activo', 'archivo_clave')
$CamposLegado = @('protocolo', 'servidor', 'puerto', 'usuario', 'carpeta_remota', 'ftp_activo', 'ftp_epsv', 'aceptar_certificado', 'subcarpetas_remotas')
function Clave-De($f) {
  if ($f.archivo_clave) { return (Join-Path $Aqui ([IO.Path]::GetFileName([string]$f.archivo_clave))) }
  return (Join-Path $Aqui ('clave_' + ([string]$f.id -replace '[^A-Za-z0-9_-]', '_') + '.dat'))
}
function Leer-Ftps {
  $f = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json
  $l = @(); $legado = $false
  if ((Elementos $f.ftps).Count) { $l = Elementos $f.ftps }
  elseif ($f.servidor) { $legado = $true; $o = [ordered]@{ id = 'principal'; nombre = ''; archivo_clave = 'clave.dat' }; foreach ($k in $CamposLegado) { $o[$k] = $f.$k }; $l = @([pscustomobject]$o) }
  $out = @($l | ForEach-Object { $x = [ordered]@{}; foreach ($k in $CamposFtp) { $x[$k] = $_.$k }; $cl = Clave-De $_; $x.clave_guardada = (Test-Path $cl); $x.clave_fecha = $(if (Test-Path $cl) { (Get-Item $cl).LastWriteTime.ToString('s') } else { '' }); [pscustomobject]$x })
  return @{ config = $Config; carpeta_local = $f.carpeta_local; url_app = $UrlApp; legado = $legado; ftps = $out }
}
function Guardar-Ftps($b) {
  $f = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json
  $lista = @()
  foreach ($x in (Elementos $b.ftps)) {
    $id = [string]$x.id
    if ($id -notmatch '^[A-Za-z0-9_-]{1,40}$') { throw "Identificador de FTP no válido: $id" }
    $srv = ([string]$x.servidor).Trim()
    if ($srv -match '^[a-z]+://|[\s/\\]') { throw "Servidor no válido para $($x.nombre): pon solo el nombre o la IP" }
    if (@('ftp', 'ftps-explicito', 'ftps-implicito', 'sftp') -notcontains [string]$x.protocolo) { throw "Protocolo no válido para $($x.nombre)" }
    $o = [ordered]@{}
    foreach ($k in $CamposFtp) { if ($null -ne $x.$k -and $x.$k -ne '') { $o[$k] = $x.$k } }
    $o.servidor = $srv
    if ($o.archivo_clave) { $o.archivo_clave = [IO.Path]::GetFileName([string]$o.archivo_clave) }
    $lista += [pscustomobject]$o
  }
  Copy-Item $Config ($Config + '.bak') -Force
  foreach ($k in $CamposLegado) { $f.PSObject.Properties.Remove($k) }
  $f | Add-Member -NotePropertyName ftps -NotePropertyValue $lista -Force
  if ($b.carpeta_local) { $f | Add-Member -NotePropertyName carpeta_local -NotePropertyValue ([string]$b.carpeta_local) -Force }
  [IO.File]::WriteAllText($Config, ($f | ConvertTo-Json -Depth 8), (New-Object Text.UTF8Encoding($false)))
}
function Guardar-Clave($b) {
  $c = Leer-Ftps; $x = @($c.ftps | Where-Object { $_.id -eq [string]$b.ftp })
  if (-not $x.Count) { throw 'Ese FTP no está en ftp_config.json: guarda antes su configuración.' }
  if (-not [string]$b.clave) { throw 'Falta la contraseña.' }
  $ruta = Clave-De $x[0]
  ConvertTo-SecureString ([string]$b.clave) -AsPlainText -Force | ConvertFrom-SecureString | Set-Content $ruta -Encoding ASCII
  return $ruta
}
function Leer-Cuerpo($req) {
  if ($req.ContentLength64 -gt 65536) { throw 'Petición demasiado grande' }
  $sr = New-Object IO.StreamReader($req.InputStream, [Text.Encoding]::UTF8); $t = $sr.ReadToEnd(); $sr.Close()
  if ($t) { return ($t | ConvertFrom-Json) } else { return $null }
}
function Resumen-Ftp {
  # Datos de acceso al FTP de ftp_config.json, para revisarlos en la aplicación. Nunca la contraseña.
  try { $f = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return @{ error = "No se puede leer ftp_config.json: $($_.Exception.Message)" } }
  $clave = Join-Path $Aqui 'clave.dat'
  if ((Elementos $f.ftps).Count) { $p = (Elementos $f.ftps)[0]; $clave = Clave-De $p; $f = [pscustomobject]@{ protocolo = $p.protocolo; servidor = $p.servidor; puerto = $p.puerto; usuario = $p.usuario; carpeta_remota = $p.carpeta_remota; carpeta_local = $f.carpeta_local; ftp_activo = $p.ftp_activo; ftp_epsv = $p.ftp_epsv; aceptar_certificado = $p.aceptar_certificado; usar_proxy = $p.usar_proxy; varios = (Elementos $f.ftps).Count } }
  return @{ config = $Config; protocolo = $f.protocolo; servidor = $f.servidor; puerto = $f.puerto; usuario = $f.usuario; carpeta_remota = $f.carpeta_remota; carpeta_local = $f.carpeta_local
    ftp_activo = [bool]$f.ftp_activo; ftp_epsv = [bool]$f.ftp_epsv; aceptar_certificado = [bool]$f.aceptar_certificado; usar_proxy = [bool]$f.usar_proxy; varios = [int]$f.varios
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
function Parar-Otros {
  # Cierra otras copias de este servicio (p. ej. una versión anterior arrancada oculta por la aplicación)
  $n = 0
  try {
    Get-CimInstance Win32_Process -Filter "Name='powershell.exe' OR Name='pwsh.exe'" | Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -match 'servicio_local\.ps1' } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue; $n++ }
  } catch { }
  return $n
}
$abierto = $false; $errStart = ''
try { $http.Start(); $abierto = $true } catch {
  $errStart = $_.Exception.Message
  if ($ConLaApp) { exit 0 }   # ya hay un servicio en marcha: lo usa la aplicación
  $n = Parar-Otros
  if ($n) {
    Write-Host "Había otro servicio en marcha (oculto); se ha cerrado para abrir este." -ForegroundColor Yellow
    Start-Sleep -Seconds 2
    $http = New-Object Net.HttpListener; $http.Prefixes.Add("http://localhost:$Puerto/")
    try { $http.Start(); $abierto = $true } catch { $errStart = $_.Exception.Message }
  }
}
if (-not $abierto) {
  Write-Host "No se pudo abrir http://localhost:$Puerto : $errStart" -ForegroundColor Red
  Write-Host '- Si ya hay otra ventana del servicio abierta, usa esa (o ciérrala y vuelve a abrir esta).'
  Write-Host '- Si dice "Acceso denegado", ejecuta UNA vez en PowerShell como administrador:'
  Write-Host "    netsh http add urlacl url=http://localhost:$Puerto/ user=$env:USERDOMAIN\$env:USERNAME"
  Read-Host 'Pulsa Enter para salir'; exit 1
}
if (-not $ConLaApp) { try { Set-Clipboard -Value $Clave } catch { } }
Write-Host "Servicio local del agente v$VersionServicio en http://localhost:$Puerto" -ForegroundColor Green
Write-Host "Configuración: $Config"
Write-Host "Carpeta de datos: $Root"
Write-Host "Clave de vinculación (copiada al portapapeles): $Clave"
Write-Host 'Pégala una vez en la aplicación: 3. Cargar datos → Agente de descarga de este PC → Vincular.'
Write-Host $(if ($ConLaApp) { 'Arrancado por la aplicación: se cerrará solo al cerrarla.' } else { 'Deja esta ventana abierta mientras uses la aplicación (Ctrl+C para parar).' })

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

# Con -ConLaApp el servicio se cierra solo cuando la aplicación deja de dar señales (latido) o avisa de que se cierra.
$latido = Get-Date; $adios = $null; $pend = $null
function Debe-Cerrar {
  if ($job.proc -and -not $job.proc.HasExited) { return $false }   # nunca a mitad de una descarga
  $ahora = Get-Date
  if ($adios -and $adios -gt $latido -and ($ahora - $adios).TotalSeconds -gt 20) { return $true }
  return (($ahora - $latido).TotalSeconds -gt 180)
}
while ($http.IsListening) {
  if (-not $pend) { $pend = $http.BeginGetContext($null, $null) }
  if (-not $pend.AsyncWaitHandle.WaitOne(2000)) { if ($ConLaApp -and (Debe-Cerrar)) { break }; continue }
  $ctx = $http.EndGetContext($pend); $pend = $null
  try {
    $req = $ctx.Request; $ruta = $req.Url.AbsolutePath; $m = $req.HttpMethod
    # ftp_config.json se vuelve a leer en cada petición: si cambias "carpeta_local" no hace falta reiniciar
    try { $cf2 = Get-Content $Config -Raw -Encoding UTF8 | ConvertFrom-Json; if ($cf2.carpeta_local) { $Root = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($cf2.carpeta_local)); $logFile = Join-Path $Root '_estado\descargas.log' } } catch { }
    $origin = $req.Headers['Origin']
    if ($m -eq 'OPTIONS') { Responder $ctx 204 $null; continue }
    if ($origin -and ($Origenes -notcontains $origin)) { Responder $ctx 403 @{ error = "Origen no permitido: $origin" }; continue }
    # Aviso de cierre de la aplicación (navigator.sendBeacon no puede enviar cabeceras: la clave va en la URL)
    if ($ruta -eq '/api/adios') { if ($req.QueryString['clave'] -eq $Clave) { $adios = Get-Date }; Responder $ctx 204 $null; continue }
    if ($req.Headers['X-Clave-Agente'] -ne $Clave) { Responder $ctx 401 @{ error = 'Falta la clave de vinculación o no es correcta.' }; continue }
    $q = $req.QueryString
    $latido = Get-Date
    $ftpQ = [string]$q['ftp']; if ($ftpQ -and $ftpQ -notmatch '^[A-Za-z0-9_-]{1,40}$') { Responder $ctx 400 @{ error = 'FTP no válido' }; continue }
    $extraFtp = $(if ($ftpQ) { " -Ftp $ftpQ" } else { '' })
    switch -regex ($ruta) {
      '^/api/latido$' { Responder $ctx 200 @{ ok = $true; con_la_app = [bool]$ConLaApp }; break }
      '^/api/config$' {
        if ($m -eq 'POST') { Guardar-Ftps (Leer-Cuerpo $req); Responder $ctx 200 (Leer-Ftps); break }
        Responder $ctx 200 (Leer-Ftps); break
      }
      '^/api/clave$' { if ($m -ne 'POST') { Responder $ctx 405 @{ error = 'Usa POST' }; break }; $null = Guardar-Clave (Leer-Cuerpo $req); Responder $ctx 200 @{ guardada = $true }; break }
      '^/api/info$' {
        $est = $null; $ef = Join-Path $Root '_estado\estado.json'
        if (Test-Path $ef) { try { $est = Get-Content $ef -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }
        $va = ''; try { $va = ((Select-String -Path $Script -Pattern "VersionAgente = '([\d.]+)'" | Select-Object -First 1).Matches[0].Groups[1].Value) } catch { }
        Responder $ctx 200 @{ version_servicio = $VersionServicio; version_agente = $va; con_la_app = [bool]$ConLaApp; acceso_instalado = (Test-Path $ProtoKey); carpeta = $Root; equipo = $env:COMPUTERNAME; usuario_windows = $env:USERNAME; ftp = (Resumen-Ftp); concentradores = (Concentradores); estado = $est; tarea = (Estado-Tarea) }
        break
      }
      '^/api/descargar$' { if ($m -ne 'POST') { Responder $ctx 405 @{ error = 'Usa POST' }; break }; $ok = Iniciar-Descarga $extraFtp.Trim(); Responder $ctx 200 @{ iniciada = $ok; tarea = (Estado-Tarea) }; break }
      '^/api/diagnostico$' {
        if ($m -eq 'POST') { $ok = Iniciar-Descarga ('-Diagnostico' + $extraFtp); Responder $ctx 200 @{ iniciada = $ok; tarea = (Estado-Tarea) }; break }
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
      '^/api/archivos$' { $l = Archivos-De $q['cnc']; if ($null -eq $l) { Responder $ctx 404 @{ error = 'No existe ese concentrador en la carpeta' } } else { $com = Archivos-De '_comunes'; Responder $ctx 200 @{ cnc = $q['cnc']; archivos = @($l); comunes = @($com | Where-Object { $_ }) } }; break }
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
$http.Stop()
