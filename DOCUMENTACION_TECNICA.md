# Documentación Técnica: TaskFlowIA

## 🎯 Propósito General del Proyecto

TaskFlowIA es una plataforma SaaS (Software as a Service) diseñada para resolver dos de los dolores de cabeza más habituales en las empresas que hacen software: **saber cuánto tiempo va a tardar realmente una tarea** y **tener pruebas reales de cuánto tiempo han gastado los programadores en hacerla (lo que llamamos trazabilidad)**. 

Para explicarlo de manera sencilla: Imagina que el cliente te contrata para que le hagas el "Login" de una App y tú le presupuestas 10 horas. Si tu programador no anota a qué hora empieza y a qué hora termina de picar código, cuando llegue el viernes y tú le preguntes "¿cuánto tardaste en eso?", te va a decir a ojo "pues unas 15 horas". Ahí la empresa ya ha perdido 5 horas de dinero que no puede cobrarle al cliente, porque nadie tiene registrado minuto a minuto dónde se fue el tiempo realmente.

**Con TaskFlowIA se acabó el calcular "a ojo".** El programador abre el programa, le da al botón de `Play` cuando va a empezar a trabajar, y le da al `Stop` cuando se va a comer.  Todo este tiempo se queda grabado de forma inmutable como una prueba en la base de datos asociada a esa tarea. Al terminar el mes, el Jefe de Proyecto aprieta un botón y la plataforma le saca un PDF perfecto donde le dice: *"Tu programador Pepito echó 12 horas y 14 minutos exactos en el Login, y el programador Juanito 6 horas exactas arreglando bugs"*. 

A eso es a lo que llamamos **"Trazabilidad del tiempo invertido"**: a saber exactamente dónde, cómo y durante cuántos minutos reales se ha ido el dinero y el esfuerzo de la empresa en un proyecto determinado, listo para facturárselo al cliente de forma transparente.

Además de resolver este caos organizativo, la plataforma integra **Inteligencia Artificial**. La IA lee de qué va la tarea y te avisa: *"Oye, cuidado, que esta tarea tiene pinta de tardar no 10 horas, sino 15, porque hay un riesgo de seguridad en cómo quieres hacerla"*. 

Todo esto está pensado para ser **Multiempresa (Multi-tenant)**, lo que significa que el código y el servidor son los mismos para todos, pero cada empresa que pague la suscripción tendrá sus datos blindados. La Inteligencia Artificial, las horas y los programadores de la Empresa A jamás se rozarán ni verán los de la Empresa B.

Al ser **Multiempresa (Multi-tenant)**, una única instalación del backend puede dar servicio a cientos de empresas de desarrollo distintas de forma concurrente, asegurando de forma extrema que una empresa jamás pueda ver los proyectos, usuarios o reportes financieros de otra.

---

## 🛠️ Herramientas a Utilizar y su Propósito Explicado Sencillo

