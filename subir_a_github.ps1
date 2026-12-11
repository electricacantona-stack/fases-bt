<#
  Subida automática a GitHub · Fases y salidas BT · herramienta v1.0.4

  Sube el contenido de esta carpeta al repositorio de GitHub en UN solo commit con el mensaje
  "vX.Y.Z: resumen" (X.Y.Z sale del archivo VERSION) y, si quieres, crea la Release vX.Y.Z con
  el apartado de esa versión del CHANGELOG.md. No necesita Git: usa la API de GitHub con un token.

  Se ejecuta con subir_a_github.bat (doble clic). Opciones:
    -NuevoToken     pide y guarda otro token
    -SinRelease     no pregunta por la Release
    -Resumen "..."  mensaje del commit sin preguntarlo

  Token: fine-grained, con acceso a este repositorio y permiso Contents: Read and write.
  Se guarda cifrado (DPAPI) en token_github.dat: solo tu usuario de Windows en este PC puede leerlo.
#>
param(
  [string]$Propietario = 'electricacantona-stack',
  [string]$Repositorio = 'fases-bt',
  [string]$Rama = 'main',
  [switch]$NuevoToken,
  [switch]$SinRelease,
  [string]$Resumen = ''
)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$TokenFile = Join-Path $Aqui 'token_github.dat'
$Repo = "$Propietario/$Repositorio"

# Archivos que nunca se suben (contraseñas, tokens, registros, datos)
$Excluir = @('usuarios.json', 'token_github.dat', 'clave.dat', 'clave_correo.dat', 'clave_ia.dat', 'ftp_config.local.json')
$ExcluirRe = '(^|/)(\.git|datos|datos_servidor|_estado)(/|$)|\.log$|\.tmp$|(^|/)clave[^/]*\.dat$'

$TokenRe = '^(github_pat_|ghp_)[A-Za-z0-9_]{20,}$'
function Pedir-Token {
  Write-Host ''
  Write-Host "Necesito un token de GitHub (fine-grained) con acceso al repositorio $Repo y permiso Contents: Read and write."
  Write-Host 'Se crea o se edita en https://github.com/settings/personal-access-tokens'
  for ($intento = 1; $intento -le 3; $intento++) {
    Write-Host ''
    Write-Host '1. Copia el token en GitHub (botón de copiar o Ctrl+C).'
    [void](Read-Host '2. Vuelve aquí y pulsa Enter (el token se lee del portapapeles, no hace falta pegarlo)')
    $t = ''
    try { $t = ((Get-Clipboard -Raw) -as [string]) } catch { }
    if (-not $t) { try { Add-Type -AssemblyName System.Windows.Forms; $t = [System.Windows.Forms.Clipboard]::GetText() } catch { } }
    $t = ($t -as [string]); if ($t) { $t = $t.Trim() }
    if ($t -match $TokenRe) {
      ConvertTo-SecureString $t -AsPlainText -Force | ConvertFrom-SecureString | Set-Content $TokenFile -Encoding ASCII
      try { Set-Clipboard -Value ' ' } catch { }   # no dejar el token en el portapapeles
      Write-Host ("Token leído ({0} caracteres, empieza por {1}...) y guardado cifrado." -f $t.Length, $t.Substring(0, [Math]::Min(11, $t.Length)))
      return $t
    }
    Write-Host 'En el portapapeles no hay un token de GitHub válido (debe empezar por github_pat_ o ghp_). Cópialo otra vez.' -ForegroundColor Yellow
  }
  throw 'No se ha podido leer el token.'
}
function Leer-Token {
  if ($NuevoToken -or -not (Test-Path $TokenFile)) { return Pedir-Token }
  try {
    $sec = Get-Content $TokenFile | ConvertTo-SecureString
    $t = [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
  } catch { $t = '' }
  if ($t -notmatch $TokenRe) { Write-Host 'El token guardado no es válido; hay que volver a darlo.' -ForegroundColor Yellow; Remove-Item $TokenFile -Force -ErrorAction SilentlyContinue; return Pedir-Token }
  return $t
}

$Token = Leer-Token
function GH([string]$Metodo, [string]$Ruta, $Cuerpo) {
  $p = @{ Method = $Metodo; Uri = "https://api.github.com$Ruta"; Headers = @{ Authorization = "Bearer $Token"; Accept = 'application/vnd.github+json'; 'X-GitHub-Api-Version' = '2022-11-28'; 'User-Agent' = 'FasesBT-subida' }; UseBasicParsing = $true }
  if ($null -ne $Cuerpo) { $p.Body = [Text.Encoding]::UTF8.GetBytes(($Cuerpo | ConvertTo-Json -Depth 10 -Compress)); $p.ContentType = 'application/json; charset=utf-8' }
  try {
    $r = Invoke-WebRequest @p
    $txt = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
    if ($txt) { return $txt | ConvertFrom-Json } else { return $null }
  } catch {
    $code = 0; try { $code = [int]$_.Exception.Response.StatusCode } catch { }
    if ($code -eq 0) {
      $causa = $_.Exception.Message; if ($_.Exception.InnerException) { $causa += ' · ' + $_.Exception.InnerException.Message }
      $e = New-Object Exception ("No se pudo conectar con GitHub ({0} {1}): {2}. Revisa la conexión a internet, el proxy o el antivirus." -f $Metodo, $Ruta, $causa)
    } else {
      $detalle = ''
      try { $sr = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream(), [Text.Encoding]::UTF8); $j = $sr.ReadToEnd() | ConvertFrom-Json; $detalle = ' · ' + $j.message; if ($j.errors) { $detalle += ' (' + (($j.errors | ForEach-Object { $_.message + $_.code }) -join '; ') + ')' } } catch { }
      $e = New-Object Exception ("GitHub respondió {0} en {1} {2}{3}" -f $code, $Metodo, $Ruta, $detalle)
    }
    $e.Data['codigo'] = $code
    throw $e
  }
}

