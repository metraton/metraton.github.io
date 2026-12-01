---
title: "Context Design & Agentic Deployment: synthesis and Spanish outline"
---
### Synthesis (for the impatient)

* **Hypothesis:** context > prompt.
* **Method:** Triad (Coding Best Practices, Planning & Execution, Project Context) as rules → initial plan with Cursor → Spec‑Kit turns it into atomic, testable tasks.
* **Execution:** Claude Code + subagents + routing + commands/hooks. Sessions as WIP.
* **Result:** 4 apps, tests/docs/security, 100% agentic with supervision. Room to improve: long‑run stability, session restore, routing precision, context compression.

—

**Title:** Context Design & Agentic Deployment

---

# Article Title / Título del artículo

**EN:** Context Design & Agentic Deployment
**ES:** Diseño de Contexto y Despliegue Agéntico

---

## 1) From Idea to Initiative: AAXIS R&D

**ES:** De la idea a la iniciativa: AAXIS R&D

**Big picture / Síntesis**

* **Start:** recibo el encargo R&D (desplegar una iniciativa IA en GKE con estándares AAXIS).
* **Why different:** decido no hacerlo “como siempre”, sino con enfoque **agéntico**.
* **Risks:** percepción cultural ("IA = flojera"), plazos y calidad esperada.
* **Boundaries:** entorno **non‑prod**, estándares y artefactos existentes.
* **Goal:** **“100% agéntico con supervisión”**; entregables y trazabilidad claras.
* **End:** acepto el reto y fijo la apuesta metodológica.

---

## 2) From Prompt to Context: ContextOps — The Triad

**ES:** Del prompt al contexto: ContextOps — La tríada

**Hipótesis:** **contexto > prompt** (del mito del “genio” al diseño de contexto).

**La Tríada (definición actualizada):**

1. **Coding Best Practices** (`coding-best-practices.mdc`)

   * Principios y estándares de implementación: IaC, GitOps, contenedorización, pipelines CI/CD, seguridad básica de artefactos, naming, versionado, convenciones de repos y documentación.
   * En una frase: *cómo debe escribirse y estructurarse todo lo que el sistema produce*.
2. **Planning & Execution** (`planning-execution.mdc`)

   * Metodología para convertir objetivos en **planes** y **tareas atómicas** con **tests ejecutables** (bash/CLI). Cada tarea nace con su verificación (SLI, `gcloud`, `kubectl`, etc.).
   * En una frase: *cómo planifico, descompongo y verifico paso a paso*.
3. **Project Context** (`project-context.mdc`)

   * **Contexto específico del proyecto**: rutas, nombres de recursos, parámetros de despliegue, entornos, dependencias, credenciales/roles (principio de least‑privilege), y cualquier dato operativo relevante para ese proyecto.
   * En una frase: *qué hace único a este proyecto y dónde está cada cosa*.

**Aplicación inicial:**

* Codifico la tríada en **reglas de Cursor** y políticas operativas.
* Con esas reglas, **Cursor** genera el **plan inicial** y empiezo a **ejecutar tareas**; en paralelo, **Claude Desktop + MCP FileSystem** crean/ajustan tareas en el repo.

**Cierre:** funciona, pero empieza a **devorar tokens/suscripción**; necesito sistematizar mejor la planificación y la ejecución.

---

## 3) From Plan to Task: Spec‑Kit in Action

**ES:** Del plan a la tarea: Spec‑Kit en acción

**Dolor → decisión:** el costo en tokens y el contexto disperso me empujan a **sistematizar**.

**Dos líneas de estudio:**

* **Self‑Driving Development (SDD)** → descubro **Spec‑Kit** (flujo `/specify → /plan → /tasks`).
* **Context Engineering** → reducir ruido y elevar señal con contexto mínimo suficiente.

**Qué aporta Spec‑Kit:**

* Uso mi **plan actualizado** para responder su Q&A y generar **tareas atómicas comprobables**.
* Backlog más **específico, compacto y verificable**; menos archivos sueltos.

**Pero…** el gasto de tokens al **ejecutar** sigue alto → necesito mayor eficiencia operativa.

**Cierre:** “todos los caminos llevan a **Claude Code**”.

---

## 4) Distributed Context: Subagents & Routing

**ES:** Contexto distribuido: Subagentes & Routing

**Arranque:** adopto **Claude Code** (extensión en Cursor) para ejecutar con más control y eficiencia.

**Subagentes (insight clave):** dividir el contexto y **especializar**. Defino cinco subagentes:

* **terraform-architect**, **devops-developer**, **gitops-operator** (infra/entrega)
* **aws-troubleshooter**, **gcp-troubleshooter** (diagnóstico/monitoreo)

**Routing:** creo un **enrutador** que, al crear tareas, lee su **metadata** y calcula **pesos** para sugerir el subagente más adecuado (con *fallback* y niveles de seguridad).

**Comandos & hooks:**

* **`enrich`**: inyecta metadata en el template (tags, `agent_hint`, `tier`, archivos detectados, señales de prioridad/skill) — **WIP** para afinar precisión.
* **`new task`**: crea tareas “en vuelo” (p. ej., `T013B`) con el mismo formato enriquecido.
* **`save session`**: persiste la sesión para corridas largas; **hooks** pre/post para *dry‑run*, allowlist y confirmaciones.

**Sesiones:** puedo **guardar/cargar**; falta medir cuánto contexto restaura y cuándo conviene.

**Cierre:** con **contexto distribuido + subagentes + routing + guardarraíles**, la ejecución se vuelve más **predecible y segura**.

---

## 5) Beyond the Empty Shell

**ES:** Más allá del cascarón vacío

**Disparo:** con el **template enriquecido**, ejecuto `tasks`; el LLM **genera** y **completa** tareas con la metadata; comienzo a **ejecutar** de inmediato.

**Lo “mágico” en pantalla:** los **subagentes** hacen exactamente su parte (comandos/outputs) y el **LLM principal** analiza resultados y decide pasos siguientes.

**Paralelismo observado:** varias tareas corren a la vez; impactante, aunque **no siempre estable** (colgadas/callbacks poco claros en algunos runs).

**Entrega:** apps **funcionales**; **tests** end‑to‑end, **docs** en repo, artefactos con estándares de **seguridad** y **GitOps**; **100% agéntico con supervisión** logrado.

**Cierre:** funciona y aporta valor real; pendientes: **estabilidad** en corridas largas, validar **sesiones**, afinar **ruteo** y **compresión** de contexto. Moraleja: no es magia; es **plan + contexto** bien diseñados.
