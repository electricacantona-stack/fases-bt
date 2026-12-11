# Fases y salidas BT

**Versión actual: v1.21.1** · historial en [CHANGELOG.md](CHANGELOG.md) · agente de descarga v1.5.1 · servicio local v1.2.2

Aplicación web para identificar en qué fase está cada contador de un centro de transformación con telegestión PRIME, ver el estado de carga de cada fase, proponer cambios para equilibrarlas y asignar los contadores a las salidas de baja tensión.

- **La aplicación** (`index.html`) se publica con GitHub Pages.
- **El acceso** se hace con **usuario y contraseña** de la aplicación (v1.18.0). Los crea el administrador en la pestaña *Usuarios*.
- **Los datos compartidos** (centros, concentrador y supervisor de cada uno, salidas, correcciones de fase) se guardan en `estado.json` dentro de un repositorio **privado** aparte (`fases-bt-datos`), y los informes de cada centro en `centros/` del mismo repositorio. Cada cambio queda como un commit con el usuario que lo hizo.

### Cómo funciona el usuario y la contraseña

GitHub Pages solo sirve páginas, así que cada usuario tiene en `usuarios.json` (de este repositorio) **un token de GitHub cifrado con su contraseña** (PBKDF2-SHA256 de 600 000 vueltas + AES-GCM). Al entrar, la contraseña descifra el token en el navegador. Ni los nombres de usuario ni los tokens se ven en `usuarios.json`. La lista legible de usuarios y el token de consulta están en `usuarios.json` del repositorio de datos (privado).

| Rol | Token que lleva dentro | Puede |
|---|---|---|
| Administrador | El del administrador: *Contents: Read and write* en `fases-bt-datos` **y** `fases-bt` | Todo, incluido crear usuarios |
| Consulta | Uno de solo lectura: *Contents: Read-only* en `fases-bt-datos` | Ver todo, sin cambiar nada |

## Puesta en marcha (una vez)

1. **Crea una organización gratuita** desde tu cuenta: github.com → tu foto → *Your organizations* → *New organization* → *Free*. Hace falta para tener usuarios de solo lectura (en un repositorio de cuenta personal todos los colaboradores pueden escribir).
2. **Repositorio de datos (privado)**: en la organización, *New repository* → nombre `fases-bt-datos` → **Private**. Sube el `estado.json` de la carpeta `fases-bt-datos`.
3. **Repositorio de la aplicación (público)**: *New repository* → nombre `fases-bt` → **Public**. Sube todo el contenido de esta carpeta (`index.html`, `config.json`, `.nojekyll`, `.gitignore`, `agente/`).
4. Edita `config.json` y pon el nombre real del repositorio de datos, por ejemplo `"repo_datos": "xanela-redes/fases-bt-datos"`.
5. **Activa GitHub Pages**: en `fases-bt` → *Settings* → *Pages* → *Source: Deploy from a branch* → rama `main`, carpeta `/ (root)` → *Save*. En un minuto la aplicación estará en `https://electricacantona-stack.github.io/fases-bt/`.

## Usuarios

**Primera vez (administrador):**
1. Edita tu token en github.com → *Settings* → *Developer settings* → *Fine-grained tokens* → tu token → *Edit*: en *Repository access* deja **`fases-bt-datos` y `fases-bt`**, con *Contents: Read and write*. Guarda.
2. Abre la aplicación → *Administrador: entrar con el token de GitHub* → pega el token.
3. Pestaña **Usuarios** → crea **tu usuario** como *Administrador* (con tu contraseña). Sal y entra ya con usuario y contraseña.

**Usuarios de consulta:**
1. Crea un token nuevo: *Generate new token* → *Only select repositories* → **solo `fases-bt-datos`** → *Contents: Read-only* → caducidad 1 año, por ejemplo.
2. En **Usuarios** → recuadro *Token de los usuarios de consulta* → pégalo y guarda (una sola vez).
3. Crea cada usuario con rol *Consulta* y una contraseña (botón *Generar*). Dásela en persona o por teléfono.

