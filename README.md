# Fases y salidas BT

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

1. El agente (`agente/descarga_ftp.ps1`, ver `agente/LEEME.txt`) descarga los informes del FTP a una carpeta, un subcarpeta por concentrador. Lo ideal es una carpeta de red compartida o sincronizada (OneDrive/SharePoint) para que todos tengan los mismos archivos.
2. En la aplicación: **3. Cargar datos** → *Elegir carpeta* → elige el centro.
3. La pestaña **Qué datos faltan** indica qué informes faltan y cómo conseguirlos; **4. Fases** muestra los contadores por fase y el estado de carga de cada fase.

## Seguridad

- Este repositorio es **público**: no subas nunca contraseñas, `clave*.dat`, configuraciones reales del FTP ni datos de contadores (`.gitignore` ya excluye los habituales).
- La página de la aplicación es pública, pero no contiene datos: sin un token con acceso a `fases-bt-datos` no se ve ningún centro.
- El historial de commits de `fases-bt-datos` es el registro de quién cambió qué y cuándo.

## Actualizar la aplicación

Sustituye `index.html` por la versión nueva y haz commit. GitHub Pages la publica en un minuto.
