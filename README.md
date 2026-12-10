# Fases y salidas BT

**Versión actual: v1.17.0** · historial en [CHANGELOG.md](CHANGELOG.md) · agente de descarga v1.4.1 · servicio local v1.1.0

Aplicación web para identificar en qué fase está cada contador de un centro de transformación con telegestión PRIME, ver el estado de carga de cada fase, proponer cambios para equilibrarlas y asignar los contadores a las salidas de baja tensión.

- **La aplicación** (`index.html`) se publica con GitHub Pages.
- **El acceso** se hace con la cuenta de GitHub de cada persona y un token personal.
- **Los datos compartidos** (centros, concentrador y supervisor de cada uno, salidas, correcciones de fase) se guardan en `estado.json` dentro de un repositorio **privado** aparte (`fases-bt-datos`). Cada cambio queda como un commit con su autor.
- **Los datos de los contadores no se suben a GitHub**: cada usuario abre en su ordenador la carpeta que llena el agente de descarga del FTP (`agente/`).

| Permiso en `fases-bt-datos` | Rol en la aplicación |
|---|---|
| Read | Consulta: ve todo, no cambia nada |
| Write, Maintain o Admin | Administrador: crea centros, asigna supervisores, salidas y correcciones |

## Puesta en marcha (una vez)

1. **Crea una organización gratuita** desde tu cuenta: github.com → tu foto → *Your organizations* → *New organization* → *Free*. Hace falta para tener usuarios de solo lectura (en un repositorio de cuenta personal todos los colaboradores pueden escribir).
2. **Repositorio de datos (privado)**: en la organización, *New repository* → nombre `fases-bt-datos` → **Private**. Sube el `estado.json` de la carpeta `fases-bt-datos`.
3. **Repositorio de la aplicación (público)**: *New repository* → nombre `fases-bt` → **Public**. Sube todo el contenido de esta carpeta (`index.html`, `config.json`, `.nojekyll`, `.gitignore`, `agente/`).
4. Edita `config.json` y pon el nombre real del repositorio de datos, por ejemplo `"repo_datos": "xanela-redes/fases-bt-datos"`.
5. **Activa GitHub Pages**: en `fases-bt` → *Settings* → *Pages* → *Source: Deploy from a branch* → rama `main`, carpeta `/ (root)` → *Save*. En un minuto la aplicación estará en `https://electricacantona-stack.github.io/fases-bt/`.

## Usuarios

- **Dar acceso**: en `fases-bt-datos` → *Settings* → *Collaborators and teams* (o miembros de la organización con un equipo) → añade a la persona con el rol **Read** (consulta) o **Write** (administrador).
- **Cada usuario crea su token** (una vez): github.com → *Settings* → *Developer settings* → *Fine-grained tokens* → *Generate new token*:
  - *Resource owner*: la organización.
  - *Repository access*: *Only select repositories* → `fases-bt-datos`.
  - *Permissions* → *Repository* → *Contents*: **Read-only** (consulta) o **Read and write** (administrador).
  - Caducidad recomendada: 90 días.
  - Si la organización exige aprobar los tokens, un propietario los aprueba en *Settings* → *Personal access tokens*.
- Al abrir la aplicación se pega el token una vez. Se guarda solo en ese navegador y solo se envía a `api.github.com`.
- **Quitar acceso**: quita a la persona del repositorio de datos. Su token deja de servir para la aplicación.

## Uso diario

**Con el agente integrado (recomendado):** en el PC del agente, abre `agente/iniciar_servicio_local.bat` y vincula la aplicación con la clave que muestra (3. Cargar datos → *Agente de descarga de este PC*). Desde ahí: *Actualizar descargas ahora*, *Abrir carpeta de descargas* y cargar cualquier centro sin elegir carpetas. Detalles en `agente/LEEME.txt`.

**Sin el agente integrado:**

1. El agente (`agente/descarga_ftp.ps1`, ver `agente/LEEME.txt`) descarga los informes del FTP a una carpeta, un subcarpeta por concentrador. Lo ideal es una carpeta de red compartida o sincronizada (OneDrive/SharePoint) para que todos tengan los mismos archivos.
2. En la aplicación: **3. Cargar datos** → *Elegir carpeta* → elige el centro.
3. La pestaña **Qué datos faltan** indica qué informes faltan y cómo conseguirlos; **4. Fases** muestra los contadores por fase y el estado de carga de cada fase.

## Seguridad

- Este repositorio es **público**: no subas nunca contraseñas, `clave*.dat`, configuraciones reales del FTP ni datos de contadores (`.gitignore` ya excluye los habituales).
- La página de la aplicación es pública, pero no contiene datos: sin un token con acceso a `fases-bt-datos` no se ve ningún centro.
- El historial de commits de `fases-bt-datos` es el registro de quién cambió qué y cuándo.

## Actualizar la aplicación (control de versiones)

**Automático (recomendado):** pon los archivos nuevos en tu copia local de esta carpeta, sube el número en `VERSION`, añade el apartado en `CHANGELOG.md` y haz doble clic en **`subir_a_github.bat`**. Sube todo en un commit `vX.Y.Z: resumen` y te pregunta si crear la Release. La primera vez pide un token (fine-grained, acceso a `fases-bt`, *Contents: Read and write*) y lo guarda cifrado en `token_github.dat`, que nunca se sube. No borra en GitHub los archivos que quites de la carpeta: eso se hace a mano en GitHub.

**A mano:**

1. Sustituye los archivos que cambien (`index.html`, `VERSION`, `CHANGELOG.md`, `agente/…`).
2. En *Commit changes* escribe como mensaje `vX.Y.Z: resumen del cambio` (por ejemplo `v1.10.0: botones de carga en los avisos`).
3. Para versiones cerradas: *Releases* → *Draft a new release* → etiqueta `vX.Y.Z` → copia el apartado de esa versión del CHANGELOG.
4. GitHub Pages publica la versión nueva en un minuto; la versión aparece arriba en la aplicación.
