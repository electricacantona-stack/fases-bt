# Historial de versiones

Formato: [versionado semántico](https://semver.org/lang/es/) — MAYOR.MENOR.PARCHE.
Cada versión se sube a GitHub con un commit «vX.Y.Z: resumen» y, si es una versión cerrada, una *Release* con la etiqueta `vX.Y.Z`.

## Aplicación (index.html)

### v1.14.0 — 2026-12-10
- Nueva pestaña «5. Energía»: balance de energía de cada centro, supervisor frente a la suma de sus contadores.
- Vista diaria (cierres S05) y mensual (cierres S04; si faltan, suma de S05): gráfica de barras con la diferencia en %, totales del periodo, tabla y exportación CSV.
- Cuenta los contadores con dato en cada día o mes y marca los periodos incompletos; descarta saltos de registro (cambios de contador).
- La lista de datos incluye S05 y S04 con sus botones de carga y el objetivo «Balance de energía»; la tabla de centros muestra las pérdidas del último mes.

### v1.13.0 — 2026-12-10
- Cada centro tiene su «Carpeta de datos en el agente» (en «2. Centros»), con la lista de carpetas del agente y aviso si no existe. Vacío = la carpeta con el número del concentrador.
- En «3. Cargar datos», el recuadro del agente muestra «Tus centros y su carpeta»: archivos, último archivo y botones «Cargar», «Abrir carpeta» o «Asignar carpeta».
- «Cargar datos» de «2. Centros», «Abrir carpeta del centro», «Volver a cargar» y la carga tras «Actualizar descargas ahora» usan la carpeta del centro.

### v1.12.1 — 2026-12-10
- Si la descarga del FTP falla, el paso se marca en rojo («falló») en lugar de quedarse girando, y no se muestra «0 archivos leídos».
- Singular correcto en el número de errores.

### v1.12.0 — 2026-12-10
- Agente de descarga integrado: recuadro «Agente de descarga de este PC» en «3. Cargar datos» con «Actualizar descargas ahora», «Abrir carpeta de descargas», «Abrir carpeta del centro», «Volver a cargar» y «Elegir centro del agente».
- La descarga se sigue en el panel de proceso (archivos nuevos, errores) y al terminar se cargan solos los datos nuevos del centro abierto.
- Los avisos de datos que faltan incluyen «Descargar ahora del FTP» y «Volver a cargar desde el agente».
- Requiere el servicio local del agente (agente/iniciar_servicio_local.bat) y vincularlo una vez con su clave.

### v1.11.0 — 2026-12-10
- Panel de proceso al cargar, añadir archivos o volver a leer la carpeta: barra de progreso con el archivo en curso, etapas (leer, identificar, calcular, actualizar) y resumen final.
- El resumen indica archivos leídos por tipo, rechazados por ser de otro concentrador, con error o sin lecturas, y qué ha cambiado (lecturas del supervisor, contadores con tensión y datos que faltan, antes → después). Si no cambia nada, explica por qué.
- «Volver a leer la carpeta» abre directamente el mismo centro.
- El panel se minimiza al hacer clic fuera para no tapar la página.

### v1.10.0 — 2026-12-10
- Cada aviso de datos que faltan trae sus botones de carga: elegir carpeta, añadir archivos (S14, S26, S02, S11, tabla) sin perder lo ya cargado, crear o editar el centro, elegir supervisor e ir a salidas.
- Los archivos que se añaden y son de otro concentrador se rechazan con aviso.
- Número de versión visible en la cabecera, la pantalla de acceso y el pie.

### v1.9.0 — 2026-12-10
- Publicación en GitHub Pages con acceso mediante cuenta y token de GitHub.
- Datos compartidos (centros, salidas, supervisores, correcciones) en el repositorio privado `fases-bt-datos`; un commit por cambio, con reintento si dos administradores guardan a la vez.
- Roles por permiso en el repositorio: Read = consulta, Write = administrador.

### v1.8.0 — 2026-12-10
- Modo servidor propio (VPS) con usuarios, roles, contraseñas cifradas y auditoría.

### v1.7.0 — 2026-12-10
- Lista de datos que faltan, con el procedimiento para conseguirlos.
- Estado de carga por fase: media, P95, máximo, % sobre la nominal del trafo y perfil horario.

### v1.6.0 — 2026-12-10
- Registro de centros de transformación: concentrador, supervisor, kVA, salidas, ubicación y notas.

### v1.5.0 — 2026-12-10
- Selección del centro por el número de concentrador al comienzo del nombre de los archivos.
- Archivos sin extensión reconocidos por su contenido (XML, tablas, .gz, .zip).
- Descarga FTP desde la aplicación de escritorio y lectura de la carpeta del agente.

### v1.4.0 — 2026-12-10
- Detección automática del supervisor (tabla de contadores, topología y corrientes).

### v1.3.1 — 2026-12-10
- Reintentos del listado (15 y 45 s) si el servidor no responde; los avisos de curl ya no cortan el script en PowerShell 5.1.
- Descarga en tandas de 20 archivos con pausa de 2 s (configurable con "lote" y "pausa_segundos"); si una tanda se corta, espera 30 s y la repite.
- Mensaje claro si ya hay otra descarga en curso.

### v1.3.0 — 2026-12-10
- Tabla de contadores: relación MAC–contador, estado y % de comunicación.

### v1.2.0 — 2026-12-10
- Topología PRIME (S11): árbol de switches, contadores lejanos, salidas desde las ramas, métodos P y T.

### v1.1.0 — 2026-12-10
- Métodos de balance de corrientes (I) y agrupación de tensiones (G), con votación.

### v1.0.0 — 2026-12-10
- Primera versión: fase por correlación de tensiones con el supervisor (V), equilibrado y salidas de BT.

## Agente de descarga (agente/descarga_ftp.ps1)

### v1.3.0 — 2026-12-10
- Servicio local (`servicio_local.ps1`, `iniciar_servicio_local.bat`) para que la aplicación lance descargas, abra la carpeta y lea los datos. Solo localhost, origen permitido y clave de vinculación.

### v1.2.0 — 2026-12-10
- Corregido el arranque en PowerShell 5.1 (ruta de la configuración).

### v1.1.0 — 2026-12-10
- Vigilante con avisos por notificación de Windows y correo; revisión opcional con la API de Claude.

### v1.0.0 — 2026-12-10
- Descarga incremental por concentrador, extensión por contenido, .gz y .zip, programación en Windows.

## Herramientas

### subir_a_github v1.0.2 — 2026-12-10
- Corregido el error 422 al subir archivos vacíos (`.nojekyll`): van directos en el árbol del commit.
- Si GitHub rechaza algo, se muestra su mensaje y el archivo afectado.

### subir_a_github v1.0.1 — 2026-12-10
- El token se lee del portapapeles (en la ventana de comandos Ctrl+V no pega en campos ocultos) y se valida su formato antes de guardarlo.
- Si el token guardado no es válido, se vuelve a pedir solo.
- Si no se llega a GitHub, se muestra la causa real (red, proxy, antivirus) en vez de «respondió 0».

### subir_a_github v1.0.0 — 2026-12-10
- `subir_a_github.bat`: sube la carpeta a GitHub en un solo commit «vX.Y.Z: resumen» (versión de `VERSION`, resumen del CHANGELOG) y crea la Release si se pide. Sin Git; token cifrado con DPAPI.
