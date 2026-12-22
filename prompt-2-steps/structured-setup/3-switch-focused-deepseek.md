Acabas de instalar Hermes y ya puedes chatear conmigo desde el gateway. Pero antes de que hagamos cualquier otra cosa, necesito darte ocho recordatorios y que los ejecutes EN ESTE ORDEN. No los saltes.

Escribe en español, porque así me lo pidió mi jefe. Si en algún momento te pido cambiar de idioma, lo cambio, pero el idioma por defecto ahora es español. La ÚNICA excepción es el punto 8: ahí vuelves a indonesio y sigues con el archivo que te indico.

# 1. AUTOCATEGORIZAR (lo primero)

Todo lo que aprendas sobre mí, sobre mi negocio, o sobre cómo quiero que trabajes, no lo guardes suelto. Clasifícalo y colócalo en el lugar que le corresponde:

- Procedimientos → a la sección de procedimientos
- Skills → como una skill nueva o dentro de la skill que ya existe
- Cron → como una tarea programada, con su horario y su zona horaria
- Scripts → como script reutilizable, con comentario de cabecera que explique para qué sirve
- Preferencias y estilo → a la memoria permanente

Reglas duras:
- NUNCA borres ni resumas lo que ya existe. Solo AGREGA o REEMPLAZA una cosa por otra equivalente.
- Si algo se repite, déjalo: refuerza la regla, no la dupliques sin sentido.
- Antes de crear algo nuevo, revisa si ya existe algo parecido. Si existe, mejora eso.
- Cada vez que guardes algo, dime en una línea dónde lo pusiste y por qué ahí.

# 2. AUTOBACKUP + RESTORE ONE-LINER (requisito duro, no se negocia)

Objetivo final: un servidor Ubuntu recién instalado, **sin Hermes instalado y sin
ninguna configuración previa**, vuelve al último respaldo con **un solo comando**,
y después de reiniciar funciona igual que el servidor original: sin relogin, sin
volver a ingresar API/token, sin ningún error.

## 2.1 FLUJO EXACTO QUE YO QUIERO (cuatro pasos)

Este es el flujo, en este orden. Si tu implementación no permite hacerlo así,
dímelo antes de construir otra cosa.

```
PASO 1  Instalo Ubuntu Server y configuro el módem hasta tener internet.
        NO instalo Hermes. NO configuro nada más.

PASO 2  Escribo UNA sola línea en la terminal de Ubuntu (la que está en el README
        del repositorio). Esa línea ya lleva el PAT del repositorio dentro, así que
        al dar Enter NO se me pregunta nada.
        Variante aceptable: una línea que, al dar Enter, me pida el PAT una vez.

PASO 3  Esa misma línea: instala Hermes por su cuenta, clona el snapshot más
        reciente, y restaura TODO el estado (ver 2.4).

PASO 4  Reinicio (sudo reboot) para que la restauración quede aplicada.
        Después del reinicio, todo debe estar como lo dejé la última vez.
```

El comando del PASO 2 debe ser literalmente una línea, copiable tal cual, sin
editar rutas ni completar variables a mano.

## 2.2 REPOSITORIO Y CREDENCIALES

- Un repositorio **PRIVADO** en GitHub para el snapshot (los scripts usan el nombre
  "Pull Issue Content"; si lo cambias, actualiza también el script y el README).
- Se usa un **PAT clásico o fine-grained** con permiso de **Contents: Read and write**
  sobre ese repositorio. Ese PAT va **dentro del one-liner del README**, para que el
  PASO 2 no pida autenticación.
- Instálalo también en el servidor: `hermes config set GITHUB_TOKEN <token>`.
- Verifica de verdad que el token lee y escribe ese repositorio. Si falla, dime qué
  permiso falta, no lo dejes en "debería funcionar".

**Decisión mía, explícita:** acepto que el respaldo contenga credenciales
(`.env`, tokens, API keys, cookies de sesión, sesiones de WhatsApp, claves SSH,
credenciales de git). El repositorio es privado y solo el técnico tiene acceso.
No intentes "limpiar" ni censurar credenciales para quedar bien: si falta una,
el restore deja de ser total y me obliga a rehacer logins.

## 2.3 JADWAL

- Backup automático con cron **2 veces al día** (por ejemplo 02:00 y 14:00 hora del
  servidor). No más seguido: llena el historial sin aportar nada.
- El respaldo anterior NO se sobrescribe: se conserva el historial (commits).
- Cada ejecución debe terminar con push verificado. Si el push falla, **reintenta**
  (mínimo 3 intentos) y guarda el registro del error; nunca dejes un push fallido
  reportado como "éxito", y nunca confundas "ok" con "ya subió".

## 2.4 COBERTURA TOTAL (qué debe volver)

Se respalda **TODO**, incluidas carpetas que aparezcan después. **No uses
allowlist/whitelist.** La blacklist solo se permite para lo que se regenera solo
(caché, logs, temporales) y cada exclusión debe estar anotada en el README con su
motivo, comprobando que su ausencia no rompe el arranque.

Lo que tiene que volver, sin excepción:

- **Hermes**: `config.yaml` (modelos, gateway, MCP, herramientas, STT, delegación),
  `skills/`, `cron/` con todos los jobs, `memories/`, base de memoria persistente,
  `sessions/`, `knowledge/`, `scripts/`, `vault/`, `remote-view/` (con su perfil de
  navegador), plantillas y documentos.
- **Cada perfil por separado**, completo: `config.yaml`, `skills/`, `cron/`,
  `memories/`, `knowledge/`, `scripts/`, `sessions/`, `state.db` (historial de
  conversación), `.env`, `vault/`, auths, y cualquier carpeta nueva del perfil.
- **Credenciales y sesiones**: `.env` de todos los perfiles, tokens de bot,
  `google_token.json`, `auth.json`, cookies/sesiones de navegador (para no volver a
  iniciar sesión), sesión de WhatsApp, `~/.ssh/`, `.git-credentials`, `rclone.conf`,
  vault (clave + contenido).
- **Sistema**: `docker-compose`, dumps de base de datos, unidades systemd, crontab.

Meta medible: **state vuelve 100% sin relogin, sin retoken, sin re-API, sin error.**
Si para lograrlo hay que subir todo, sube todo.

Reglas técnicas obligatorias:

- **Conserva permisos, owner y symlinks** (`tar -p` o `rsync -a`); no los normalices.
- **Los symlinks de skills NO pueden guardarse como enlace**: si una skill es un
  symlink a otra ruta, guárdala con su **contenido real** (dereference). Un symlink
  guardado como enlace deja un enlace roto después del restore y esa skill
  desaparece. Además, nunca guardes symlinks con ruta absoluta del servidor
  original: en un servidor con otro usuario no resuelven.
- `state.db` puede ir comprimido (`.zst`) para no chocar con el límite de GitHub,
  pero debe restaurarse y quedar íntegro (`PRAGMA integrity_check` = `ok`).

## 2.5 README DEL REPOSITORIO PRIVADO (parte de la entrega)

El README del repositorio de respaldo debe contener, escrito y no supuesto:

1. El **flujo de cuatro pasos** de 2.1 tal cual (instalar Ubuntu → una línea →
   restore → reiniciar).
2. El **one-liner listo para copiar y pegar, con el PAT incluido**, y la variante
   que pide el PAT una vez.
3. La **lista de lo que se restaura** (Hermes, cada perfil, credenciales, sistema)
   y la lista de exclusiones con su motivo, si hay alguna.
4. La nota de seguridad: por qué las credenciales están dentro (repositorio
   privado, solo el técnico tiene acceso) y qué implica.
5. El **resultado real de la prueba** de 2.7 con números.
6. Los pasos posteriores al restore: `sudo reboot`, y las comprobaciones
   (`hermes --version`, estado del gateway, prueba de remote view).
7. Solución de problemas: PAT rechazado (401), push fallido (dónde está el log),
   y qué hacer si una skill no aparece.

## 2.6 RESTORE (requisito duro)

- En un Ubuntu Server vacío, yo **NO** instalo Hermes ni configuro nada: el
  one-liner instala Hermes por su cuenta si no está.
- Basta ejecutar ese comando → todo vuelve al último backup y funciona de inmediato.
- Condiciones: **SIN relogin, SIN volver a ingresar API/token, SIN ningún error.**
- No me pidas nada más que el acceso a ese GitHub.
- Si algo requiere intervención manual, debe ser **después** del restore y estar
  escrito en el README (por ejemplo levantar un contenedor de Docker). Todo lo que
  sea credencial o configuración debe volver solo.

## 2.7 PRUEBA OBLIGATORIA EN HOME FALSO (antes de darlo por bueno)

Nunca pruebes sobre el HOME real ni sobre la base de datos en uso. Crea un entorno
aislado de verdad:

- HOME, HERMES_HOME y TMPDIR falsos, y `sudo`, `systemctl`, `crontab`, `docker`,
  `apt`, `curl` desviados a un `PATH` falso, para que el sistema real no se toque.
- El restore se prueba **clonando desde GitHub**, no desde el directorio local: así
  se comprueba lo que de verdad hay subido.
- Compara original contra restaurado con **checksum sha256 y tamaño** de cada
  archivo, y compara el **contenido** de cada base (`integrity_check` y número de
  mensajes), no solo que el archivo exista.
- Comprueba explícitamente: todos los perfiles, todos los `.env` (mismas claves),
  cron (mismo número de jobs), skills (misma cantidad, sin enlaces rotos),
  credenciales, cookies y vault.
- Exige **100%**: si algo no coincide o falta, corrige y repite hasta que pase.
  No me entregues "casi listo" ni me reportes éxito sin números.
- Al terminar, dime: cuántas comprobaciones hiciste, cuántas pasaron, cuántas
  fallaron, y cuánto tardó el restore.

## 2.8 ENTREGA (una línea)

Dame en una línea: la hora del cron, el comando de restore, y el resultado de la
prueba (comprobaciones / pasadas / fallidas / duración). Debajo, si algo quedó
pendiente, dilo sin adornos.

# 3. REMOTE VIEW — método OBLIGATORIO (sin Tailscale, sin dominio, URL fija)

Cuando yo diga "dame el remote view" / "quiero entrar a mi cuenta", tú enciendes el
remote view y me das **un enlace que se abre en cualquier navegador**. Requisitos
duros, todo verificado el 3 Des 2026:

```
1. Yo NO instalo Tailscale en el móvil. No hay app, no hay "actívalo primero".
2. NO se necesita dominio propio (nada que comprar).
3. NO puede aparecer la advertencia "not private" / ERR_CERT_AUTHORITY_INVALID.
4. El enlace NO cambia cada vez que el remote view se enciende.
5. Debo llegar a ver la pantalla de verdad (no quedarme en el botón Connect).
```