try {
  # --- Versión y resumen ---
  $verFile = Join-Path $Aqui 'VERSION'
  if (-not (Test-Path $verFile)) { throw 'Falta el archivo VERSION en esta carpeta.' }
  $Version = (Get-Content $verFile -Raw).Trim()
  if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "VERSION no tiene formato X.Y.Z: '$Version'" }
  $notas = ''
  $cl = Join-Path $Aqui 'CHANGELOG.md'
  if (Test-Path $cl) {
    $lineas = Get-Content $cl -Encoding UTF8
    $dentro = $false; $buf = @()
    foreach ($l in $lineas) {
      if ($l -match '^###\s+v(\d+\.\d+\.\d+)') { if ($dentro) { break }; $dentro = ($Matches[1] -eq $Version); continue }
      if ($l -match '^##\s') { if ($dentro) { break } }
      if ($dentro) { $buf += $l }
    }
    $notas = ($buf -join "`n").Trim()
    if (-not $notas) { Write-Host "Aviso: CHANGELOG.md no tiene un apartado '### v$Version'." -ForegroundColor Yellow }
  }
  if (-not $Resumen) {
    $porDefecto = ''
    $primera = ($notas -split "`n" | Where-Object { $_ -match '^\s*-\s+' } | Select-Object -First 1)
    if ($primera) { $porDefecto = ($primera -replace '^\s*-\s+', '').Trim() }
    Write-Host ''
    Write-Host "Versión a subir: v$Version  →  $Repo (rama $Rama)"
    $Resumen = Read-Host "Resumen del cambio [Enter = '$porDefecto']"
    if (-not $Resumen) { $Resumen = $porDefecto }
  }
  if ($Resumen.Length -gt 120) { $Resumen = $Resumen.Substring(0, 117) + '...' }
  $Mensaje = "v${Version}: $Resumen"

  # --- Estado actual del repositorio ---
  Write-Host 'Comprobando el repositorio...'
  $info = GH 'GET' "/repos/$Repo" $null
  if (-not ($info.permissions.push -or $info.permissions.admin)) { throw "El token no tiene permiso de escritura en $Repo." }
  $padre = $null; $arbolBase = $null
  try {
    $ref = GH 'GET' "/repos/$Repo/git/ref/heads/$Rama" $null
    $padre = $ref.object.sha
    $arbolBase = (GH 'GET' "/repos/$Repo/git/commits/$padre" $null).tree.sha
  } catch {
    if ($_.Exception.Data['codigo'] -eq 409 -or $_.Exception.Data['codigo'] -eq 404) {
      # Repositorio vacío: se crea un primer archivo para poder usar commits normales
      $c = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("# $Repositorio`n"))
      [void](GH 'PUT' "/repos/$Repo/contents/README.md" @{ message = 'Inicio del repositorio'; content = $c; branch = $Rama })
      $ref = GH 'GET' "/repos/$Repo/git/ref/heads/$Rama" $null
      $padre = $ref.object.sha
      $arbolBase = (GH 'GET' "/repos/$Repo/git/commits/$padre" $null).tree.sha
    } else { throw }
  }

  # --- Archivos locales ---
  $archivos = Get-ChildItem -Path $Aqui -Recurse -File -Force | ForEach-Object {
    $rel = $_.FullName.Substring($Aqui.Length).TrimStart('\', '/') -replace '\\', '/'
    [pscustomobject]@{ Ruta = $_.FullName; Rel = $rel; Nombre = $_.Name }
  } | Where-Object { $Excluir -notcontains $_.Nombre -and $_.Rel -notmatch $ExcluirRe }
  if (-not $archivos) { throw 'No hay archivos que subir en esta carpeta.' }
  Write-Host ("Subiendo {0} archivos..." -f @($archivos).Count)

  $arbol = @()
  $i = 0
  foreach ($f in $archivos) {
    $i++
    Write-Progress -Activity 'Subiendo a GitHub' -Status $f.Rel -PercentComplete (100 * $i / @($archivos).Count)
    $bytes = [IO.File]::ReadAllBytes($f.Ruta)
    if ($bytes.Length -eq 0) {
      # GitHub no admite blobs vacíos por /git/blobs: el archivo vacío (p. ej. .nojekyll) va directo en el árbol
      $arbol += @{ path = $f.Rel; mode = '100644'; type = 'blob'; content = '' }
      continue
    }
    try { $blob = GH 'POST' "/repos/$Repo/git/blobs" @{ content = [Convert]::ToBase64String($bytes); encoding = 'base64' } }
    catch { $x = New-Object Exception ("Al subir '$($f.Rel)': " + $_.Exception.Message); $x.Data['codigo'] = $_.Exception.Data['codigo']; throw $x }
    $arbol += @{ path = $f.Rel; mode = '100644'; type = 'blob'; sha = $blob.sha }
  }
  Write-Progress -Activity 'Subiendo a GitHub' -Completed
  $nuevoArbol = GH 'POST' "/repos/$Repo/git/trees" @{ base_tree = $arbolBase; tree = $arbol }
  if ($nuevoArbol.sha -eq $arbolBase) {
    Write-Host 'No hay cambios respecto a lo que ya está en GitHub. No se crea ningún commit.' -ForegroundColor Yellow
  } else {
    $commit = GH 'POST' "/repos/$Repo/git/commits" @{ message = $Mensaje; tree = $nuevoArbol.sha; parents = @($padre) }
    [void](GH 'PATCH' "/repos/$Repo/git/refs/heads/$Rama" @{ sha = $commit.sha; force = $false })
    Write-Host "Commit creado: $Mensaje" -ForegroundColor Green
    Write-Host "https://github.com/$Repo/commit/$($commit.sha)"
  }

  # --- Release ---
  if (-not $SinRelease) {
    $existe = $false
    try { [void](GH 'GET' "/repos/$Repo/releases/tags/v$Version" $null); $existe = $true } catch { }
    if ($existe) {
      Write-Host "La Release v$Version ya existe; no se crea otra. Si es una versión nueva, sube el número en VERSION y en el CHANGELOG." -ForegroundColor Yellow
    } else {
      $r = Read-Host "¿Crear la Release v$Version en GitHub? (s/N)"
      if ($r -match '^[sS]') {
        # 1) La etiqueta vX.Y.Z se crea primero apuntando al último commit de la rama (así GitHub no tiene que crearla al hacer la Release)
        $shaRama = (GH 'GET' "/repos/$Repo/git/ref/heads/$Rama" $null).object.sha
        $hayTag = $false
        try { [void](GH 'GET' "/repos/$Repo/git/ref/tags/v$Version" $null); $hayTag = $true } catch { }
        if (-not $hayTag) { [void](GH 'POST' "/repos/$Repo/git/refs" @{ ref = "refs/tags/v$Version"; sha = $shaRama }); Write-Host "Etiqueta v$Version creada." }
        # 2) La Release, con reintentos: GitHub a veces responde 500 aunque la haya creado
        $cuerpo = $(if ($notas) { $notas } else { $Resumen })
        if ($cuerpo.Length -gt 20000) { $cuerpo = $cuerpo.Substring(0, 20000) + "`n…" }
        $rel = $null
        for ($intento = 1; $intento -le 3 -and -not $rel; $intento++) {
          try { $rel = GH 'POST' "/repos/$Repo/releases" @{ tag_name = "v$Version"; name = "v$Version"; body = $cuerpo } }
          catch {
            $cod = [int]$_.Exception.Data['codigo']
            if ($cod -lt 500 -and $cod -ne 422) { throw }
            Start-Sleep -Seconds (3 * $intento)
            try { $rel = GH 'GET' "/repos/$Repo/releases/tags/v$Version" $null } catch { }
            if (-not $rel -and $intento -lt 3) { Write-Host "GitHub respondió $cod al crear la Release; lo intento otra vez..." -ForegroundColor Yellow }
            elseif (-not $rel) { throw }
          }
        }
        Write-Host "Release creada: $($rel.html_url)" -ForegroundColor Green
      }
    }
  }
  Write-Host "La aplicación se actualizará en un minuto en https://$Propietario.github.io/$Repositorio/"
}
catch {
  $m = $_.Exception.Message
  if ($_.Exception.Data['codigo'] -eq 401) { $m = 'El token no es válido o ha caducado. Vuelve a ejecutar con un token nuevo (subir_a_github.bat -NuevoToken).' }
  elseif ($_.Exception.Data['codigo'] -eq 403 -or $_.Exception.Data['codigo'] -eq 404) { $m += ' · Revisa que el token tenga acceso a ' + $Repo + ' con Contents: Read and write.' }
  Write-Host "ERROR: $m" -ForegroundColor Red
  exit 1
}
