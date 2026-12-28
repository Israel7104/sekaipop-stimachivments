# sekaipop-stimachivments
Steam Achievements for SekaiPop

Widget de escritorio para SekaiPop (Quickshell / QtQuick) que se conecta a la Web API de Steam para detectar automáticamente el juego que estás jugando y mostrar tu progreso y logros en tiempo real.

 

Características

Detección automática del juego activo en tu cuenta de Steam.

Barra de progreso con el porcentaje y total de logros desbloqueados.

Lista de logros con iconos (color para desbloqueados, gris para pendientes), nombre y descripción.

Orden inteligente: muestra primero los logros desbloqueados más recientemente.

Adaptación al tema: usa los colores, bordes y tipografía actuales de SekaiPop (host.theme).

Gestión segura de credenciales: la API Key se lee desde secrets (nunca se guarda en los ajustes ni en el repositorio).

Optimizado: solo realiza peticiones a Steam cuando el widget está visible en pantalla (host.working).

Requisitos previos

SekaiPop instalado y funcionando (con soporte para Plugins API 1).

Una Steam Web API Key: puedes generarla en steamcommunity.com/dev/apikey.

Tu SteamID64 (el número de 17 dígitos de tu perfil).

En tu perfil de Steam, asegúrate de que la privacidad de Detalles de juego esté configurada como Público (de lo contrario, la API no devolverá el juego actual ni los logros).

Instalación

Opción 1: Desde los ajustes de SekaiPop

Abre Settings > About / Update > Get plugins > From a URL.

Introduce la URL de este repositorio y pulsa instalar.

Opción 2: Instalación manual (Git)

Clona el repositorio en la carpeta de plugins de SekaiPop (la carpeta debe llamarse steam-achievements):

git clone https://github.com/TU_USUARIO/sekaipop-stimachivments.git ~/.config/sekaipop/plugins/steam-achievements

Recarga los plugins:

qs -c sekaipop ipc call plugins reload

Configuración

1. Añadir tu Steam API Key (secreto)

SekaiPop no guarda claves en los ajustes por seguridad. El plugin busca tu clave primero en la variable de entorno STEAM_API_KEY y luego en ~/.config/steam-achievements/api_key.

Método recomendado (archivo):

mkdir -p ~/.config/steam-achievements
printf '%s' TU_STEAM_API_KEY > ~/.config/steam-achievements/api_key
chmod 600 ~/.config/steam-achievements/api_key

Importante: Escribe la clave en texto plano, sin comillas y sin saltos de línea extra.

Recarga los secretos para que SekaiPop detecte el archivo:

qs -c sekaipop ipc call plugins reload

Método alternativo (variable de entorno): Exporta STEAM_API_KEY antes de iniciar SekaiPop (requiere reiniciar el shell):

export STEAM_API_KEY="TU_STEAM_API_KEY"

2. Configurar tu SteamID64 y preferencias

Puedes hacerlo de forma visual en Settings > Desktop > Plugins > Steam Achievements o por terminal:

qs -c sekaipop ipc call plugins set steam-achievements steamId TU_STEAMID64

En los ajustes podrás cambiar:

SteamID64 (steamId): tu identificador de 17 dígitos.

Idioma (language): spanish o english.

Actualizar cada (refreshSeconds): intervalo de consulta (15 a 300 segundos).

Logros visibles (maxShown): cantidad de logros en la lista (3 a 10).

En esa misma pantalla podrás verificar si SekaiPop encontró correctamente tu apiKey y desde qué ruta (nunca se muestra el valor).

Uso

Haz clic derecho en el escritorio y selecciona Edit Desktop.

Añade Steam Achievements desde la estantería de widgets.

Colócalo donde prefieras y cierra el modo de edición.

Cuando inicies un juego en Steam, el widget se actualizará automáticamente. También incluye un botón de refresco manual en la esquina superior derecha.

Comandos útiles

# Ver estado del plugin (y si hubo algún error al cargar)
qs -c sekaipop ipc call plugins list

# Recargar plugin y volver a leer archivos de secretos
qs -c sekaipop ipc call plugins reload

# Abrir directamente los ajustes de este plugin
qs -c sekaipop ipc call plugins settings steam-achievements

# Restablecer posición si queda fuera de la pantalla
qs -c sekaipop ipc call plugins resetPosition steam-achievements

Actualizar o desinstalar

Actualizar: si lo instalaste manualmente, ejecuta git pull dentro de ~/.config/sekaipop/plugins/steam-achievements y luego qs -c sekaipop ipc call plugins reload.

Desinstalar: elimina la carpeta ~/.config/sekaipop/plugins/steam-achievements. Si quieres borrar también tus ajustes guardados, elimina ~/.local/state/sekaipop/plugins/steam-achievements.json.

Estructura del plugin

steam-achievements/
├── plugin.json   # Manifiesto, ajustes y declaración de secretos
├── Service.qml   # Lógica de conexión y polling con la Steam Web API
└── Widget.qml    # Interfaz del widget de escritorio

Aviso de confianza

Como cualquier plugin de SekaiPop, su código QML se ejecuta con los mismos permisos que el shell (no hay sandbox). Revisa siempre el código antes de instalar plugins de terceros.