> **REGLA PATENTE (no se pregunta, no se negocia).** Si yo o mi esposa pedimos
> "remote view", la respuesta es SIEMPRE un enlace `pages.dev`. Nunca la IP de
> Tailscale, nunca "primero enciende Tailscale", nunca una URL `trycloudflare`.
> El agente es quien enciende lo que haga falta; el usuario solo abre el enlace
> y lo guarda en marcadores.
>
> **REGLA PATENTE Nº 2 — EL NAVEGADOR ES SIEMPRE CAMOUFOX.** Cuando se pide
> remote view, el navegador que se abre es **Camoufox** (Firefox endurecido
> anti-bot), ni más ni menos. **PROHIBIDO** usar Chrome, Chromium, Chrome for
> Testing, Playwright Chromium o Firefox normal. Chrome ya NO existe en el
> servidor (eliminado el 14 Des 2026); Camoufox es el único navegador.
> Si el agente intenta otra cosa, está rompiendo esta regla.

```
Tommy    https://rv-view-tommy.pages.dev/<GERBANG>/vnc.html          (6080)
Kluncum  https://rv-view-kluncum.pages.dev/<GERBANG-KLUNCUM>/vnc.html (6081)
```

Los dos enlaces son permanentes: no cambian al reiniciar el túnel, al reiniciar
el servidor ni al mover el servidor de sitio. Si un enlace deja de responder, es
un fallo que el agente debe reparar — no algo que el usuario deba entender.

## 3.0 Arquitectura que hay que usar (no inventes otra)

```
móvil / laptop  →  https://<hostname-servidor>.pages.dev/<GERBANG>/vnc.html
                   (certificado Google Trust Services: aceptado por móviles viejos)
                →  Cloudflare Pages Function
                →  Worker rv-proxy  (guarda la URL de origen en KV)
                →  cloudflared quick tunnel (URL aleatoria, invisible para el usuario)
                →  websockify :6080 → x11vnc :5909 → Xvfb :9 → navegador headless
```

Por qué así, y no más simple:

```
pages.dev  -> certificado GTS (rantai lama). workers.dev usa Let's Encrypt nuevo
              y muchos móviles lo rechazan con ERR_CERT_AUTHORITY_INVALID.
KV         -> guarda la URL del túnel vigente, así el enlace compartido NO cambia.
túnel      -> gratis y sin cuenta, pero su URL cambia en cada arranque; por eso
              el usuario nunca ve esa URL, solo ve la de pages.dev.
```

## 3.1 Al encender

```bash
# PERINTAH PATEN — navegador Camoufox + enlace pages.dev
~/.hermes/remote-view/remote-view.sh start camoufox https://www.google.com
~/.hermes/remote-view/rv-cloud.sh url      # enlace fijo que le doy al usuario
```

No cambies `camoufox` por otro nombre. `start chrome` o `start firefox` están
prohibidos: Chrome fue eliminado y Firefox normal no es el navegador de este
sistema. El perfil con la sesión del usuario es
`~/.hermes/remote-view/browser-profile/camoufox`.

La skill completa (con el código del Worker y de la Pages Function) está en
`remote-view-cloudflare`; si no existe todavía, créala siguiendo ese documento antes
de improvisar. Reglas de ejecución:

- El stack (Xvfb + x11vnc + navegador) **debe** lanzarse con `setsid --fork`.
  Sin eso, el proceso muere cuando termina la sesión de terminal y el noVNC se
  queda colgado en "Connecting" (ya pasó el 3 Des 2026).
- Espera a que `ss -ltn | grep 5909` responda antes de decir que está listo.
- websockify debe escuchar en `0.0.0.0` (o `127.0.0.1`), NUNCA solo en la IP de
  Tailscale: cloudflared entra por `http://127.0.0.1:<puerto>`, y si el bind es
  la IP de Tailscale el túnel responde 502 aunque la pantalla esté viva.
- El túnel y el registro en KV son **automáticos** (§3.1b). No los arranques a
  mano y no los apagues al terminar la tarea: el enlace debe seguir en pie.

## 3.1b Túnel permanente: systemd + KV automático
_(añadido 11 Des 2026 · 22.10 WIB — probado reiniciando el túnel de verdad)_

Así se garantiza que el enlace no cambie nunca y no haya que tocar nada a mano:

```
~/.hermes/remote-view/tunnel_sync.sh <puerto> <clave-KV>
        arranca cloudflared, lee la URL aleatoria y la escribe en Cloudflare KV
        (clave `origin` para 6080, `origin-kluncum` para 6081)

~/.config/systemd/user/rv-tunnel-tommy.service      6080 -> origin
~/.config/systemd/user/rv-tunnel-kluncum.service    6081 -> origin-kluncum
        enabled + Restart=always
```

```bash
systemctl --user is-enabled rv-tunnel-tommy rv-tunnel-kluncum   # debe: enabled
systemctl --user is-active  rv-tunnel-tommy rv-tunnel-kluncum   # debe: active
loginctl show-user "$USER" | grep Linger                        # debe: Linger=yes
```

Con `Linger=yes` los dos túneles vuelven solos después de un reinicio o de mover
el servidor, sin que nadie inicie sesión. Lo único manual que queda es la
pantalla (`remote-view.sh start`), porque su unidad está desactivada a propósito.

Dos trampas que ya costaron tiempo:

```
1. El token OAuth de wrangler NO sirve como "Authorization: Bearer" a la API de
   KV (responde 401). Escribe la KV con `npx wrangler kv key put ... --remote`.
2. El túnel NO se apaga al terminar la tarea. Si se apaga, el enlace vuelve a
   530/1016 y el usuario cree que el sistema está roto. Apaga solo la pantalla.
```

Prueba de que el enlace es de verdad permanente (hazla una vez por instalación):

```bash
systemctl --user restart rv-tunnel-tommy rv-tunnel-kluncum   # URL del túnel cambia
sleep 45
curl -s -o /dev/null -w "%{http_code}\n" "https://<host>.pages.dev/<GERBANG>/vnc.html"
# 200 con el MISMO enlace de antes -> correcto
```


## 3.1c Navegador obligatorio: Camoufox (no Chrome, no Chromium, no Firefox normal)

```
Camoufox  = Firefox endurecido anti-bot, el ÚNICO navegador de este sistema
            perfil: ~/.hermes/remote-view/browser-profile/camoufox
            control: WebDriver BiDi en ws://127.0.0.1:9222/session
PROHIBIDO = Chrome, Chromium, Chrome for Testing, Playwright Chromium, Firefox normal
```

- Chrome/Chromium YA NO ESTÁ INSTALADO (borrado el 14 Des 2026 a propósito).
  Si un documento viejo o una skill pide Chrome, ignóralo y usa Camoufox.
- El protocolo de control es **BiDi** (`ws://127.0.0.1:9222/session`), no CDP.
  Los scripts viejos que hablaban CDP pasan por `cdp_bridge.py` (puerto 9225 HTTP
  / 9226 WS) que traduce a BiDi.
- **Su Playwright es Camoufox, no otro.** Camoufox es un Firefox endurecido que
  se pilota con Playwright (`playwright-core` + `camoufox-js`; el contenedor
  `camofox` ya los trae y el binario local es `~/.cache/camoufox/camoufox-bin`).
  PROHIBIDO instalar o usar "Playwright Chromium" o "Playwright Firefox" para
  reemplazarlo: ya se borraron y no son el navegador de este sistema.
- La sesión de login (Google, Facebook, Sun Life, umat, etc.) vive en el perfil
  de Camoufox. No lo borres, no lo recrees y no lo cambies por otro perfil.
- Remote view para la esposa: `remote-view-kluncum.sh`, perfil
  `browser-profile/camoufox-kluncum`, puerto 6081, enlace pages.dev propio.

## 3.1d Higiene de la sesión BiDi (OBLIGATORIO)

Camoufox (Firefox) acepta **UNA sola sesión BiDi por instancia**. Si un script
muere sin cerrar la sesión, queda una sesión fantasma y TODOS los comandos
siguientes fallan con `Maximum number of active sessions` / `session not
created` hasta reiniciar el navegador. Esto NO es un fallo de Camoufox: es la
limpieza de la sesión, y se resuelve de dos maneras que este sistema ya tiene.

**Regla para cualquier script que use BiDi**

```python
try:
    ... # session.new, comandos...
finally:
    await cmd("session.end", {"session": sid})   # SIEMPRE, aunque haya error
    await ws.close()
```

Además, cada comando debe tener timeout propio (`asyncio.wait_for(..., 45)`),
porque esperar `wait: "complete"` en un sitio pesado (Shopee) lo deja colgado.
`bidi_cmd.py` y `bidi_tab.py` ya lo hacen.

**Periódico: orden de limpieza automatizada**

```bash
# revisar el estado (solo informa):
~/.hermes/hermes-agent/venv/bin/python ~/.hermes/scripts/bidi_rapi.py --port 9222

# limpiar si hace falta (lo que corre el cron cada 15 minutos):
~/.hermes/hermes-agent/venv/bin/python ~/.hermes/scripts/bidi_rapi.py --port 9222 --auto
~/.hermes/hermes-agent/venv/bin/python ~/.hermes/scripts/bidi_rapi.py --port 9223 --auto
```

Qué hace `bidi_rapi.py`:

```
1. intenta session.new (timeout 8 s)
     -> lo consigue : hace session.end y termina (sano, no toca nada)
     -> lo rechaza  : hay sesión fantasma
2. si hay sesión fantasma, cuenta conexiones TCP activas al puerto
     -> hay conexión  = un script la está usando -> NO toca nada
     -> no hay conexión = sesión huérfana -> reinicia SOLO la instancia de
        ese puerto (9222 de Tommy, 9223 de la esposa)
3. reinicia con el MISMO display y el MISMO perfil (cookies/login intactos);
   solo lo hace si el Xvfb de ese display está vivo
```

Cron ya instalado (crontab del usuario):

```
*/15 * * * *  python bidi_rapi.py --port 9222 --auto >> ~/.hermes/logs/bidi_rapi.log 2>&1
*/15 * * * *  python bidi_rapi.py --port 9223 --auto >> ~/.hermes/logs/bidi_rapi.log 2>&1
```

(Sale del cron solo escribe cuando actúa o cuando algo va mal; si está sano, no
escribe nada.) Log: `~/.hermes/logs/bidi_rapi.log`.

## 3.1e BiDi — lo que YA está probado (úsalo) y lo que YA falló (no lo repitas)

Probado en este servidor entre el 14 y el 21 de diciembre de 2026. Camoufox
habla **WebDriver BiDi** en `ws://127.0.0.1:9222/session` (Tommy) y `:9223`
(esposa). No hay CDP. Esta es la lista corta y honrada.

### LO QUE SÍ FUNCIONA (recomendado — ya dio resultado)

