# TaskFlowIA — Frontend 🚀

> Plataforma SaaS multiempresa de gestión de proyectos, control de tiempo e inteligencia artificial.
> **Rama Actual:** `frontend` (Prototipo UI Flutter)

[![Flutter](https://img.shields.io/badge/Frontend-Flutter-02569B?logo=flutter)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## 📌 Estado de la Rama (`frontend`)

Esta rama aloja la aplicación cliente de **TaskFlowIA** desarrollada completamente en **Flutter**. 
Actualmente funciona como un **prototipo de interfaz de usuario con datos simulados (mocked data)**. El objetivo primordial de esta iteración es perfeccionar el flujo de usuario, establecer firmemente el sistema de diseño visual (CROMA) e interacciones, y preparar las estructuras de vistas antes de inyectar las conexiones a la API REST (Supabase / Laravel backend).

---

## 🎨 Diseño y Concepto Visual (CROMA UI)

### Concepto: *Urban street meets digital tool*
Inspirado en fanzines, señalética urbana y ropa técnica (Carhartt, Arc'teryx, CP Company). Todo en nuestra plataforma es puramente **funcional**, sin dejar espacio para decoraciones innecesarias. La interfaz no grita pidiendo atención, sino que "habla en voz baja pero con pura autoridad."

### Estilo General
Aprovechamos un diseño **Dark UI extremo**:
- Un fondo casi negro total cuyas superficies se logran diferenciar mediante saltos mínimos de tan solo 1 o 2 tonos en la escala de luminosidad. 
- La profundidad y las jerarquías se construyen a través de las divisiones y el espacio en blanco, **sin gradientes, ni sombras dramáticas, ni brillos**. 
- Los elementos son deliberadamente cuadrados o duros: el máximo de redondear esquinas (`border-radius`) es de 4px a 6px.
- Los bordes sirven de estructura visible; delimitan la caja arquitectónica, no embellecen.

### Layout
La interfaz sigue una distribución de 3 columnas pensada minuciosamente para computadoras de escritorio. 
El espacio vacío (white-space) no es en absoluto una falla, de hecho comunica el grueso de la jerarquía visual de la herramienta: se usan "menos cards, pero con más aire". 
- **Regla inquebrantable:** Si un componente o panel en el diseño falla en contener información valiosa dentro de sí, simplemente *no existe* en pantalla.

### Paleta de Colores
La estética huye por completo del arco iris y paletas coloridas clásicas en software y se ciñe a un uso agresivamente restringido del color, donde el ojo sabe rápidamente qué mirar:

- **Bases y Superficies**
  * `--bg-root`: `#0c0c0c` (Fondo Negro base)
  * `--bg-surface`: `#131313` (Color de Cards y Paneles)
  * `--bg-raised`: `#1a1a1a` (Para Hover o estado Elevado)
  * `--border`: `#252525` (Bordes estructurales)
  * `--border-active`: `#3a3a3a` (Foco explícito o elemento seleccionado)

- **El Único Acento Absoluto** 
  * `--accent`: `#e8ff00` (Amarillo señal). Es la única inyección central de atención en todo el proyecto.
  * `--accent-bg`: `#111200` (Oscurecido para fondos detrás de accent)

- **Feedback e Información Semántica Muted** 
  * Estados como Pendiente (`#3a3a3a`), En Progreso (`#e8a020`), Terminado (`#2d6a4f`) y Urgente (`#8b1a1a`) se pintan de forma muy apagada e intencional para nunca robar atención al acento principal.
  * Jerarquía de Texto: `Text-Hi` (#efefef) define el esqueleto, `Text-Mid` (#707070) acompaña las descripciones y `Text-Lo` (#3a3a3a) muta información terciaria.

### Especificaciones de Interfaz (Bloques de Diseño)

- **Sidebar (Panel Lateral):** Fondo intencionalmente más oscuro (#0a0a0a) que todo el lienzo de contenido central para alejarlo tridimensionalmente. Aquí no hay íconos ilustrados gruesos, solo trazos finísimos (stroke de 1px). En vez de cambiar el color del fondo para seleccionar, se usa una estricta "línea vertical lateral" de 2 píxeles con el acento Amarillo.
- **Header:** Carece de barroquismo; fechas en código monoespaciado, barra de búsqueda en tono rígido y un usuario purificado donde la inicial reemplaza retratos fotográficos cargados de detalle.
- **Tarjetas Centrales (Cards):** 
  - *Banner de Tareas:* Números de display macizos saltan a la vista dictando el paso, en nuestro característico y exclusivo color #e8ff00, emparejado con llamadas a la acción en botones densos, geométricos y sólidos (sin radios redondeados).
  - *Sprint Card:* Sin gradiente púrpura original. Adopta bordes limpios en acento. Los diagramas circulares y los contadores se transforman en representaciones espartanas tipográficas o colores sólidos sobre un canvas inmensamente oscuro.
  - *Listado de tareas:* Se omiten puntos cromáticos extravagantes; los estados (TODO, IN PROGRESS) se escriben firmemente en mayúsculas dentro de etiquetas grisáceas. Avatares neutros de personas, descripciones mudas.
- **Panel Lateral Derecho:** Conversaciones limpias donde el peso de fuente (700 Bold vs 400 Normal) es el único indicador de la vigencia de un mensaje, reemplazando a círculos coloridos y fastidiosos de "no leído".

### Tipografía
- **Display / Números grandes:** `IBM Plex Mono` — fuente altamente ingenieril y monoespaciada con gran impacto numérico y métrico (Pesos 500-700).
- **Lectura UI / Navegación / Guías:** `DM Sans` — fuente neogrotesca y neutral que acompaña al conjunto de forma sobria. Opciones secundarias forjan un uso persistente del UpperCase puro (Mayúsculas) y espaciado interlineado de barrido rápido.

### Reglas de Oro Definitivas

1. **Un solo color de acento** en toda la interfaz (`#e8ff00`). El resto es estricta escala de grises.
2. **Cero Ilustraciones.** Lo que deba comunicar, debe lograrse usando el tamaño de su propia tipografía o recurriendo a grandes cifras numéricas.
3. **Improvisación con Degradados prohibida.** Ni los fondos, botones ni diagramas (charts) los llevan.
4. **Cero Sombreado (`box-shadows`).** Se prohíbe el uso de sombras para elevar los elementos. Un fondo más claro sobre uno más oscuro crea suficiente profundidad visual.
5. El **espacio vacío jamás es un error**. Enfatiza silencios visuales directivos.
6. **Bordes como Arquitectura.** Sirven como alambres visuales, siempre 1 píxel y de bajísimo color. Jamás como simple adorno exterior.
7. **Todo elemento que no tenga información que comunicar no existe en el layout.**

---

## ✨ Funcionalidades y Componentes Implementados

A lo largo de los sprints enfocados en la UI, se ha construido:

1. **Autenticación e Identidad Visual**: Formularios y Landing elements integrados bajo las pautas de estilo.
2. **Dashboard Responsivo**: Vistas adaptadas meticulosamente para escritorio grande, tablets y formatos móviles, ocultando y reordenando componentes (paneles laterales, menús).
3. **Workspace y Settings**: Configuraciones a nivel global, incluyendo conmutadores rápidos de temas (Oscuro/Claro).
4. **Interactividad Avanzada y Dinámica**:
   - Menús laterales con animaciones fluidas (Hover transitions) basadas en `MouseRegion`.
   - **Cursor Personalizado Global**: El proyecto implementa directamente una anulación en el entorno Web para esconder el mouse del navegador a favor de un *Dot minimalista programático* que se adapta al modo Oscuro o Claro para realzar la inmersión del usuario.
5. **Panel del Administrador (Tenant)**: Componentes para visualizar miembros del equipo, facturación y resumen de los Sprints.

---

## 🛠 Entorno de Desarrollo

Este prototipo usa `Provider` (Riverpod) para transicionar y reaccionar a flujos de la vista (como temas y estado de cursores) y `GoRouter` para la navegación por URLs.



<p align="center">
  Desarrollado con ❤️ como proyecto de prácticas 2º DAM · Victoria Institute of Technology
</p>
