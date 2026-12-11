# Historial de versiones

Formato: [versionado semántico](https://semver.org/lang/es/) — MAYOR.MENOR.PARCHE.
Cada versión se sube a GitHub con un commit «vX.Y.Z: resumen» y, si es una versión cerrada, una *Release* con la etiqueta `vX.Y.Z`.

## Aplicación (index.html)

### v1.22.0 — 2026-12-11
- Nueva pestaña **Panel** con todos los centros de la distribuidora y punto frontera elegidos, en tres vistas:
  - **Carga por fase**: trafo, máximo y media de cada fase con su % del nominal, desequilibrio y estado (normal, carga alta, sobrecarga, desequilibrio).
  - **Balance de energía**: pérdidas del último día, de los últimos 7 días y del último mes, autoconsumo y comparación con lo facturado.
  - **Salud de los datos hasta ayer**: horas de S14 y cierre S05 del supervisor, contadores con cierre de ayer, días sin datos en la última semana, últimos datos y última descarga del agente.
- Indicadores por estado, centros ordenados de peor a mejor; clic en un centro para abrirlo en su pestaña.
- **«Qué hacer»** en cada centro: el proceso concreto para completar sus datos (tarea S14 del supervisor, S05 de todos los contadores, S02, revisar el envío FTP en el registro G15, repetir peticiones, kVA del trafo…) y **plan de tareas recomendado** para los concentradores.
- **«Actualizar todos los centros»**: lee cada centro (carpeta del PC, agente o lo guardado) y recalcula sus resúmenes, que se guardan con el centro.

### v1.21.1 — 2026-12-11
- Unidad de la energía: si no hay S14 del supervisor ni S05 de los contadores, se decide con el propio supervisor (un trafo no puede dar menos de 5 kWh/día). En PENELAS salía «1 kWh» al día en lugar de unos 850 kWh.
- Si solo hay cierres del supervisor (ningún contador con S05/S04 esos días), ya no se muestra un 100 % de pérdidas: se enseña la energía del supervisor y se avisa de que faltan los cierres de los contadores.

### v1.21.0 — 2026-12-11
- **Energía facturada frente al supervisor** (pestaña «5. Energía»): se sube el Excel de facturación por CT (.xlsx, una fila por factura con «CT» y «ENERGIA FACTURADA», o la tabla resumen). Se lee en el navegador, sin librerías externas.
- Cada CT del informe se asigna solo a su centro (por nombre, con «CT» y números romanos normalizados, p. ej. «CT FOZARA I» = «FOZARA 1», o por código de CT); lo que no cuadre se elige a mano y se recuerda. Se propone el mes de emisión y se puede cambiar.
- Solo se guardan los totales por centro y mes (kWh, autoconsumo, nº de facturas y suministros); ni titulares, ni CUPS, ni importes. No se cuentan las facturas sustituidas por otra (rectificadas o anuladas).
- Tabla por centro del mes elegido: facturado, supervisor, contadores de telegestión, diferencia supervisor − facturado (kWh y %) y total; avisa si el supervisor no tiene el mes completo. Exportable a CSV.
- En la vista mensual del centro, barra verde «Facturado» y columnas de facturado y diferencia.
- La energía mensual del supervisor y de los contadores de cada centro se guarda al abrirlo, para compararla sin volver a cargar sus datos.

### v1.20.1 — 2026-12-11
- Detalle por contador: el aviso de consumo muy alto comprueba el balance sin ese contador. Si sin él las pérdidas se disparan, indica que es un gran consumidor de este trafo (y que se revise su potencia contratada); si sin él el balance cuadra, avisa de que puede no colgar de este trafo.

### v1.20.0 — 2026-12-11
- Nueva pestaña **FTP**: datos de acceso al FTP de cada distribuidora (protocolo, servidor, puerto, usuario, carpeta, modo, subcarpetas, activar/desactivar), con «Probar conexión» y «Descargar ahora» por FTP y «Descargar ahora todos los FTP».
- **Carpeta de datos común** para todas las distribuidoras, configurable desde la pestaña.
- La contraseña de cada FTP se escribe en la aplicación y se envía solo al agente de este PC, que la guarda cifrada; nunca se guarda en el navegador ni en GitHub.
- Los datos de acceso (sin contraseña) se guardan con la distribuidora y se aplican al agente de cada PC; si no coinciden, botón «Aplicar en este PC». El FTP que ya tenía el agente se asigna a una distribuidora con un clic, conservando su contraseña.
- **Arranque y cierre del servicio local con la aplicación**: si el servicio no está en marcha, la aplicación lo arranca (enlace `fasesbt://`); mientras está abierta envía un latido y al cerrarla el servicio se cierra solo.
- Resultado de la descarga por FTP en el panel de proceso.
- Las lecturas instantáneas **S01** de una tarea horaria se agrupan por hora automáticamente para calcular las fases.

### v1.19.3 — 2026-12-11
- Balance de energía con **autoconsumo**: los días en que un contador vierte a la red más de lo que consume (energía neta negativa) se tomaban como «salto de registro» y se descartaban, así que la energía vertida no se restaba y la suma de contadores salía alta (pérdidas cerca de 0 o negativas). Ahora la importada y la exportada se comprueban por separado (cada una solo puede crecer) y la neta negativa se resta. En BORRAXEIROS afectaba a ZIV0036052589 y ZIV0050209130.
- Detalle por contador con energía importada, exportada y neta, y aviso de autoconsumo; resumen de la energía vertida por los contadores con autoconsumo.
- Los archivos que solo traen cierres de energía (S05/S04) ya no salen como «sin lecturas utilizables».

### v1.19.2 — 2026-12-11
- Balance de energía: nuevo **Detalle por contador** (energía de cada uno en los días del S05, % del supervisor, días con dato, hora de cierre, periodos) con avisos para encontrar por qué no cuadra: consumo enorme (otro supervisor o suministro de otro trafo), cierres a otra hora que el supervisor, horas variables, saltos, contadores del centro sin S05. Exportable a CSV.
- Si un cierre no trae el total (Pt=0), se suman sus periodos (antes se tomaba solo el periodo 1).

### v1.19.1 — 2026-12-11
- Balance de energía: los S05/S04 de Circutor dan los registros en **kWh** (el estándar dice Wh) y la aplicación los dividía otra vez entre 1000, así que salía unas 1000 veces menos energía (2 kWh en 9 días en BORRAXEIROS en lugar de unos 2000). Ahora la unidad se detecta sola: con la tensión y corriente del supervisor (S14) si las hay, o por el consumo diario típico de los contadores. La pantalla indica en qué unidad se han leído y por qué.

### v1.19.0 — 2026-12-11
- **Distribuidoras y puntos frontera**: distribuidora → puntos frontera (código de frontera/CUPS, equipo de medida, tensión) → centros que cuelgan de cada uno. Se gestionan en «2. Centros»; al editar un punto frontera se marcan sus centros.
- Barra oscura fija arriba con **Distribuidora** y **Punto frontera**: toda la aplicación (lista de centros, «Tus centros y su carpeta», selector de centro de las pestañas 3 a 8) muestra solo los centros elegidos. La elección se recuerda en cada equipo.
- La tabla de centros se agrupa por punto frontera. El formulario del centro tiene distribuidora y punto frontera.
- La primera vez, si ya hay centros, se crea la distribuidora ELECTRICA DE CANTOÑA y se le asignan todos.
- Se guarda con los centros (navegador, GitHub, servidor y centros.json).
- Corregido: «(j.comunes || []).map is not a function» al cargar desde el agente cuando `_comunes` tiene un solo archivo (PowerShell 5.1 manda las listas de un elemento como objeto suelto).

### v1.18.0 — 2026-12-11
- Acceso con **usuario y contraseña** en lugar de pegar un token de GitHub. Cada usuario lleva su token cifrado con su contraseña en `usuarios.json` del repositorio público (PBKDF2-SHA256 600 000 vueltas + AES-GCM 256); los nombres de usuario solo aparecen como huella.
- Pestaña *Usuarios* (administradores): crear usuarios (administrador o consulta), *Nueva contraseña*, *Borrar*, y el token de solo lectura de los usuarios de consulta. Lista legible en `usuarios.json` del repositorio de datos (privado).
- Los administradores pueden cambiar su contraseña. Si se borra a un usuario, su sesión recordada se cierra al abrir la aplicación.
- La entrada con token de GitHub queda como opción del administrador (primera vez).
- Los commits de datos llevan el usuario de la aplicación.

### v1.17.1 — 2026-12-10
- Lee los S14 de Circutor versión 3.1.c, con tensiones y corrientes como `V1 V2 V3` e `I1 I2 I3` (antes solo `L1v`/`L1i`): el supervisor de BORRAXEIROS salía con 0 lecturas. También acepta `VL1`/`IL1` y `U1`. `Simp` se usa como potencia si no viene `Pimp`.

### v1.17.0 — 2026-12-10
- Los datos de cada centro se guardan solos al cargarlos o al añadir archivos: un paquete comprimido con los informes leídos.
  - En este navegador (IndexedDB): al recargar la página se abre solo el último centro, y los demás se abren desde el selector sin volver a elegir carpetas.
  - En GitHub, si entras con GitHub como administrador: `centros/<CONCENTRADOR>.json.gz` en el repositorio de datos privado. Cualquier usuario con acceso (también los de consulta) los abre desde cualquier PC.
- Si el paquete de este navegador es el mismo que el de GitHub, se abre sin descargarlo; si en GitHub hay uno más nuevo, se descarga ese.
- La barra «Centro» indica si cada centro está guardado en el navegador o en GitHub, y cuándo se guardó.
- Para traer datos nuevos de la carpeta o del agente: «Volver a cargar» en «Tus centros y su carpeta» (se vuelve a guardar).

### v1.16.0 — 2026-12-10
- Barra «Centro» fija bajo las pestañas en 3. Cargar datos, 4. Fases, 5. Energía, 6. Equilibrado, 7. Salidas BT y 8. Topología PRIME: selector con todos los centros y botones ◀ ▶ para verlos uno a uno, sin salir de la pestaña.
- Cada centro cargado queda en memoria: volver a él es inmediato, con sus fases, salidas, energía y topología. El selector indica qué centro está abierto, cuáles están en memoria, sin cargar o sin carpeta.
- «Cargar todos los centros» lee de una vez todos los que tienen carpeta (del PC o del agente).

### v1.15.0 — 2026-12-10
- Botón «Seleccionar carpeta» en cada centro («3. Cargar datos» → «Tus centros y su carpeta» y «2. Centros»): eliges una vez la carpeta del centro en tu PC y Chrome/Edge la recuerda; después «Cargar» la lee sin volver a pedirla. Botones «Cambiar carpeta» y «Olvidar».
- La carpeta solo se guarda si tiene archivos de ese concentrador; si es de otro, avisa de cuál es.
- «Cargar», «Volver a leer la carpeta» y «Cargar datos» usan primero la carpeta del PC del centro y, si no tiene, la del agente.
- Recuadro del agente: muestra los datos de acceso al FTP que usa (servidor, puerto, protocolo, usuario, carpeta, modo, contraseña guardada, archivo ftp_config.json) y avisa si son los de ejemplo o si la carpeta de descargas está vacía.
- Botón «Revisar configuración del FTP»: lanza el diagnóstico del agente y muestra en el panel de proceso cada comprobación con su solución.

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

### v1.3.2 — 2026-12-10
- Conexión de datos como FileZilla: PASV en lugar de EPSV y la IP del servidor en vez de la anunciada (curl --disable-epsv --ftp-skip-pasv-ip). Evita timeouts (28) con cortafuegos que filtran puertos de datos.
- Opciones en ftp_config.json: "ftp_epsv": true (volver a EPSV) y "ftp_activo": true (modo activo).
- El registro anota la versión de curl, el protocolo y el modo usados.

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

### Servicio local v1.2.2 — 2026-12-11
- Al abrir el servicio a mano (`iniciar_servicio_local.bat`) con otra copia oculta en marcha (la que arranca la aplicación, quizá de una versión anterior), la cierra y ocupa su lugar en vez de fallar con «entra en conflicto con un registro existente».

### v1.5.1 y servicio local v1.2.1 — 2026-12-11
- Corregido: con el `ftp_config.json` de siempre (un solo FTP, sin lista `ftps`), PowerShell 5.1 contaba una lista vacía como un elemento (`@($null).Count` = 1). El agente creaba un FTP sin nombre («ftp0») y buscaba la contraseña en `clave_ftp0.dat` en lugar de `clave.dat`: «Falta la contraseña de este FTP». El servicio mostraba «usuario (anónimo)» y «contraseña sin guardar».

### v1.5.0 — 2026-12-11
- Varios FTP (lista `ftps` de `ftp_config.json`, uno por distribuidora) descargando a la misma carpeta; contraseña por FTP (`clave_<id>.dat`); `-Ftp <id>` para uno solo (descarga, `-Probar`, `-Diagnostico`, `-GuardarClave`).
- Estado por FTP en `estado.json` (`ftps`) y qué FTP trae cada concentrador (`concentrador_ftp.json`). Si falla un FTP, los demás siguen.
- Compatible con la configuración anterior (un solo FTP y `clave.dat`).

### Servicio local v1.2.0 — 2026-12-11
- `/api/config` (leer y guardar los FTP y la carpeta común, sin contraseñas), `/api/clave` (guarda la contraseña de un FTP cifrada con DPAPI), `?ftp=` en descargar y diagnóstico.
- `-ConLaApp`: se cierra solo cuando la aplicación deja de enviar latidos (3 min) o avisa de que se cierra (20 s); nunca a mitad de una descarga.
- `-CrearAcceso` (`instalar_acceso.bat`): acceso directo «Fases y salidas BT» en el escritorio y enlace `fasesbt://` para que la aplicación arranque el servicio. `-Abrir` (`abrir_fases_bt.bat`): arranca el servicio y abre la aplicación. `-QuitarAcceso`.

### Servicio local v1.1.1 — 2026-12-11
- Las listas de archivos se envían siempre como lista, aunque tengan un solo elemento.

### v1.4.1 — 2026-12-10
- Las carpetas del FTP (por ejemplo OK y KO) ya no se intentan descargar como archivos (antes daban «curl (78) The file does not exist»): se reconocen en el listado largo y se saltan, con aviso en el registro.
- Nueva opción `"subcarpetas_remotas": ["OK"]` para descargar también los archivos de esas carpetas (sin repetir los que ya estén arriba).
- Una entrada que «no existe» en el FTP pasa a ser aviso, no error, y no se vuelve a intentar.

### v1.4.0 — 2026-12-10
- Nuevo `-Diagnostico`: revisa ftp_config.json (servidor, protocolo, puerto, usuario, carpetas, modo), la contraseña guardada, proxy y curl, DNS, puerto abierto y saludo del servidor, inicio de sesión y listado (probando PASV, EPSV y activo), lo compara con FileZilla (sin leer contraseñas) y busca otras copias de ftp_config.json con datos distintos. Resultado en `_estado\diagnostico.json`.
- curl no usa el proxy del sistema (como FileZilla), salvo `"usar_proxy": true`.
- El error de conexión indica servidor, puerto, protocolo y modo.
- Servicio local v1.1.0: `/api/diagnostico`, datos de acceso al FTP en `/api/info` (nunca la contraseña) y relee `carpeta_local` sin reiniciar.

### v1.3.2 — 2026-12-10
- Conexión de datos como FileZilla: PASV sin EPSV y la IP del servidor (`disable-epsv`, `ftp-skip-pasv-ip`); opciones `ftp_activo` y `ftp_epsv`.

### v1.3.1 — 2026-12-10
- Reintentos del listado, descarga por tandas con pausa y la salida de error de curl ya no detiene el script.

### v1.3.0 — 2026-12-10
- Servicio local (`servicio_local.ps1`, `iniciar_servicio_local.bat`) para que la aplicación lance descargas, abra la carpeta y lea los datos. Solo localhost, origen permitido y clave de vinculación.

### v1.2.0 — 2026-12-10
- Corregido el arranque en PowerShell 5.1 (ruta de la configuración).

### v1.1.0 — 2026-12-10
- Vigilante con avisos por notificación de Windows y correo; revisión opcional con la API de Claude.

### v1.0.0 — 2026-12-10
- Descarga incremental por concentrador, extensión por contenido, .gz y .zip, programación en Windows.

## Herramientas

### subir_a_github v1.0.4 — 2026-12-11
- No sube nunca `usuarios.json` (lo gestiona la aplicación), para no pisar los usuarios creados.

### subir_a_github v1.0.3 — 2026-12-10
- La Release crea antes la etiqueta vX.Y.Z y reintenta si GitHub responde 500 (comprobando si ya se creó). Si el commit ya está subido, al volver a ejecutar dice «No hay cambios» y solo crea la Release.

### subir_a_github v1.0.2 — 2026-12-10
- Corregido el error 422 al subir archivos vacíos (`.nojekyll`): van directos en el árbol del commit.
- Si GitHub rechaza algo, se muestra su mensaje y el archivo afectado.

### subir_a_github v1.0.1 — 2026-12-10
- El token se lee del portapapeles (en la ventana de comandos Ctrl+V no pega en campos ocultos) y se valida su formato antes de guardarlo.
- Si el token guardado no es válido, se vuelve a pedir solo.
- Si no se llega a GitHub, se muestra la causa real (red, proxy, antivirus) en vez de «respondió 0».

### subir_a_github v1.0.0 — 2026-12-10
- `subir_a_github.bat`: sube la carpeta a GitHub en un solo commit «vX.Y.Z: resumen» (versión de `VERSION`, resumen del CHANGELOG) y crea la Release si se pide. Sin Git; token cifrado con DPAPI.