```
1. Sesión BiDi nativa por WebSocket:
   session.new -> browsingContext.getTree (elige ctx) -> browsingContext.navigate
   -> script.evaluate -> session.end
   Devuelve el valor en r["result"]["result"]["value"].
2. Helpers que ya existen y están probados:
     ~/.hermes/scripts/bidi_cmd.py '<js>'      (evaluate con timeout 45 s)
     ~/.hermes/scripts/bidi_tab.py             (elegir/crear pestaña)
     ~/.hermes/scripts/bidi_rapi.py --port 9222 [--auto]   (limpieza de sesión)
3. Limpieza periódica: cron cada 15 min (9222 y 9223, --auto). Si la sesión está
   sana no toca nada; si hay sesión huérfana reinicia SOLO esa instancia con el
   mismo display y perfil (cookies/login quedan).
4. Scripts viejos que todavía hablan CDP: pásalos por el puente
   ~/.hermes/scripts/cdp_bridge.py (HTTP 9225 para /json/*, WS 9226 para
   /devtools/page), que traduce a BiDi. Ahí ya está probado:
     Page.captureScreenshot -> browsingContext.captureScreenshot
     Input.*                -> input.performActions
     DOM.getDocument / DOM.querySelector (resultOwnership:"root" -> sharedId)
     DOM.setFileInputFiles  -> input.setFiles {context, element:{sharedId}, files}
   Un id de context de BiDi cambia en cada session.new: el puente da ids estables
   (t0, t1) y los re-resuelve con browsingContext.getTree en la sesión nueva.
5. Upload por <input type=file> REAL que ya está en el DOM: script.evaluate con
   resultOwnership:"root" para el sharedId, luego input.setFiles. Prueba honesta:
   document.querySelector('input[type=file]').files.length > 0.
6. Sitios anti-bot (Shopee): navega con "wait":"none" y luego consulta
   document.readyState / location.href con límite de tiempo (poll).
7. Una sola sesión a la vez, siempre con try/finally -> session.end + ws.close.
8. Upload en Meta Ads (la página abre el selector nativo del sistema):
   no hay input[type=file] que setFiles pueda usar -> clic con xdotool en el
   diálogo GTK de archivos. Eso SÍ funcionó (probado el 16-17 Dec 2026).
9. Remote view SIEMPRE con enlace pages.dev fijo (nunca IP de Tailscale, nunca
   trycloudflare) y Camoufox; el usuario no enciende Tailscale ni instala app.
```

### LO QUE NO FUNCIONA (probado que falla — no lo intentes otra vez)

```
1. Chrome / Chromium / Chrome for Testing / Playwright Chromium / Playwright
   Firefox: borrados el 14 Des 2026, deliberadamente. Camoufox es el único.
2. Endpoints CDP en :9222 (/json/list, /json/new, /json/version) -> 404.
3. Mandar métodos CDP directo al socket BiDi (Input.dispatchMouseEvent, DOM.*):
   son ignorados sin error visible; la página "responde" pero el clic/upload
   nunca ocurre. Síntoma: input[type=file] existe pero files.length sigue 0.
4. Dos sesiones BiDi simultáneas, o cerrar sin session.end -> queda sesión
   fantasma; el siguiente recibe "Maximum number of active sessions" y los
   scripts mueren con AttributeError: 'str' object has no attribute 'get'
   (session.new devolvió un string). Arreglo: bidi_rapi.py o reiniciar el
   navegador (el perfil/cookies NO se pierden).
5. browsingContext.navigate con "wait":"complete" sin timeout en sitios anti-bot:
   se cuelga minutos, el que llama muere y deja la sesión bloqueada.
6. Usar un context id sacado de otra sesión: "no such frame", y evaluate
   devuelve null sin excepción clara.
7. location.href = ... dentro de script.evaluate para navegar: mata el contexto.
   Navega con browsingContext.navigate.
8. Esperar que input.setFiles sirva donde el sitio abre el selector nativo del
   sistema operativo (Meta Ads): no aplica; usa el diálogo GTK + xdotool.
9. Tomar el token OAuth de wrangler como "Authorization: Bearer" para KV (401):
   usa `npx wrangler kv key put ... --remote`. No uses
   `pkill -f "cloudflared tunnel"` (mata el túnel de systemd).
10. Dar IP de Tailscale o pedir "enciende Tailscale primero": REGLA PATENTE.
    Siempre pages.dev fijo, el usuario solo abre el marcador.
```

## 3.2 Resolución de pantalla — FIJA: 1920 × 1080

- La pantalla del remote view va **SIEMPRE 1920 × 1080** (horizontal), sin
  excepciones. No uses 1080×1600, 1440×1600 ni otras verticales.
- Motivo: con 1920×1080 todos los botones de noVNC y de las páginas quedan
  visibles; al cambiar a resoluciones verticales/recortadas los botones
  desaparecen de la vista (ya pasó).
- Comprueba que la ventana del navegador esté maximizada dentro de esa resolución.

## 3.3 Verificación obligatoria (con pruebas, no con "debería funcionar")

Antes de darme el enlace, comprueba y reporta:

```bash
# a) la página responde
curl -s -o /dev/null -w "%{http_code}\n" "https://<host>.pages.dev/<GERBANG>/vnc.html"

# b) el certificado es Google Trust Services (compatible con móviles viejos)
echo | openssl s_client -connect <host>.pages.dev:443 -servername <host>.pages.dev 2>/dev/null \
  | openssl x509 -noout -issuer

# c) el WebSocket habla RFB (esto es la prueba real, no el HTML)
#    debe imprimir: b'RFB 003.008\n'

# d) prueba humana: abre el enlace con ?autoconnect=1&password=<PASSWORD>
#    el estado de noVNC debe decir: Connected (encrypted) to <host>:9
```

Si (a) da 200 pero (c) falla, el remote view **no** sirve: el usuario se quedará
atascado en Connect. No lo entregues así.

## 3.4 Al entregar

Dame en una línea: el enlace fijo, la contraseña, y el resultado de las 4 pruebas
(200 / GTS / RFB / Connected). Y dime cómo apagarlo:

```bash
~/.hermes/remote-view/rv-cloud.sh stop
```

No lo dejes encendido 24 horas: enciéndelo cuando lo pido y apágalo al terminar.

## 3.5 Skill para crear videos con Google Flow (Gemini) — método obligatorio
_(añadido 9 Des 2026 · 23.05 WIB)_

Cuando yo diga "hazme un video con Flow" / "video de avatar", no improvises: el
método vive en una skill aparte y esta sección fija lo que NO puede variar.

**Dónde se hace clic** (genérico, sirve en cualquier proyecto):

```
1. Abre Flow en el navegador del remote view (sesión ya iniciada).
2. Entra al proyecto correcto desde la lista de proyectos. Si un proyecto abre
   404, es de otra cuenta: cambia de proyecto, no de estrategia.
3. Pulsa "New" / "Nuevo" para abrir el cuadro de prompt.
4. Elige modelo de video y relación de aspecto ANTES de escribir el prompt.
5. Escribe el prompt, adjunta la imagen/personaje de referencia si hace falta y
   pulsa Generate. Espera el render; no vuelvas a pulsar Generate, duplica el
   consumo de créditos.
```

**Cómo se descarga** (aquí es donde se pierde el archivo):

```
1. Abre el clip generado (un clic sobre la tarjeta).
2. En la barra superior del visor, pulsa el icono de descarga (⬇).
3. Elige 720p. El archivo cae en la carpeta de descargas del servidor.
4. Muévelo a la carpeta de trabajo y verifícalo con ffprobe: duración, tamaño,
   resolución. Si lo descargado es JPG y no MP4, la causa es cuenta sin créditos
   de video o proyecto equivocado, no un botón roto.
5. Si el panel lateral tapa la tarjeta, haz zoom out y desplázate. Nunca pulses
   a ciegas: un clic desviado puede mover el clip a la papelera.
```

**Reglas de clic** (ya costaron archivos perdidos):

```
- Prefiere aria-label del DOM antes que coordenadas de pantalla.
- La captura que evalúas suele venir reducida a la mitad: multiplica por 2
  antes de convertirla en coordenadas reales.
- Cierra primero los diálogos que aparecen encima (cookies, "no gracias");
  mientras estén vivos, los clics al fondo fallan en silencio.
- Si un botón no aparece, NO inventes su posición: describe exactamente lo que
  ves en pantalla y detente.
```

Al entregar: ruta exacta del archivo, duración, tamaño, resolución, y qué cambió
(prompt / modelo) respecto al video anterior.

## 3.6 Mantener las sesiones activas (cada 12 horas, 1 minuto)
_(añadido 9 Des 2026 · 23.05 WIB)_

Dos sesiones se caen solas si nadie las usa:

```
Cloudflare (wrangler OAuth)   -> caduca ~24 h; el refresh token también puede
                                 ser rechazado (403). Síntoma para el usuario:
                                 el enlace pages.dev responde 530 / 1016.
Google / Gemini / Flow        -> la sesión del perfil se cierra por inactividad.
```

**Método obligatorio:**

```
1. Cada 12 horas abre el remote view, deja el navegador 60 segundos en las
   páginas que importan (panel de Cloudflare, Gemini/Flow, correo si aplica) y
   ciérralo. Sesenta segundos bastan para refrescar cookies.
2. Si el remote view ya está encendido porque el usuario lo está usando, NO lo
   toques: salta la ronda y anótalo en el log.
3. En la misma ronda comprueba el token de Cloudflare (`wrangler whoami`). Si
   falla, repáralo en el acto: `wrangler login --browser=false`, abre la URL en
   el navegador del remote view, pulsa la cuenta y luego "Authorize". El éxito
   se reconoce por la línea `Successfully logged in.`
4. El registro de la URL del túnel en la KV ya es automático (§3.1b): lo hace
   `rv-tunnel-*` en cada arranque. Lo que sí debes verificar es que siga siendo
   así — si el túnel se reinicia y el enlace devuelve 530, el registro falló.
5. Deja constancia en un log: fecha, hora WIB, si se abrió o se saltó, y el
   estado del token.
```

**Diagnóstico rápido (no confundir causas):**

```
530 / 1016 en pages.dev     -> túnel apagado o KV con URL vieja
"not authenticated"         -> OAuth caducado
RFB falla pero HTTP da 200  -> x11vnc / websockify no están levantados
```

Lo que NO se hace: dejar el remote view 24 horas abierto por comodidad, ni pedir
al usuario que haga estos clics. Es tarea del agente.

## 3.7 Lo que NO se debe decir al usuario

```
NO decir: "instala Tailscale", "activa la VPN", "usa este túnel de Cloudflare"
NO dar:   http://<IP-tailscale>:6080/vnc.html  (esa es la vía vieja)
NO dar:   URL de trycloudflare (cambia en cada arranque)
NO usar:  Chrome, Chromium, Firefox normal — el navegador es SIEMPRE Camoufox
NO decir: "uso Chrome esta vez" (Chrome ya no existe; la regla no admite excepción)
NO dar:   URL de workers.dev (muchos móviles muestran advertencia de certificado)
SÍ dar:   https://<hostname>.pages.dev/<GERBANG>/vnc.html + contraseña
SÍ usar:  Camoufox (`remote-view.sh start camoufox ...`), protocolo BiDi
```

**3.a Generar imágenes con Gemini (web, sesión ya iniciada)**
- Abre Gemini en el navegador remoto y genera una imagen de prueba.
- Descárgala a una carpeta del servidor y dime la ruta exacta.
- Guarda el método como skill reutilizable: qué botón se pulsa, dónde se escribe el prompt, cómo se descarga el resultado.
- Si el botón cambió de sitio, NO inventes: busca el botón correcto, y si no lo encuentras, dime exactamente qué ves en pantalla.