### 1. El Motor de Datos y API Automática (Backend BaaS)
- **Herramienta:** Supabase (PostgreSQL)
- **¿Qué hace en cristiano?:** Es el nuevo cerebro principal. En lugar de programar a mano cada "endpoint" de la API, Supabase proporciona una base de datos PostgreSQL alojada en la nube que genera automáticamente la API REST (a través de PostgREST) y WebSockets en tiempo real. Flutter le pide directamente los datos a Supabase sin tener que pasar por un servidor intermedio.
- **Obtención oficial:** [Supabase](https://supabase.com)

### 2. Capa de Seguridad y Autenticación
- **Herramienta:** Supabase Auth y Row Level Security (RLS)
- **¿Qué hace en cristiano?:** Es el portero del club. Supabase se encarga de guardar los emails y contraseñas encriptadas, login con Google/Github o mandar emails de confirmación. Al entrar, te da un Token seguro. Además, gracias a las políticas RLS, se lo programamos a la base de datos para que por mucho que un hacker intente descargar datos de otra empresa, la propia base de datos impida físicamente devolver filas que no pertenezcan al 'tenant_id' logueado.

### 3. La Cara Visible (Frontend Web y Móvil)
- **Herramienta:** Flutter
- **¿Qué hace en cristiano?:** Antiguamente, para tener una app de móvil y otra de ordenador tenías que pagar a dos equipos distintos (uno en Java para Android y otro en React para Web). Flutter es como una impresora 3D: le escribes el código una única vez en un idioma llamado Dart, y él automáticamente "imprime" la App de Android, la de iOS y la web, y todas lucen exactamente con el mismo diseño moderno y atractivo.
- **Obtención oficial:** [Flutter Docs](https://flutter.dev)

### 4. Gestor de Tareas Pesadas (Workers en Segundo Plano)
- **Herramienta:** Laravel 12.x (PHP Framework)
- **¿Qué hace en cristiano?:** Ya que Supabase hace todo el trabajo de Base de Datos y login genérico, usamos a Laravel como un "Obrero Fantasma" en segundo plano. Flutter se conecta a Laravel de forma segura únicamente cuando hay cosas muy pesadas que hacer, como generar la Factura en PDF (Dompdf), hablar con OpenAI para estimar tareas sin exponer nuestra tarjeta de crédito de API Key, o escuchar las alertas que llegan de Github (Webhooks) para sincronizarlas luego a Supabase de forma relajada y segura.
- **Obtención oficial:** [Laravel - The PHP Framework For Web](https://laravel.com)

### 4.5. Inteligencia Artificial (El Ayudante Experto)
- **Herramienta:** OpenAI Responses API (Modelos GPT) con Structured Outputs.
- **¿Qué hace en cristiano?:** Es tu asesor conectado al sistema a través de Laravel. En vez de que ChatGPT te responda textualmente, obligamos a la IA a que solo nos devuelva código JSON. La IA lee la tarea y devuelve "15 horas, riesgo alto".

### 5. Programas Exrternos Conectados (Integraciones)
Son como los tentáculos de TaskFlowIA que se meten en otras aplicaciones que ya usas a diario:
- **GitHub / GitLab (Código):** Si un programador tuyo sube un archivo nuevo en Github y pone en el título "Acabé la Tarea 4", el tentáculo de TaskFlowIA lo lee en directo (mediante "Webhooks") y automáticamente marca la Tarea 4 como completada en nuestra app.
- **Notificaciones (FCM):** El encargado de que el móvil vibre en tu bolsillo diciéndote *"¡Te han asignado un nuevo proyecto!"*, igual que los mensajes de WhatsApp. Coste cero gracias a los servidores de Google FireBase.
- **Dompdf (Facturas):** Un robot que lee una pantalla de nuestra web y literalmente le saca una "fotocopia" matemática y la convierte en un archivo `.pdf` perfecto y listo para mandar al contable.
- **Google Calendar:** El tentáculo que coge las fechas límite de nuestras tareas y te las pinta directamente en tu calendario personal de Google para que te suenen los avisos.

---

## 🗄️ Esquema de la Base de Datos Explicado (Las tablas de Excel gigantes)

Para entender la base de datos, imagínate que son libros de Excel gigantes interconectados. Toda la seguridad gira en torno a una regla de oro (La norma Anti-BOLA): **En TODAS las tablas, existe la columna `tenant_id` (Id de la empresa)**. Si alguien hackeara el sistema o metiera mal un código, la plataforma jamás escupirá datos que no coincidan con su identificador de empresa.

### 🏢 Las Tablas Base (Quién entra)
1. **`tenants`:** Es el listado de las empresas clientes. Empresa 1: "Desarrollos Paco", Empresa 2: "Agencia Tech". Es la punta de la pirámide.
2. **`users`:** A qué personas pagamos nosotros (Empleados). Ejemplo: Juan, María. Todos los usuarios cuelgan, por obligación, de un "tenant".
3. **`roles` y `permissions`:** La etiqueta que le ponemos a Juan para decir si es el Jefe Supremo o un becario, restringiendo los botones que puede tocar en la app.

### 📂 Las Tablas de Gestión (El Tablero de Trabajo)
4. **`projects`:** Las cajas grandes. Por ejemplo: "Hacer la nueva tienda web de Zara". Aquí se dice qué presupuesto total en horas tenemos vendido (ej. 200 horas).
5. **`project_members`:** El pegamento. Le dice a la base de datos *"Juan tiene permiso para entrar en el proyecto de Zara bajo la jerarquía de Jefe"*.
6. **`milestones` (Hitos):** Fechas clave pintadas en rojo. Ej: "Etapa de diseño terminada el viernes 20". Son las fechas que mandaremos a Google Calendar.
7. **`tasks`:** Los post-its de toda la vida. Ej: "Botón de subir foto", "Corregir fallo de carga". Tienen al lado cuántas horas creemos que se va a tardar (estimate_minutes) y a quién le ha tocado picar tecla (assignee_id).
8. **`task_comments`:** El Whatsapp integrado debajo de cada tarea para que la gente debata qué color ponerle al post-it.

### ⏱️ Las Tablas del Dinero (Donde se guarda el Sudor)
9. **`timers`:** Cuando el desarrollador le da al `Play`, aquí se abre una fila que dice *"Paco acaba de ponerse a programar el Login a las 16:03:00"*. Si Paco apaga el ordenador de golpe, el sistema sabe que Paco está trabajando en directo.
10. **`time_entries`:** Cuando Paco le da al `Stop`, se destruye el cronómetro "en directo" (`timers`) y se guarda una copia en piedra aquí: *"Paco completó 43 minutos en el Login"*. Es inamovible. Es lo que se usa a fin de mes para cobrar.

### ⚙️ Las Tablas en la Sombra (Para los Robots Auditores)
11. **`notifications`:** Para que cuando te conectes al ordenador el martes, sepas que te llegó un aviso el lunes que no leíste.
12. **`invoices` e `invoice_lines`:** El registro del papel (Facturas). Guarda la foto de que al Proyecto Zara, del mes de Abril, se le facturaron 47 horas totales correspondientes a los `time_entries`.
13. **`audit_logs` (La Caja Negra del Avión):** Si un Jefe se enfada y elimina 20 proyectos o borra horas de trabajadores, todo eso se apunta en secreto aquí. En los juicios o despidos, la base de datos dice innegablemente que fue el usuario X quien borró a traición la información el martes a las cuatro de la madrugada.

---

## 🔒 Reglas Anti-Bomberos (Las Políticas Críticas)

1. **La barrera de seguridad invisible (Row Level Security):** Al usar Supabase, la seguridad no se gestiona en el Backend (Laravel), sino **directamente en PostgreSQL mediante RLS**. Le decimos a la base de datos unas reglas estrictas que dicen `"Una consulta solo devolverá datos si el auth.uid() coincide con el tenant_id válido"`. Si un desarrollador junior se equivoca en la App y pide *"dame todas las tareas"*, la base de datos lo bloquea nativamente y jamás se cruzarán los datos.
2. **Los Trabajadores Fantasmas (Jobs):** Generar una factura PDF tarda 4 segundos. En vez de dejar la pantalla de la App cargando o bloqueada esos 4 segundos enfadando al usuario, la aplicación lo envía a una lista de la compra lateral llamada "Cola" (Redis). La pantalla le devuelve de inmediato un *"Se está haciendo"*. En segundo plano, en el servidor oscuro, hay trabajadores "fantasmas" vaciando esa cola leyendo la lista de la compra mientras el cliente navega por otra parte.
3. **Paginación Inteligente a prueba de tontos:** Si hay 3 millones de registros guardados, si la API le manda 3 millones de post-its al móvil a la vez, el servidor estalla o el móvil se congela y se queda sin batería. El servidor siempre trocea artificialmente el resultado en paquetes de "Página 1 de X: Aquí llevas 20 tareas".
4. **Idempotencia (El rebote de las cosas dobles):** Imagina que Github se vuelve loco porque se les cae Internet, y nos manda el mismo mensaje automático tres veces: *"¡El código está listo!"*. Nosotros firmamos los mensajes de entrada con un número de ticket. Si el ticket `ID:50` llama a la puerta para avisarnos de algo y pasa, el servidor registra su cara. Si 3 horas después llega Github y vuelve a enviarnos el `ID:50`, la puerta ni se abre. Esto evita que se facturen cosas dobles, o que por un fallo técnico enviemos 14 notificaciones vibrantes al teléfono seguidas.
