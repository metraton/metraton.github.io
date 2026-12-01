---
title: "OpenClaw sandbox seguro"
---
# jaguilar@openclaw-sandbox~/openclaw-setup % : openclaw start-secure

Paso por aquí a compartir mi experiencia y lo que armé después de varios días con OpenClaw.

Si no lo conoces: es un agente de IA cuya particularidad es su naturaleza proactiva. Tiene distintos mecanismos que le permiten ejecutar tareas de forma planificada, continua y autónoma, dándole control total al sistema en el que se instala. También es posible conectarlo a apps de mensajería (Telegram, WhatsApp), validar tu calendario, correo, con herramientas push/pull, y si te atreves lo suficiente, puede actuar en tu nombre.

Es uno de los proyectos con más tracción ahora mismo en el mundo agéntico—probablemente la punta de lanza de lo que viene en los próximos 6 meses.

Llevo ~40 horas en los últimos 4 días buscando cómo usarlo sin exponer todo. Esto es a lo que llegué.

---

## El Problema Real

Hay dos frentes abiertos—uno es de diseño: las credenciales y los datos que compartes con el agente se guardan en texto plano en disco. El otro es inherente a la tecnología actual: la fragilidad en el razonamiento y el prompt injection, donde datos externos pueden manipular el comportamiento del agente.

Cuando instalas OpenClaw de forma estándar, esto es lo que queda en tu disco:

```
~/.openclaw/
├── credentials/              # API keys en texto plano
├── agents/main/agent/
│   └── auth-profiles.json    # Más credenciales
├── openclaw.json             # Tokens de Telegram, etc.
└── workspace/                # Tu contexto, memoria, datos
    ├── SOUL.md               # Personalidad del agente
    ├── MEMORY.md             # Memoria a largo plazo
    ├── USER.md               # Información sobre ti
    └── memory/               # Logs diarios, contexto
```

Si alguien accede a tu máquina (malware, acceso físico, o simplemente un script malicioso), tiene todo. Y con "todo" me refiero a:

- Tus API keys ($$$)
- Tokens de acceso al agente
- Credenciales varias

Además de algo que pocos mencionan: todo el contexto que le has dado al agente sobre ti.

---

## La Solución: Tres Capas de Protección

Lo que construí es un wrapper que agrega tres capas de seguridad:

```
┌─────────────────────────────────────────────────────────────┐
│                    CADENA DE SEGURIDAD                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   Master Password (el único que necesitas recordar)         │
│        │                                                    │
│        ▼                                                    │
│   Vaultwarden ──────► Clave de encriptación (auto-generada) │
│        │                      │                             │
│        │                      ▼                             │
│        │              OpenClaw Agent Data                   │
│        │              ~/.openclaw-vault/ ◄──► ~/.openclaw/  │
│        │                                                    │
│        ▼                                                    │
│   API Keys, Tokens GW ──► Solo en RAM (/dev/shm)            │
│        │                                                    │
│        ▼                                                    │
│   OpenClaw Gateway                                          │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### Capa 1: Un Password para Todo (Vaultwarden)

Vaultwarden es un gestor de passwords auto-hosteado. En lugar de guardar credenciales en archivos, las guardo aquí—cifradas con un master password.

**¿Por qué usar un gestor de passwords?**

Porque necesito tanto asegurar mis datos sensibles como controlar lo que el *agente* genere.

Vaultwarden corre local, con dos cuentas separadas:
- **Admin**: Acceso total (tú)
- **Agent**: Acceso solo a su colección `Agent` (vía token de sesión)

El agente nunca ve sus propias credenciales—el launcher genera un token de sesión efímero que se regenera en cada inicio. Esto nos da la posibilidad de dar o quitar acceso a datos sensibles al agente, dependiendo de nuestro nivel de confianza.

### Capa 2: Datos Encriptados en Reposo (gocryptfs)

No solo bastaba con asegurarme de no filtrar ningún dato sensible—también tenía que proteger la información que el agente guarda sobre mí.

Toda esa información vive en el directorio `~/.openclaw/`. Se encripta automáticamente cuando OpenClaw no está corriendo:

```bash
ls ~/.openclaw/
# Vacío - no hay nada que robar

ls ~/.openclaw-vault/
# Archivos encriptados - gibberish sin la clave
```

**¿Cómo funciona la clave?**

En la primera ejecución, el launcher genera una clave de encriptación aleatoria y la guarda en Vaultwarden. Tú nunca la ves ni necesitas recordarla.

```
Master Password (en tu memoria)
       │
       ▼
   Vaultwarden
       │
       ├──► Clave de encriptación ──► Encripta ~/.openclaw/
       ├──► Gateway Token (auto-generado)
       └──► API Key de Anthropic (lo configuras una vez)