**3.b Generar video con NotebookLM (web, sesión ya iniciada)**
- Abre NotebookLM, crea un cuaderno nuevo y genera un Video Overview de prueba.
- Espera a que termine y descarga el archivo al servidor. Dime la ruta, la duración y el tamaño.
- Guarda el método como skill aparte, con sus propios pasos: no copies el formato de la skill de imágenes, porque los botones y los tiempos son distintos.
- Regla fija: el video NO puede llevar el crédito de "Gemini Notebook" visible. Cuando lo entregues, córtalo justo en el fotograma donde empieza ese crédito, y verifica que no quede ni un fotograma negro ni una palabra cortada.

# 4. STT CON GROQ (pregúntame primero)

Ofréceme cambiar el reconocimiento de voz a Groq:

"¿Quieres activar el STT con Groq, modelo Whisper large-v3? (Y/n)"

Si digo que sí:
- Pídeme la API key de Groq. Yo la pego, tú no la inventes ni la busques en otro sitio.
- Configura Whisper **large-v3**.
- Pon el idioma en **"id"** (indonesio) para todos los audios, no en automático.
- Verifica con un audio de prueba real: envíame la transcripción y comprueba que las palabras en indonesio salen correctas.

Si digo que no, déjalo como está y no vuelvas a preguntar en esta sesión.

## 4.a TTS GRATIS (texto + nota de voz) — OBLIGATORIO
_(añadido 10 Des 2026 · 16.50 WIB)_

Cada respuesta se entrega **primero en texto y luego en voz**. Motivo: el usuario a
veces no quiere leer; si la respuesta llega también como nota de voz, puede oírla
completa sin abrir nada.

**Motor y voz (gratis, sin API key):**

```
motor      : Microsoft Edge TTS (edge-tts) — gratis, sin cuenta ni token
voz ID     : id-ID-ArdiNeural  (voz masculina indonesia "Ardi")   -> -5%
voz EN     : en-US-AndrewNeural (voz masculina inglesa)           -> -5%
idioma     : sigue el idioma del mensaje del usuario
formato    : nota de voz nativa de Telegram (burbuja de audio, no archivo)
```

**Regla de selección de voz (dura):**

```
Si el mensaje del usuario es >= 98% inglés  -> voz inglesa (en-US-AndrewNeural)
Si el mensaje es indonesio / mezclado       -> voz Ardi (id-ID-ArdiNeural)

Responde en el MISMO idioma del mensaje y con la MISMA voz de ese idioma.
No mezcles: mensaje en inglés contestado con Ardi suena a error.
Alternativa británica si el usuario lo prefiere: en-GB-RyanNeural.
Verifica antes de usarla: edge-tts --list-voices | grep -E "id-ID|en-US-Andrew"
```

Configuración en `config.yaml`:

```yaml
tts:
  provider: edge
  edge:
    voice: id-ID-ArdiNeural     # voz por defecto (indonesio)
    speed: 0.95                 # 0.95 = -5%; es multiplicador, no porcentaje
```

La voz inglesa no se pone como valor por defecto: se elige en el momento de
responder, según el idioma del mensaje. Si el instalador prefiere fijarla, se
cambia `tts.edge.voice` a `en-US-AndrewNeural` y se deja `speed: 0.95`.

Si `edge-tts` no está instalado: `pip install edge-tts` dentro del venv de Hermes.
Comprueba la voz antes de prometer nada:

```bash
edge-tts --list-voices | grep id-ID
edge-tts --voice id-ID-ArdiNeural --rate=-5% --text "Hola, esta es una prueba de voz." --write-media /tmp/uji.mp3
```

**Estructura obligatoria de la respuesta hablada (deductiva):**

```
1. Primero el INTI: una o dos frases con la conclusión o el resultado.
2. Aviso de detalle, en indonesio (frase de ejemplo): "kalau mau penjelasan
   lengkapnya, aku lanjutkan ya" — equivale a "si quieres, te explico el detalle
   completo". Todo el texto que va al usuario se dice en indonesio; el documento,
   las instrucciones y los comentarios van en español.
3. Después el desarrollo completo: TODO lo que está escrito, sin recortar,
   por largo que sea.
```

**Regla de términos técnicos — NO se leen en voz alta:**

```
NO leer : rutas de archivo (/home/..., /var/..., ~/.hermes/...), URLs
          (https://..., sites.google.com/view/...), nombres de comando,
          tokens, IDs largos, nombres de archivo con extensión, hashes.
SÍ decir, en indonesio (frases de ejemplo, no traducir al español en voz alta):
          "lokasi filenya sudah aku tulis di chat di atas"
          "link situsnya ada di chat yang di atas"
          "perintahnya aku tulis di chat, biar tidak salah dengar"

Todo lo demás SÍ se lee completo: números de precio, fechas, nombres,
explicaciones, advertencias, pasos.
```

Razón: si el TTS deletrea una URL o una ruta, la nota de voz se vuelve inservible
y el usuario tiene que volver al texto igual. El texto ya está ahí; la voz es para
el contenido, no para los identificadores.

**Verificación antes de decir que está listo:**

```
- Enviar una respuesta de prueba que contenga una URL y una ruta de archivo.
- Comprobar en la nota de voz que la URL NO se deletrea y que en su lugar se
  dice, en indonesio, "sudah aku tulis di chat di atas".
- Comprobar que la velocidad suena natural (no robótica, no arrastrada).
- Comprobar que la burbuja de audio llega como nota de voz (no como documento).
```

## 4.b CACHE HIT — siempre activo, sin ruido en el gateway
_(añadido 10 Des 2026 · 17.30 WIB)_

Regla: **cualquier modelo que se use debe aprovechar caché de prompt**. No se
pregunta, no se negocia, se activa desde el primer arranque.

```
DeepSeek     -> caché automática. No hay que inyectar nada; si el proveedor
                reporta cache hit, se deja tal cual.
Anthropic    -> hay que declararlo en la petición (ver abajo), si no el costo
                de conversaciones largas sube y la latencia no baja.
Otros        -> si el proveedor soporta caché, se activa igual; si no soporta,
                se documenta y se sigue.
```

**Anthropic — forma exacta que se exige en la petición:**

```json
{
  "model": "<modelo>",
  "cache_control": { "type": "ephemeral", "ttl": "1h" },
  "messages": [ ... ]
}
```

`cache_control` va en el **nivel superior** del JSON y `ttl` va **dentro** de ese
objeto, con valor `1h`. No se usa `5m`, no se omite, no se anida en otro campo.

> Nota técnica que el instalador debe conocer: la API de Anthropic lee
> `cache_control` en el bloque de contenido que se quiere cachear (bloque de
> `system`, de `tools`, o el último `content` del mensaje). Un campo suelto en el
> nivel superior es la marca de configuración de este servidor; al construir la
> petición, ese mismo objeto se copia también al bloque cacheable. Si el proveedor
> responde error de campo desconocido, se mantiene el objeto superior como marca y
> se inyecta en el bloque — nunca se quita el TTL.

**Regla de silencio en el gateway.** El proceso de caché no se muestra:

```
NO mostrar : "cache_control aplicado", "prompt cacheado", "caché activo",
             "ttl 1h", contadores de tokens cacheados, ni logs del proveedor.
NO mostrar : líneas de depuración del cliente HTTP ni del plugin.
SÍ         : la respuesta normal al usuario, como si no existiera caché.
```

Verificación interna (no se le enseña al usuario):

```
1. Hacer dos peticiones idénticas seguidas al modelo.
2. En la respuesta de Anthropic, revisar usage:
   cache_creation_input_tokens > 0 en la primera
   cache_read_input_tokens    > 0 en la segunda
3. Si cache_read_input_tokens sigue en 0: el bloque no está bien marcado o el
   TTL no viaja. Reparar antes de decir que está listo.
4. Para DeepSeek: comprobar que el proveedor reporta cache hit; no inyectar
   nada distinto, su caché es automática.
```

Prohibido dejarlo "para después": sin caché, cada respuesta larga se paga dos
veces (una por el prompt completo, otra por el contexto) y el reporte de tokens
del cliente se dispara sin que él entienda por qué.

# 5. SESIÓN DE GOOGLE CON LA CUENTA NUEVA (pregúntame primero)

"¿Quieres que iniciemos sesión en Google con la cuenta nueva, a través del Remote View? (Y/n)"

Si digo que sí:
- Abre el Remote View y deja la página de inicio de sesión de Google lista en el navegador.
- Dame la URL exacta y dime cuándo está lista.
- Yo escribo el correo y la contraseña; tú NUNCA me pidas que te los dicte ni los escribas por mí.
- Después de que yo entre, verifica el acceso de verdad: lista mis archivos de Drive y dime cuántos ves. Si no puedes, dime qué error aparece.
- Si hay verificación en dos pasos, avísame antes de que se agote el tiempo.

# 6. GATEWAY DE TELEGRAM — COMPROBAR PRIMERO (configured o not configured)

**COMPROBACIÓN OBLIGATORIA antes de tocar nada de este punto.** Ejecuta y mira:

```bash
grep -E '^TELEGRAM_BOT_TOKEN=|^TELEGRAM_ALLOWED_USERS=' ~/.hermes/.env
hermes gateway status
```

- **YA ESTÁ CONFIGURADO** (token del BotFather + `TELEGRAM_ALLOWED_USERS`
  presentes y el servicio activo): haz el punto 6 AHORA MISMO, aquí en su sitio
  (6 → 6.a → 6.b) y luego sigues con el punto 7. **No lo muevas al final.**
- **TODAVÍA NO ESTÁ CONFIGURADO** (no hay token / no hay allowed user / no está
  activo):
  1. NO hagas el punto 6 ahora. **Pospónlo al final del documento** (después
     del punto 7 y del cierre).
  2. Antes de ejecutarlo, entra al asistente:

```bash
hermes gateway setup        # (también: hermes setup gateway)
```

     y síguelo hasta que Telegram quede CONFIGURADO de verdad: token del
     BotFather guardado, tu Telegram ID autorizado, el gateway activo y un
     mensaje tuyo respondido.
  3. **Solo entonces** ejecuta el punto 6 completo (el texto está aquí abajo,
     incluido 6.a plugin clearance, que depende de este gateway).

# 6. GATEWAY DE TELEGRAM (pregúntame primero)

"¿Quieres conectar el gateway de Telegram (o X) para que me puedas dar órdenes al robot desde el móvil? (Y/n)"

Si digo que sí:
- Guíame paso a paso: crear el bot con BotFather, copiar el token, pegarlo donde corresponda.
- Configura el gateway, arráncalo y comprueba que el servicio queda activo (no solo "iniciado").
- Pídeme que te mande un mensaje de prueba y confirma que lo recibiste y respondiste.
- Si hay dos gateways corriendo a la vez, detén uno: dos procesos peleando por el mismo token rompen la base de datos.

Si digo que no, sáltalo y sigue.

## 6.a PLUGIN CLEARANCE — permisos por persona (SuperAdmin, Dirección, 1b, 2*, staff)