**Olvido de contraseña:** *Nueva contraseña* en su fila. **Cambiar la tuya** (administradores): botón *Cambiar contraseña* arriba.

**Quitar el acceso del todo:** borra al usuario y, como podría haber guardado una copia, genera en GitHub un token nuevo para su rol y borra el viejo. Después guarda el nuevo (consulta: recuadro del token; administrador: entra con el token nuevo) y pulsa *Nueva contraseña* en los usuarios de ese rol.

**Caducidad de los tokens:** cuando caduca un token, sus usuarios no pueden entrar. Genera uno nuevo y haz lo mismo que al quitar un acceso.

Usa contraseñas largas (mínimo 10 caracteres; mejor las del botón *Generar*): `usuarios.json` es público y una contraseña corta se podría adivinar probando.

## Uso diario

**Con el agente integrado (recomendado):** en el PC del agente, ejecuta una vez `agente/instalar_acceso.bat` y abre la aplicación con el acceso directo *Fases y salidas BT* del escritorio: arranca el servicio local y se cierra solo al cerrar la aplicación. La primera vez vincula la aplicación con la clave del servicio (3. Cargar datos → *Agente de descarga de este PC*). Los FTP de cada distribuidora y la carpeta de datos común se configuran en la pestaña **FTP**. Desde ahí: *Actualizar descargas ahora*, *Abrir carpeta de descargas* y cargar cualquier centro sin elegir carpetas. Detalles en `agente/LEEME.txt`.

**Sin el agente integrado:**

1. El agente (`agente/descarga_ftp.ps1`, ver `agente/LEEME.txt`) descarga los informes del FTP a una carpeta, un subcarpeta por concentrador. Lo ideal es una carpeta de red compartida o sincronizada (OneDrive/SharePoint) para que todos tengan los mismos archivos.
2. En la aplicación: **3. Cargar datos** → *Elegir carpeta* → elige el centro.
3. La pestaña **Qué datos faltan** indica qué informes faltan y cómo conseguirlos; **4. Fases** muestra los contadores por fase y el estado de carga de cada fase.

## Seguridad

- Este repositorio es **público**: no subas nunca contraseñas, `clave*.dat`, configuraciones reales del FTP ni datos de contadores (`.gitignore` ya excluye los habituales).
- La página de la aplicación es pública, pero no contiene datos: sin usuario y contraseña (o un token con acceso a `fases-bt-datos`) no se ve ningún centro. `usuarios.json` solo tiene datos cifrados; la herramienta de subida nunca lo sobrescribe.
- El historial de commits de `fases-bt-datos` es el registro de quién cambió qué y cuándo.

## Actualizar la aplicación (control de versiones)

**Automático (recomendado):** pon los archivos nuevos en tu copia local de esta carpeta, sube el número en `VERSION`, añade el apartado en `CHANGELOG.md` y haz doble clic en **`subir_a_github.bat`**. Sube todo en un commit `vX.Y.Z: resumen` y te pregunta si crear la Release. La primera vez pide un token (fine-grained, acceso a `fases-bt`, *Contents: Read and write*) y lo guarda cifrado en `token_github.dat`, que nunca se sube. No borra en GitHub los archivos que quites de la carpeta: eso se hace a mano en GitHub.

**A mano:**

1. Sustituye los archivos que cambien (`index.html`, `VERSION`, `CHANGELOG.md`, `agente/…`).
2. En *Commit changes* escribe como mensaje `vX.Y.Z: resumen del cambio` (por ejemplo `v1.10.0: botones de carga en los avisos`).
3. Para versiones cerradas: *Releases* → *Draft a new release* → etiqueta `vX.Y.Z` → copia el apartado de esa versión del CHANGELOG.
4. GitHub Pages publica la versión nueva en un minuto; la versión aparece arriba en la aplicación.