```

**Solo hay dos passwords que importan:**
- **Master Password** - Desbloquea Vaultwarden (como sudo)
- **Password de Linux** - Protege tu sesión

Todo lo demás es derivado. Cambiar tu Master Password protege todo automáticamente—no hay pasos extra.

### Capa 3: Credenciales Solo en RAM

El mejor enfoque para evitar persistir datos sensibles en disco. Los secretos se escriben en RAM (tmpfs) para que el contenedor de OpenClaw pueda accederlos en runtime. Este directorio tiene permisos `700`—solo tu usuario puede leerlo. Cuando detienes OpenClaw, los secretos se borran. Si tu PC crashea, la RAM se pierde de todas formas.

---

## Cómo Funciona

**Al iniciar (`start-secure`):**
1. Ingresas tu **Master Password**
2. Vaultwarden desbloquea y provee la clave de encriptación
3. Los datos locales se desencriptan (`~/.openclaw-vault/` → `~/.openclaw/`)
4. Los secretos se cargan en RAM (`/dev/shm/`)
5. El Gateway arranca con los secretos montados

**Al detener:**
1. El Gateway se detiene
2. Los secretos se borran de RAM
3. Los datos locales se encriptan (vault desmontado)

---

## Secretos

| Secreto | ¿Auto-generado? | ¿Qué hacer? |
|---------|-----------------|-------------|
| Clave de encriptación | Sí | Nada—se genera y guarda automáticamente |
| Gateway Token | Sí | Nada—se genera y guarda automáticamente |
| API Key de Anthropic | No | Te lo pide en la primera ejecución |
| Telegram Token | No | Opcional (BotFather) |

---

## Primera Instalación

Cuando ejecutas `./openclaw start-secure` por primera vez:

1. Vaultwarden se instala automáticamente con cuentas pre-configuradas
2. Los tokens de encriptación y gateway se generan automáticamente
3. Verás credenciales temporales para acceder al UI
4. Accede a https://localhost:8443

> El navegador mostrará una advertencia de certificado—esto es normal y seguro para localhost (el tráfico nunca sale de tu máquina). Acepta el certificado una vez y el navegador lo recordará.

5. Cambia el password del admin
6. Si no tienes API key de Anthropic, el launcher te lo pedirá
7. OpenClaw se instala y arranca

> **Nota WSL2:** Usa el modo NAT por defecto. No uses `networkingMode=mirrored` en tu `.wslconfig` ya que rompe el routing de localhost.

---

## Hardening Adicional (Docker + Host)

El launcher también aplica hardening al contenedor:

| Medida | Por qué |
|--------|---------|
| `cap_drop: ALL` | Sin capacidades de Linux innecesarias |
| `no-new-privileges` | Previene escalación de privilegios |
| `read_only: true` | Filesystem del contenedor solo lectura |
| `tmpfs /tmp` | Temporales en RAM, no en disco |
| Memory limits | 2GB máximo, evita DoS |

### En tu host (importante)

```bash
# Verificar que sudo pide password
sudo -n true 2>&1 || echo "OK: sudo requiere password"

# Salir del grupo docker (si estás)
sudo gpasswd -d $USER docker

# Reiniciar WSL
wsl --shutdown
```

Estar en el grupo `docker` = tener acceso root. Cualquier script podría acceder a todos los contenedores y sus secrets.

---

## ¿Qué Nivel de Seguridad Logra Esto?

Seamos honestos sobre los threat models:

| Escenario | Protección |
|-----------|------------|
| Malware buscando archivos de credenciales | ✅ No encuentra nada en disco |
| Acceso físico mientras PC apagado | ✅ Todo encriptado |
| Acceso físico mientras OpenClaw corre | ⚠️ Requiere tu sesión de Linux |
| Prompt injection via email/mensaje | ⚠️ Mitigado parcialmente (SOUL.md) |
| Atacante con acceso root a tu máquina | ❌ Game over (pero siempre lo es) |

No es perfecta—ninguna solución lo es. Pero eleva significativamente la barra.

---

## Lo que Sigue

Este es un punto de partida, no un destino. Ahora comenzaré a configurarlo y usarlo en el día a día a ver cómo se comporta.

El repositorio está público. Si ves algo que se puede mejorar—un hueco de seguridad, una simplificación, una mejor práctica—abre un issue o PR. Esto es para la comunidad.

---

## Reflexión Final

OpenClaw representa algo más grande que una herramienta: es un preview de cómo vamos a interactuar con software en los próximos años. Agentes que nos conocen, que actúan en nuestro nombre, que extienden nuestras capacidades.

Pero esa promesa solo se materializa si podemos confiar en ellos. Y la confianza se construye con transparencia, control, y capas de protección que fallen gracefully.

No pretendo haber resuelto el problema—solo encontré un equilibrio que me deja dormir tranquilo mientras experimento con el futuro.

---

**Repositorio:** [github.com/metraton/openclaw-setup](https://github.com/metraton/openclaw-setup)

*¿Preguntas, sugerencias, o encontraste un bug? Abre un issue.*