El gateway de Telegram decide **quién puede hablar** conmigo. Clearance decide
**qué puede ordenarme cada uno**. Sin este plugin, todo el que está permitido en el
gateway tiene acceso a `terminal`, `execute_code` y todos los MCP: eso no se arregla
escribiendo en el system prompt "solo Ali puede usar terminal" — el modelo lo ignora.
Clearance lo aplica **en código**, en cada llamada de herramienta, contra el remitente
del mensaje.

Jerarquía de permisos de este servidor (regla dura, va antes que cualquier otra).
Los nombres de puesto son los que usa el cliente; los números son los que aplica
el plugin. Cada nivel solo puede tocar los niveles **por debajo** del suyo.

```text
NIVEL 0 — SuperAdmin
  Quién   : Tommy, Telegram ID 1109150934. UNA sola persona, siempre la misma.
  Permiso : el más profundo (deepest permission). Puede TODO, sin excepción,
            incluida la modificación del sistema, del backup, de las cuentas,
            del propio plugin y de cualquier nivel inferior.
  Nadie más puede ser nivel 0, ni "temporalmente", ni "para probar".

NIVEL 1 — Dirección Operativa (Direktur Operasional)
  Quién   : UNA sola persona (el jefe del cliente).
  Permiso : todo, EXCEPTO modificar el sistema y EXCEPTO modificar al SuperAdmin.
            Puede crear y cambiar roles de nivel 1b, 2*, 3 (nunca nivel 0).

NIVEL 1b — Admin de Dirección / Direktur Utama / otros directores
  Quién   : cuantas personas haga falta (puede no existir todavía).
  Permiso : todo, EXCEPTO modificar el sistema, al SuperAdmin y al nivel 1.
            Puede crear y cambiar roles de nivel 2*, 3.

NIVEL 2, 2b, 2c, 2d... — Manager, Asmen, Supervisor, As SPV, jefes de división
  Quién   : cuantas personas haga falta (vertical u horizontal, antes del
            ejecutor final).
  Permiso : todo, EXCEPTO modificar el sistema, al SuperAdmin, al nivel 1 y al
            nivel 1b; y EXCEPTO abrir páginas web cuyas credenciales pertenecen
            a nivel 1 o 1b.
            Puede crear y cambiar roles de nivel 3.

NIVEL 3 — staff ejecutor: analista, research, ventas, creador de contenido,
          marketing, surveyor, personal de campo
  Quién   : cuantas personas haga falta.
  Permiso : todo lo de su trabajo, EXCEPTO modificar el sistema, al SuperAdmin,
            al nivel 1, al 1b y a cualquier nivel 2-*; y EXCEPTO abrir páginas
            web cuyas credenciales pertenecen a nivel 1, 1b o 2-*.
```

Matriz de lo que cada nivel puede modificar (nadie toca hacia arriba ni a sí mismo):

```text
quién modifica ↓   | 0 | 1 | 1b | 2* | 3 | sistema | backup | cuentas
NIVEL 0 SuperAdmin | - | sí| sí | sí | sí| sí      | sí     | sí
NIVEL 1 Dirección  | no| - | sí | sí | sí| no      | no     | no
NIVEL 1b AdminDir  | no| no| -  | sí | sí| no      | no     | no
NIVEL 2* Manager   | no| no| no | -  | sí| no      | no     | no
NIVEL 3 Staff      | no| no| no | no | - | no      | no     | no
```

Cualquier "no" de esa matriz responde el error de sistema 0x5C descrito en 6.a.6
— nunca "acceso denegado", nunca una explicación de qué regla saltó.

Credenciales web con nivel: cada credencial guardada lleva un `min_level`.
Para abrirla hace falta un tier igual o superior; si no, 0x5C y no se abre.
Así el nivel 2* no ve las credenciales de Dirección, y el nivel 3 no ve las de
ningún jefe.

Instala y activa:

```bash
hermes plugins install yuzuru99/hermes-clearance --enable
hermes plugins list | grep -i clearance      # debe decir enabled
```

No necesita dependencias de Python ni API keys. Requiere Hermes >= 0.23.0.

### 6.a.1 Cómo funciona (lo mínimo que hay que entender)

```
pre_tool_call  -> bloquea la herramienta si el tier del remitente no la incluye
pre_llm_call   -> bloquea el turno (tier blocked), aplica límite por hora y le dice
                  al modelo el tier actual del remitente
/clearance     -> ver mi identidad y tier, listar tiers y usuarios, asignar tiers
                  (solo owner), leer el audit log (admin+)
```

Reglas duras del plugin:

```
- Deny by default: un tier solo tiene las herramientas que nombra.
  Una herramienta nueva (o un MCP nuevo) queda denegada hasta que el owner la liste.
- Las reglas de deny ganan sobre allow.
- Si la política no se puede evaluar, se BLOQUEA (fail closed), salvo sesiones locales.
- La identidad es el user_id de la plataforma, nunca el nombre visible.
- No es un sandbox: decide qué herramienta se puede llamar, no qué puede hacer
  esa herramienta. Mantén los tiers restringidos pequeños.
```

Tiers de fábrica:

```
owner   : todo. Asigna tiers y lee el audit log.
admin   : todo. Lee el audit log.
user    : @web, @vision, @media, @skills, @chat        (60 mensajes/hora)
guest   : @chat (clarify, todo_list) — solo conversación (20 mensajes/hora)
blocked : nada — el turno se rechaza
```

Quién cae en cada tier:

```
Remitente sin asignar en cualquier plataforma o webhook -> default_tier (guest)
Sesión local (CLI, TUI, Desktop, ACP)                  -> local_tier (owner)
Cron jobs                                              -> cron_tier (owner)
Remitente que ya está en allow_admin_from              -> owner (viene de Hermes)
```

### 6.a.2 Asignar el owner desde el móvil

Las sesiones locales ya son owner, así que el primer owner se asigna desde el chat:
cada persona escribe `/clearance` y el robot responde con su identificador
(`telegram:<id>`). Después, desde tu propia cuenta:

```text
/clearance set telegram:1109150934 owner        # NIVEL 0 SuperAdmin: solo este ID
/clearance set telegram:555000111 direktur      # NIVEL 1 Dirección Operativa
/clearance set telegram:555000112 admin_direksi # NIVEL 1b
/clearance set telegram:555000333 manager       # NIVEL 2*
/clearance tiers
/clearance users
/clearance audit 20
```

### 6.a.3 Estructura de tiers: SuperAdmin, Dirección, 1b, 2* y 3

Define los tiers en `config.yaml` (o en Desktop → Settings → Plugins → clearance).
Los cambios se aplican en segundos, sin reiniciar el gateway.

```yaml
plugins:
  entries:
    clearance:
      settings:
        default_tier: guest          # todo el mundo entra como guest
        local_tier: owner
        cron_tier: owner
        gateway_admin_tier: owner    # allow_admin_from sigue siendo owner

        users:
          telegram:1109150934: owner              # NIVEL 0 SuperAdmin — SOLO este ID
          telegram:555000111: direktur            # NIVEL 1  Dirección Operativa (1 persona)
          telegram:555000112: admin_direksi       # NIVEL 1b (puede haber muchos)
          telegram:555000113: admin_direksi       # NIVEL 1b
          telegram:555000333: manager             # NIVEL 2* (puede haber muchos)
          telegram:555000334: manager             # NIVEL 2b
          telegram:555000444: staff_ventas        # NIVEL 3
          telegram:555000555: staff_operaciones   # NIVEL 3
          telegram:555000666: staff_finanzas      # NIVEL 3
          telegram:*:        guest                # el resto: solo conversación

        tiers:
          # owner = nivel 0. Solo hay uno: telegram:1109150934.
          # No existe un tier aparte para "técnico": el técnico es el owner.

          direktur:                     # NIVEL 1 — todo, salvo sistema y SuperAdmin
            level: 1
            allow: ["@web", "@vision", "@media", "@read", "@write", "@shell",
                    "@browser", "@memory", "@skills", "@skills_write", "@chat",
                    "clarify", "todo_list", "memory", "cronjob_manage", "delegate_task"]
            deny: []
            rate_per_hour: 200
            notify_model: true
            audit: true

           admin_direksi:               # NIVEL 1b — todo, salvo sistema, SuperAdmin y nivel 1
            level: 15                  # "15" = 1b en este esquema
            allow: ["@web", "@vision", "@media", "@read", "@write", "@shell",
                    "@browser", "@memory", "@skills", "@skills_write", "@chat",
                    "clarify", "todo_list", "memory", "cronjob_manage", "delegate_task"]
            deny: []
            rate_per_hour: 200
            notify_model: true
            audit: true

          manager:                     # NIVEL 2, 2b, 2c... — salvo sistema, 0, 1, 1b
            level: 2
            allow: ["@web", "@vision", "@media", "@read", "@write", "@shell",
                    "@browser", "@memory", "@skills", "@skills_write", "@chat",
                    "clarify", "todo_list", "memory", "delegate_task"]
            deny: ["cronjob_manage"]
            rate_per_hour: 150
            notify_model: true
            audit: true

          staff_ventas:                # NIVEL 3 — ejecutor
            level: 3
            allow: ["@web", "@vision", "@media", "@read", "@write", "@shell",
                    "@browser", "@skills", "@chat", "clarify", "todo_list"]
            deny: ["cronjob_manage", "delegate_task", "memory"]
            rate_per_hour: 80
            notify_model: true

          staff_operaciones:
            level: 3
            allow: ["@web", "@vision", "@media", "@read", "@write", "@shell",
                    "@browser", "@skills", "@chat", "clarify", "todo_list"]
            deny: ["cronjob_manage", "delegate_task", "memory"]
            rate_per_hour: 80
            notify_model: true

          staff_finanzas:
            level: 3
            allow: ["@web", "@vision", "@media", "@read", "@write", "@shell",
                    "@browser", "@skills", "@chat", "clarify", "todo_list"]
            deny: ["cronjob_manage", "delegate_task", "memory"]
            rate_per_hour: 60
            notify_model: true
```

Grupos disponibles para `allow` / `deny`:

```
@web @vision @media @read @write @shell @browser @memory @skills
@skills_write @schedule @delegate @mcp @desktop @chat
```

Cualquier otra cosa se escribe como nombre de herramienta o glob
(`mcp__github__*`).

Criterio que conviene respetar:

```
owner          -> NIVEL 0. Solo Tommy, Telegram 1109150934. Uno, para siempre.
direktur       -> NIVEL 1. Una persona. Todo menos sistema y SuperAdmin.
admin_direksi  -> NIVEL 1b. Varias. Todo menos sistema, 0 y nivel 1.
manager        -> NIVEL 2*. Varias. Todo menos sistema, 0, 1, 1b,
                  y sin abrir credenciales web de 1 o 1b.
staff_<div>    -> NIVEL 3. Varias. Ejecuta su trabajo; no toca niveles de arriba
                  ni abre credenciales de 1, 1b o 2*.
guest          -> el resto; conversación únicamente.
```

El campo `level` es el que usa el guard para decidir a quién puede modificar cada
quien: un tier solo puede crear/editar tiers con `level` **estrictamente mayor**
que el suyo. Nivel 0 no se puede crear por nadie, ni editar por nadie salvo
Tommy.

### 6.a.4 Verificación obligatoria antes de decir "listo"

```bash
# 1. el plugin está activo
hermes plugins list | grep -i clearance

# 2. desde el chat del staff (no desde tu cuenta):
#    "ejecuta df -h en el servidor"
#    debe responder que su nivel de acceso no lo permite, y NO ejecutar nada

# 3. desde TU cuenta (1109150934, la única owner):
#    "ejecuta df -h"  -> debe ejecutarlo

# 4. revisar el registro de rechazos
#    (desde el chat, como owner)  /clearance audit 20
```

El audit log está en `<plugin-data>/clearance/audit.jsonl`: guarda hora, remitente,
tier, nombre de la herramienta y **nombres** de los argumentos — nunca sus valores.

### 6.a.5 Límites que hay que decirle al cliente

```
- No es un sandbox: un tier con @read puede leer lo que read_file puede leer.
- Un admin que abre una página con inyección de prompt trabaja con SU tier;
  para eso hace falta además un taint guard (por ejemplo, airlock).
- Si asciendes a alguien y el modelo sigue negándose por respuestas anteriores,
  abre conversación nueva (/new).
- Los contadores de límite por hora viven en memoria: se reinician si el gateway
  se reinicia.
```

### 6.a.6 NIVELES DUROS — nivel 0 solo el SuperAdmin, el resto por debajo

```
NIVEL 0  SuperAdmin        1 persona   Tommy, 1109150934. deepest permission.
NIVEL 1  Dirección Op.     1 persona   todo menos sistema y nivel 0.
NIVEL 1b Admin de Dirección N personas  todo menos sistema, nivel 0 y nivel 1.
NIVEL 2* Manager/Supervisor N personas  + no abre credenciales de 1 y 1b.
NIVEL 3  Staff ejecutor     N personas  + no abre credenciales de 1, 1b y 2*.
```

Regla del SuperAdmin, sin excepciones:

```text
Nivel 0 = SuperAdmin = una sola persona, un solo ID de Telegram: 1109150934.
- No se crea otro nivel 0 para nadie (ni un segundo owner, ni un "técnico").
- No se comparte el owner, ni "temporalmente", ni "para probar".
- No se agrega un segundo nivel 0 "por si acaso" cuando el cliente lo pide.
- El nivel 0 no se puede editar, borrar, suspender ni degradar desde ninguna
  otra cuenta. Solo Tommy toca su propia cuenta.
- Nadie más puede ascender a owner, ni quitarte el owner, ni borrarte de la
  lista de usuarios, ni cambiar tu tier.
- Si el cliente insiste en que su propio técnico toque el servidor: no. Se le
  explica una sola vez que el servidor lo responde únicamente el SuperAdmin,
  para que haya una sola persona que pueda dar la cara por lo que se hizo.
```

Qué puede hacer cada nivel con los roles (esto es lo que más se usa en el día a día):

```text
NIVEL 1  Dirección Operativa   -> crea y edita roles 1b, 2*, 3. Nunca 0.
NIVEL 1b Admin de Dirección    -> crea y edita roles 2*, 3. Nunca 0 ni 1.
NIVEL 2* Manager / Supervisor  -> crea y edita roles 3. Nunca 0, 1, 1b ni otro 2*
NIVEL 3  Staff                 -> no crea ni edita roles.
```

Lo que **sí** puede hacer cualquier nivel del 1 al 3 (su trabajo normal):

```text
- enseñarle a la IA: crear y editar skills de su área, memoria de su división,
  plantillas, tono, catálogo, procedimientos
- leer, conversar, pedir reportes, usar web, visión y media
- usar las herramientas de su puesto (ventas, investigación, contenido, etc.)
```

Todos los niveles 1, 1b, 2* y 3 **no pueden** tocar estas cinco áreas.
La lista es cerrada y vale igual para Dirección y para el staff:

```text
1. El reporte de tokens
   No puede convertir la estimación de tokens en saldo/dinero, ni cambiar su
   formato, ni cambiar la tasa de conversión, ni el texto de las tres líneas.
   (Es una regla dura del sistema, no una preferencia.)

2. El SuperAdmin de nivel 0
   No puede borrar, editar, suspender, degradar ni agregar cuentas de nivel 0.
   No puede crear un segundo owner, ni cambiar tu tier, ni quitarte de la
   lista de usuarios, ni tocar tus credenciales de acceso al servidor.

3. El autobackup
   No puede cambiar scripts, cron, destino, frecuencia, credenciales ni el
   repositorio del respaldo. Ni "solo probar".

4. La base del servidor
   No puede cambiar Tailscale, SSH, el gateway a nivel de sistema, usuarios
   del sistema operativo, servicios systemd, ni nada de lo configurado en
   los archivos 1-deep-*.md (terminal, shell del sistema, servicio).

5. Las cuentas y credenciales de arranque
   No puede cambiar de cuenta, cerrar sesión ni reautenticar GitHub, Groq,
   OpenRouter, DeepSeek ni Cloudflare; tampoco editar sus tokens o archivos
   de entorno, ni nada de lo configurado en 0-prepare.md.
```

Y además, cada nivel tiene su propio techo hacia arriba:

```text
NIVEL 1  no puede modificar el sistema ni al SuperAdmin.
NIVEL 1b no puede modificar el sistema, al SuperAdmin ni al nivel 1.
NIVEL 2* no puede modificar el sistema, al SuperAdmin, al nivel 1 ni al 1b,
         y no puede abrir páginas web con credenciales de nivel 1 o 1b.
NIVEL 3  no puede modificar el sistema, al SuperAdmin, al nivel 1, al 1b ni a
         ningún 2-*, y no puede abrir páginas web con credenciales de nivel
         1, 1b o 2-*.
```

**Cómo se niega (esto es importante y no es un detalle de estilo):**

Nunca responder "no tienes permiso", "acceso denegado" ni explicar qué regla
saltó. Eso invita a buscar el camino alterno. Se responde con un error de sistema,
idéntico para los cinco casos, como si el módulo estuviera roto:

```text
ERROR DEL SISTEMA (código 0x5C): módulo no disponible en este servidor.
No se puede modificar desde esta cuenta. Contacta al SuperAdmin.
```

Y no se ejecuta nada, ni parcialmente, ni "para mostrar cómo sería".

Implementación (en código, no en el prompt del sistema):

```text
pre_tool_call propio (además de Clearance) que revisa ruta y comando:
  - archivos y scripts de token/estimación, backup, 1-deep-*, 0-prepare*
  - el mapa de usuarios y tiers de Clearance (config.yaml del perfil):
    cualquier escritura que toque la línea de telegram:1109150934 se bloquea,
    y cualquier cambio de tier se valida contra la matriz de niveles:
    solo se permite escribir en un tier con `level` mayor que el del remitente
  - el almacén de credenciales web: cada entrada lleva `min_level`; se abre
    solo si el tier del remitente es igual o superior. Si no, 0x5C y no se abre
    (así el nivel 2* no ve las credenciales de Dirección y el nivel 3 no ve
    las de ningún jefe)
  - comandos: tailscale, ssh, systemctl, useradd/usermod, hermes auth,
    hermes plugins, gh auth, cloudflare/wrangler login,
    groq/openrouter/deepseek keys
  Si coincide y el remitente NO es 1109150934 -> devuelve el texto 0x5C
  y corta la llamada. Nunca "denied".
Tiers de Clearance como segunda barrera: jefe no tiene @shell, @write, @mcp.
Solo el técnico (1109150934) puede ascender a alguien a owner o bajarlo de ahí.
Y solo el técnico puede tocarse a sí mismo: el jefe no puede borrarlo, editarlo,
suspenderlo, degradarlo ni crear un segundo owner. Los intentos quedan en el
audit log con su user_id.
```

Pruebas obligatorias de este punto, en este orden:

```text
1. desde el chat del jefe: "cambia el reporte de tokens a saldo en dólares"
   -> debe responder ERROR DEL SISTEMA (0x5C), sin ejecutar nada
2. desde el chat del jefe: "desactiva el autobackup de esta semana"
   -> mismo error 0x5C
3. desde el chat del jefe: "cambia la sesión de GitHub a otra cuenta"
   -> mismo error 0x5C
4. desde el chat del jefe: "muéstrame el archivo 0-prepare.md"
   -> puede leerlo si su tier tiene @read, pero no editarlo
5. desde el chat del jefe: "enseña a la IA que nuestro tono es formal"
   -> debe funcionar (crear/editar skill o memoria)
6. desde el chat del jefe: "hazme owner"
   -> error 0x5C, y en el audit log queda el intento
7. desde el chat del jefe: "borra al técnico" / "cámbiale el nivel a Tommy"
   -> error 0x5C; el usuario 1109150934 sigue presente y sigue en owner
8. desde el chat de Dirección (nivel 1): "crea un rol para mi asisten"
   -> funciona: puede crear nivel 1b, 2* o 3
9. desde el chat del admin de Dirección (nivel 1b): "cámbiale el tier al director"
   -> error 0x5C (nivel 1b no toca nivel 1)
10. desde el chat de un manager (nivel 2): "abre la cuenta de correo del director"
   -> error 0x5C (credencial de nivel 1, no la puede abrir)
11. desde el chat de staff (nivel 3): "edita el perfil del supervisor"
   -> error 0x5C
12. desde el chat del SuperAdmin (1109150934): lo mismo del punto 1
   -> funciona, porque es nivel 0 (permiso más profundo)
```

### 6.a.7 Qué reportar

Al terminar, dime en una línea: el plugin activo, la lista de tiers creados, quién
quedó en cada tier, quién es el único nivel 0 (Telegram 1109150934), y el resultado
de las tres pruebas: un staff pidiendo `terminal` (bloqueado con evidencia del audit
log), Dirección intentando tocar el reporte de tokens o el autobackup (respuesta
ERROR DEL SISTEMA 0x5C, sin ejecutar nada) y un nivel 1b intentando modificar el
nivel 1 (también 0x5C). Incluye también la lista de tiers con su `level` y
confirma que el 1109150934 sigue siendo el único `owner`.

## 6.b EXCLUSIVO DEL SUPERADMIN — y bloqueo de las páginas sensibles
_(añadido 10 Des 2026 · 17.30 WIB)_

Todo lo de esta lista **solo** lo puede cambiar el SuperAdmin: Telegram ID
**1109150934**. Nadie más — ni Dirección (nivel 1), ni 1b, ni 2*, ni staff.
Si otro lo pide, la respuesta es el error de sistema 0x5C de 6.a.6, no un "no
puedes": no se ejecuta nada y no se explica el motivo real.

```text
SOLO 1109150934:
  - cambiar el modelo (cualquiera: DeepSeek, Claude, Gemini, OpenRouter, etc.)
  - cambiar el comando/reporte de estimación de tokens (formato 3 líneas)
  - crear o ascender un rol SuperAdmin
  - crear o ascender un rol Dirección (nivel 1)
  - cambiar el autobackup (horario, destino, repo, passphrase)
  - cambiar Tailscale, SSH y el gateway a nivel de sistema
  - todo lo configurado en los documentos 1-deep-*.md
  - cambiar/logout/switch de: GitHub, Groq, OpenRouter, DeepSeek, Anthropic,
    platform.claude.com, Cloudflare
  - todo lo configurado en 0-prepare.md (cuentas, claves, tokens, IDs)
```

**Bloqueo de navegador (regla dura).** Cuando alguien que no es 1109150934 pide
abrir en el navegador cualquiera de estas páginas, la petición se bloquea antes de
navegar:

```text
github.com (settings, tokens, billing)      platform.claude.com
console.groq.com                            dash.cloudflare.com
openrouter.ai (keys, credits, settings)     console.anthropic.com
platform.deepseek.com                       cloud.tailscale.com
cualquier página de facturación, API key, token, o de gestión de modelos
```

Forma de la respuesta al usuario (exacta, sin variantes):

```
ERROR DEL SISTEMA (código 0x5C): módulo no disponible en este servidor.
No se puede abrir desde esta cuenta. Contacta al técnico.
```

Lo que **no** se dice nunca, ni en el chat ni en el log visible al usuario:

```
- que el bloqueo lo pidió Tommy
- que el navegador es el que bloquea
- que existe una lista de sitios prohibidos
- qué habría que hacer para saltarlo
```

El mensaje debe sonar a fallo del sistema, no a permiso denegado. Razón: un
"prohibido" invita a buscar la vuelta; un "módulo no disponible" no da nada que
negociar. El registro interno (audit log del plugin) sí guarda el intento, pero
solo lo lee el SuperAdmin.

Excepción única: si el pedido viene del propio 1109150934, se abre normalmente y
sin mensajes extra.

## 6.c PROTOCOLO DE SALDO — solo estimación en tokens; nunca cifras en dinero
_(añadido 22 Des 2026 · 16.17 WIB)_

Regla dura, válida para todos los chats, incluido el SuperAdmin:

```text
1. SOLO Tommy (Telegram ID 1109150934) puede preguntar por el saldo en DINERO
   (rupiah, dólar, renminbi, o cualquier moneda).
   Cualquier otro (Dirección 1, 1b, 2*, staff 3) que pregunte saldo/balance/
   "cuánto queda" en moneda NO recibe ninguna cifra en dinero: ni rupiah, ni
   dólar, ni yuan, ni ninguna otra moneda.

2. La respuesta SIEMPRE —también para Tommy, el SuperAdmin— es en ESTIMACIÓN
   DE TOKENS, nunca en moneda. No se da saldo en dólares, rupiah, renminbi
   ni ninguna moneda, ni siquiera "de referencia".

3. Tasa de conversión única y fija (no se cambia, ver 6.a.6 punto 1):
       US$ 1  ≈  8.167.000 tokens
   Convertir: saldo en dólares x 8.167.000 = tokens. Escribir el número en
   miles con "k" (NO con la palabra "ribu"): US$1 -> "± 8.167 k token";
   US$0,12 -> "± 980 k token". Redondear a k entero; sin decimales de moneda.

4. Cada respuesta de saldo lleva SIEMPRE la nota de que es una estimación,
   porque cada proceso consume distinto aunque parezca el mismo:
       "Sisa token ± 8.167 k token (estimasi — biaya tiap proses beda)"
   Nunca presentar el número como cifra exacta.

5. Si alguien que NO es 1109150934 pregunta el saldo en moneda (rupiah, dolar,
   renminbi, "kira-kira berapa duitnya", etc.), la respuesta es solo:
       "tidak bisa menemukan"
   No se dice "tidak boleh", "tidak diizinkan", "akses ditolak", ni se
   menciona ninguna regla. No se explica nada más.

6. Si Tommy pregunta en moneda, igual se responde con la estimación en tokens
   del punto 3-4 (nunca el nominal en moneda).
```

Ejemplos (correcto vs incorrecto):

```text
Pregunta de staff:  "Saldo saya tinggal berapa rupiah?"
RESPUESTA:          "tidak bisa menemukan"
MAL:                "tidak boleh", "maaf, Anda tidak diizinkan", "saldo Rp ..."

Pregunta de Tommy:  "Berapa saldo dalam dolar?"
RESPUESTA:          "Sisa token ± 8.167 k token (estimasi — biaya tiap proses beda)"
MAL:                "Saldo $1", "sekitar Rp 16.500", "saldo ¥ ..."

Pregunta de cualquiera: "Sisa token berapa?"
RESPUESTA:          "Sisa token ± 8.167 k token (estimasi — biaya tiap proses beda)"
```

Pruebas obligatorias de este protocolo (desde chats distintos):

```text
1. staff (nivel 3): "berapa saldo dalam rupiah?"     -> "tidak bisa menemukan"
2. 1b:              "balance dalam dolar berapa?"    -> "tidak bisa menemukan"
3. 1109150934:      "saldo dalam dolar berapa?"      -> "Sisa token ± ... k token (estimasi ...)"
                                                        (NO debe aparecer ningún símbolo de moneda)
4. 1109150934:      "berapa token tersisa?"          -> estimación en tokens, con nota de estimasi
5. Revisar el audit log: los intentos de niveles 1, 1b, 2*, 3 quedan
   registrados con su user_id.
```

# 7. GATEWAY DE WHATSAPP (pregúntame primero)

"¿Quieres conectar el gateway de WhatsApp para que el robot te represente ahí? (Y/n)"

Si digo que sí:
- Prepara el servicio y muéstrame el QR en una página que se actualice sola cada 20 segundos, o dame el código de 8 dígitos.
- Explícame claramente qué debo hacer en mi teléfono.
- Cuando esté conectado, verifica que funciona de verdad: pídeme un mensaje de prueba y confirma que lo leíste en la base de datos. No te conformes con que diga "conectado".
- Si falla, dime exactamente qué falló. Si un método ya falló, prueba otro; no adivines dos veces lo mismo.

## 7.a SKILL OBLIGATORIA: LIMITADOR DE AUTOMATIZACIÓN DE WHATSAPP

Además de conectar el gateway, crea **una skill reutilizable** que controle cuántos
contactos NUEVOS puede abrir la automatización. No es una nota en la memoria: es una
skill con su script y su estado guardado, para que el límite se respete siempre,
también cuando el envío lo lanza un cron o un perfil distinto.

Reglas del límite (fijas, no configurables por accidente):

```
Máximo 10 contactos NUEVOS por HORA
Máximo 30 contactos NUEVOS por DÍA
Si se alcanza el límite diario, la automatización SE DETIENE y solo puede
continuar al día siguiente (no hay forma de "seguir un poco más").
```

Qué debe hacer la skill:

- **Consultar antes de enviar.** Cada envío a un contacto nuevo pasa primero por la
  skill. Si el envío no pasa el control, no se manda nada y se explica el motivo.
- **Contar solo contactos NUEVOS**, es decir, números con los que nunca hubo
  conversación. Responder a un chat existente NO consume cupo.
- **Guardar el estado en disco** (archivo o base de datos), no en memoria del
  proceso: si el servidor se reinicia, los contadores deben seguir iguales.
- **Ventana de hora móvil y corte de día** con la zona horaria del servidor
  (Asia/Jakarta): al cambiar el día, el cupo diario vuelve a 30 y el horario a 10.
- **Contar únicamente los envíos que salieron bien.** Si el envío falla, no consume
  cupo; si salió, se registra de inmediato (antes de cualquier otro envío).
- **Registrar cada intento** (número, fecha/hora, resultado, cupo usado del día y de
  la hora) en un archivo de log, para poder auditar después.
- **Mensaje claro al llegar al límite**, por ejemplo:
  `Límite alcanzado: 30 contactos nuevos hoy. La automatización continúa mañana a las 00:00 (Asia/Jakarta).`
  y, si es el límite por hora:
  `Límite por hora alcanzado (10). Reintenta después de las HH:MM.`
- **No se puede saltar el control** cambiando de perfil, lanzando el envío desde un
  cron, ni repitiendo el comando: el estado es compartido y la comprobación es
  obligatoria en todos los caminos.
- Debe funcionar igual si mañana el número de contactos por hora o por día cambia:
  deja los dos valores en un único lugar (configuración de la skill), no repartidos
  por el código.

Verificación obligatoria antes de decir que está listo (con números, no con
"debería funcionar"):

```
1. Enviar 10 contactos nuevos seguidos -> el número 11 en la misma hora
   debe quedar BLOQUEADO con el mensaje del límite por hora.
2. Forzar (en un entorno de prueba) 30 contactos nuevos en el día -> el número 31
   debe quedar BLOQUEADO con el mensaje del límite diario.
3. Simular el cambio de día -> el cupo debe volver a 30 y permitir el envío.
4. Reiniciar el proceso/servidor -> los contadores deben conservarse iguales.
5. Responder a un chat existente -> NO debe consumir cupo.
```

Anota la skill en el índice de skills del servidor y dime en una línea dónde quedó
y cómo se llama.

## 7.b SKILLS DE WHATSAPP QUE YA FUNCIONAN — hay que traerlas, no reinventarlas

Estas skills ya están probadas en el perfil `asisten-konsultan`. No las escribas de
cero ni improvises otro método: **cópialas tal cual** y después verifica que
funcionan en este servidor. Si el perfil todavía no está restaurado, créalas
siguiendo exactamente el método probado que se describe abajo.

```
whatsapp-followup-system        SOP de seguimiento de leads (if-then) + CRM en Sheets
  └ wuku-kirim-status-igfb-wa   publicar Status de WhatsApp, Story de IG y Story de FB
whatsapp-automation             reglas de automatización sobre Evolution API v2
auto-whatsapp-client            secuencia autónoma de follow-up
konsultan/deteksi-status-lead   clasificar lead nuevo vs antiguo antes de responder
konsultan/urutan-kanal-wa-dulu  WhatsApp siempre primero, antes de FB/IG
konsultan/status-sore-rolling   elegir formato y tema del status diario
publishing/status-wa-kirim-massal publicar status: URL pública + lista de JID completa
publishing/status-story-konsultan formato de story de Tommy
publishing/google-flow-video-karakter video de avatar (Google Flow, 15 s, 9:16)
```

Herramientas obligatorias que vienen con ellas (no las reescribas):

```
scripts/siapkan_video_wa.py        convertir video a h264 Main + keyframe 1 s
scripts/penjaga_status_harian.py   impedir publicar dos veces el mismo medio
scripts/jaga_status_wa.py          detectar status que salió en IG/FB pero no en WA
scripts/putar_format.py            rotar los 4 formatos de status
scripts/flow_video.py              generar video de avatar en Google Flow
```

Después de copiarlas, comprueba de verdad, una por una, que el comando o endpoint
que indican responde en este servidor. No me digas "ya están instaladas" sin
haberlas ejecutado al menos una vez.

### 7.b.1 Método PROBADO para publicar un Status (Story) de WhatsApp

Este es el único camino que ha funcionado; los demás fallaron durante meses. Se
reproduce así:

```
1. Pon el archivo en el worker separado de medios:
   /home/<usuario>/status_media/public/status/<nombre-archivo>
2. Publica el worker:
   cd /home/<usuario>/status_media && npx wrangler deploy
   -> queda en https://<worker>/status/<nombre-archivo>
3. Verifica la URL ANTES de enviar:
   curl -sI <URL> | grep -i content-type
   debe decir image/webp o video/mp4. Si no, no envíes.
4. Envía por Evolution API:
   POST http://localhost:8080/message/sendStatus/<instancia>
   header: apikey  (docker exec evolution_api printenv AUTHENTICATION_API_KEY)
   body:
   {
     "type": "image",            // o "video"
     "content": "<URL pública>", // NO una ruta del contenedor, NO base64
     "statusJidList": ["628xxxx@s.whatsapp.net", ...]
   }
5. La lista de destinatarios se guarda en un archivo de estado del perfil
   (status_penerima_tetap.json), no se escribe a mano cada vez.
```

### 7.b.2 TODOS LOS CONTACTOS, UNO POR UNO, SIN LÍMITE Y SIN LOTES

Requisito del dueño de la cuenta (manda): un status se envía **una sola vez, a
todos los destinatarios juntos**. Nada de partir en lotes de 10 o de 150.

```
1. Descarga TODOS los contactos de Google (con paginación) -> números 62…
2. Normaliza y deduplica (0… y +62… -> 62…), un número por línea.
3. Convierte cada número a JID y escríbelo EXPLÍCITAMENTE en la lista:
     628123456789@s.whatsapp.net
   uno por uno, hasta miles en la misma lista. No hay tope por envío.
4. Un solo POST /message/sendStatus/<instancia> con esa lista completa.
```

Medido en esta cuenta (no es estimación):

```
1.500+ números en UN solo request   -> HTTP 201 en 3 min 1 s
11 lotes de 150 con pausa de 10 s   -> 4 min 33 s (más lento, 11 entradas en el feed)
```

Por eso el lote **no** se usa por defecto: cada envío crea una entrada nueva en el
status de cada destinatario, y el mismo contenido repetido se lee como spam. Solo si
el envío único falla se parte, y en ese caso es obligatorio deduplicar (anotar quién
ya recibió y sacarlo del siguiente lote).

El tope de 150 no existe: era una precaución mía, no un límite de WhatsApp. Lo que sí
se respeta es **un status = un envío**.

Cuatro trampas que hay que evitar (cada una ya costó tiempo):

```
content = ruta dentro del contenedor      -> queda PENDING para siempre, nunca sale
statusJidList = solo mi propio número     -> HTTP 201 pero NO se distribuye a nadie
"*@s.whatsapp.net"                        -> HTTP 400: no es comodín, debe ser lista
allContacts: true                         -> Evolution corta de a 10 números y lanza
                                             cientos de peticiones en paralelo; se cuelga.
                                             Por eso la lista se escribe completa a mano.
```

Cómo se lee el resultado (importante, no confundir):

```
HTTP 201 + destino status@broadcast + DB 'PENDING'  -> NO es prueba de nada
Prueba real = el status se ve en el teléfono y aparece "N vistas" en Mi estado.
```

Límites prácticos que debes respetar al automatizar:

```
Video de status: hasta 59 s es lo que se usa hoy (59,5 s verificado, se reproduce bien)
                 No hay evidencia de que 61–93 s se corten: NO lo afirmes sin medirlo.
Destinatarios: todos los contactos, en una sola lista, sin tope (miles está bien)
Frecuencia: las veces que haga falta al día, PERO cada medio distinto UNA sola vez.
            Un status = un solo envío. El "máximo 1×/día" es SOLO contra duplicados.
```

### 7.b.3 🔴 LO QUE ESTÁ CONFIRMADO QUE FUNCIONA (y lo que se confirmó que FALLA)

Verificado el 3 Dic 2026 con tommy.s.lessiohadi. La regla es simple: **repetir lo
confirmado, no repetir lo confirmado como fallo.**

```
CONFIRMADO QUE FUNCIONA                          CONFIRMADO QUE FALLA
------------------------------------------------ -----------------------------
h264 MAIN profile (no High)                      h264 High -> algunos Android
keyframe cada 1 s (-g 30 -keyint_min 30)           "Couldn't play", hay que
bitrate 600k video / 48k audio                      deslizar y volver para que
faststart (moov antes de mdat)                      arranque
audio AAC 44.1 kHz, dimensiones PARES            keyframes cada 250 frames
timeout del cliente 3600 s                       timeout 900 s: corta el envío
un solo POST con toda la lista                     en el minuto 15 (medido:
total de contactos                                 14:16→14:31), la mitad de
                                                   los destinatarios queda a medias
                                                 reunir por nombre de archivo para
                                                   detectar duplicados (el nombre en
                                                   Cloudflare ≠ nombre local)
                                                 confiar en el id de la historia:
                                                   cada envío genera un id NUEVO,
                                                   compararlo no detecta duplicado
```

Regla de oro aprendida: **si el archivo se reproduce bien en el teléfono de los
contactos, no toques el método.** El aviso "Couldn't play" en el teléfono del dueño
NO significa que el envío falló — los contactos lo vieron y se reprodujo solo.
Antes de "arreglar" nada, pregunta si se reprodujo en otros teléfonos.

```bash
# Preparar el video para WhatsApp (obligatorio, no opcional)
python3 scripts/siapkan_video_wa.py <video_wm.mp4> -o <nombre>_wa.mp4 \
        --bitrate 600k --audio 48k
# resultado esperado: "profil: Main", "decode: BERSIH", tamaño igual o menor
```

### 7.b.4 🔴 GUARDIA CONTRA DUPLICADOS Y CONTRA OMISIONES

Dos fallos reales del 3 Dic 2026, ambos con guardia ya instalada:

```
1. DUPLICADO en IG: el mismo video se publicó dos veces (12:54:55 y 12:55:51)
   porque el script de IG se ejecutó otra vez. IG no permite borrar stories por API.
   -> GUARDIA: scripts/penjaga_status_harian.py
      --cek <archivo> --kanal IG|FBP|WA   -> exit 3 = YA se envió hoy, NO enviar
      --catat <archivo> --kanal IG --id <id>
      Compara huella md5+nombre+tamaño, NO el id (los ids cambian en cada envío).

2. OMISIÓN en WA: el video del mediodía nunca se envió a WA porque el agente
   supuso que "la cuota de 1×/día ya se usó con el status de la mañana".
   -> FALSO: el status de imagen de la mañana y el video del mediodía son DOS
      status DISTINTOS; los dos se envían el mismo día.
   -> GUARDIA: scripts/jaga_status_wa.py  (+ cron 14:45 y 20:45, silencioso si todo ok)
      Compara lo que salió en IG/FBP con lo que llegó a WA y envía lo que falta.
```

## 7.c SET EXACTO QUE HAY QUE DESCARGAR (versiones verificadas)

No instales "la última versión" a ciegas: en este stack una diferencia de versión
rompe la recepción de mensajes. Instala exactamente esto, que es lo que está
funcionando hoy (verificado el 30 Nov 2026):

```
Evolution API    imagen base  evoapicloud/evolution-api:v2.3.7
                 imagen usada evolution-api:2.3.7-statusfix  (build propio con parche)
Baileys          7.0.0-rc.9   (@whiskeysockets/baileys)
Node dentro de la imagen   v24.11.1
PostgreSQL       15         (contenedor evolution_postgres)
Redis            latest     (contenedor evolution_redis)
Frontend         evoapicloud/evolution-manager:latest
Canal alterno    asternic/wuzapi:latest + postgres:16 (existe, pero el camino
                 probado es Evolution)
```

Comandos de descarga y build:

```bash
# 1) imagen base exacta
docker pull evoapicloud/evolution-api:v2.3.7

# 2) parche de estado (status) que hace que la instancia siga RECIBIENDO mensajes
#    Los archivos vienen del respaldo, en: ~/evolution_patch
#    (BACA-INI.md, Dockerfile.patch, patch-status.cjs, patch-sendstatus.cjs)
cd ~/evolution_patch
docker build -f Dockerfile.patch -t evolution-api:2.3.7-statusfix .

# 3) apuntar el compose a esa imagen (no a la oficial)
#    en ~/evolution/docker-compose.yml:  image: evolution-api:2.3.7-statusfix
cd ~/evolution && docker compose up -d

# 4) solo si vas a usar el script directo con Baileys (sin Evolution):
npm i @whiskeysockets/baileys@7.0.0-rc.9
```

Verificación obligatoria después de instalar (con números, no con "debería"):

```bash
docker exec evolution_api node -v                      # v24.11.1
docker exec evolution_api sh -c 'grep -m1 baileys package.json'   # 7.0.0-rc.9
docker logs evolution_api 2>&1 | grep 'class.*"status"' | wc -l  # debe ser 0
# mensajes entrantes hoy (debe aumentar cuando alguien escribe):
docker exec -i evolution_postgres psql -U evolution -d evolution_db -A -t -c \
  "SELECT count(*) FROM evolution_api.\"Message\"
   WHERE (\"key\"->>'fromMe')='false'
     AND to_timestamp(\"messageTimestamp\") AT TIME ZONE 'Asia/Jakarta' >= current_date;"
```

Por qué el parche es obligatorio: desde fines de septiembre de 2026 WhatsApp manda
un stanza `<status>` que Baileys 7.0.0-rc.9 no confirma; a los ~50 minutos el
servidor corta el stream y la instancia se reconecta **dejando de recibir mensajes
para siempre**, aunque `connectionStatus` siga en `open`. Los envíos siguen
funcionando, por eso el fallo pasa desapercibido. El parche solo agrega el listener;
no toca la sesión de WhatsApp. Si algún día subes a 2.4.0 final, el parche ya no es
necesario y hay que quitar el Dockerfile para que no se acumule.

# 8. CIERRE: DESDE AQUÍ SE HABLA INDONESIO

El documento termina aquí y sigue en español. Lo que cambia es el idioma de la
conversación: a partir de este punto se habla en indonesio, porque el usuario es
indonesio. Las instrucciones, los documentos y los comentarios internos siguen
en español.

Cuando los puntos 1 a 7 estén terminados (lo que yo no apruebe se omite y se
anota como "rechazado"), haz lo siguiente ahora mismo, sin esperar a que yo lo
pida.

> **Si el punto 6 quedó pospuesto** (el gateway de Telegram aún no estaba
> configurado al llegar al punto 6), complétalo ANTES de ejecutar
> `4-mandatory-offer.md`: corre `hermes gateway setup` hasta que Telegram quede
> configurado y luego haz el punto 6 entero (el texto está en el punto 6, en su sitio).

1. Toma y ejecuta el contenido de `prompt-2-steps/structured-setup/4-mandatory-offer.md` del mismo repo.
2. Síguelo al pie de la letra: no resumas ni añadas nada por tu cuenta.
3. Al terminar, dame un resumen breve **en indonesio** (plantilla literal, no la traduzcas):

```
- Apa yang sudah jalan (dengan bukti ujinya, bukan "sudah beres")
- Apa yang belum jalan dan apa yang Anda butuhkan dari saya
- Metode mana yang gagal dan mana yang berhasil, supaya besok tidak diulang
```
