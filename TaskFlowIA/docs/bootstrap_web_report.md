# Bootstrap Web Report — Astro SSR

**Rama:** `fix/web/bootstrap`  
**Fecha:** 2026-03-18  
**Estado:** ✅ Completo

---

## 1. Resumen

Se transformó la aplicación Astro en `web/` de un sitio estático (`output: 'static'`) a un servidor SSR (`output: 'server'`) con el adaptador `@astrojs/node` en modo standalone. Se integraron Tailwind CSS, ESLint, Prettier y Vitest como herramientas de desarrollo.

## 2. Estructura de directorios

```
web/
├── .env.example              # Variables de entorno (Supabase)
├── .gitignore                # .env ya excluido
├── .prettierrc               # Config Prettier + plugin Astro
├── .prettierignore
├── astro.config.mjs          # output: server, adapter: node, tailwind
├── eslint.config.js          # Flat config ESLint 9 + eslint-plugin-astro
├── package.json              # Scripts: dev, build, lint, typecheck, test, format
├── tailwind.config.mjs       # Theme extendido con paleta primary
├── tsconfig.json             # Paths: @lib/* agregado
├── vitest.config.ts          # Vitest con entorno node
└── src/
    ├── env.d.ts              # Tipos para ImportMetaEnv (Supabase)
    ├── lib/
    │   ├── supabase.ts       # Exporta URL, anon key, service role key
    │   └── health.test.ts    # Test unitario del endpoint /api/health
    ├── pages/
    │   ├── index.astro       # / (landing, sin cambios)
    │   ├── app/
    │   │   └── index.astro   # /app (dashboard placeholder)
    │   └── api/
    │       └── health.ts     # GET /api/health → { status, timestamp }
    ├── layouts/              # BaseLayout.astro, PageLayout.astro (existentes)
    ├── components/           # common/, sections/, ui/ (existentes)
    ├── styles/
    │   └── global.css        # Directivas @tailwind agregadas
    ├── config/
    ├── content/
    └── utils/
```

## 3. Scripts npm

| Script | Comando | Propósito |
|---|---|---|
| `dev` | `astro dev` | Servidor de desarrollo con HMR |
| `build` | `astro build` | Build SSR de producción |
| `preview` | `astro preview` | Preview del build de producción |
| `lint` | `eslint "src/**/*.{astro,ts,tsx,js}"` | Análisis estático |
| `lint:fix` | `eslint ... --fix` | Auto-fix de errores de lint |
| `typecheck` | `astro check && tsc --noEmit` | Verificación de tipos |
| `format` | `prettier --write ...` | Formateo automático |
| `format:check` | `prettier --check ...` | Verificación de formato |
| `test` | `vitest run` | Tests unitarios (una sola ejecución) |
| `test:watch` | `vitest` | Tests en modo watch |

## 4. Variables de entorno

Definidas en `.env.example` y tipadas en `src/env.d.ts`:

| Variable | Ámbito | Descripción |
|---|---|---|
| `PUBLIC_SUPABASE_URL` | Cliente + Servidor | URL del proyecto Supabase |
| `PUBLIC_SUPABASE_ANON_KEY` | Cliente + Servidor | Clave anónima (RLS aplica) |
| `SUPABASE_SERVICE_ROLE_KEY` | Solo servidor | Clave de servicio (bypass RLS) |

> Las variables con prefijo `PUBLIC_` son expuestas al cliente. `SUPABASE_SERVICE_ROLE_KEY` nunca se envía al navegador.

## 5. Decisiones técnicas

### SSR con @astrojs/node
- **Por qué:** Se necesita renderizado en servidor para autenticación, protección de rutas `/app/*`, y endpoints API.
- **Modo:** `standalone` — produce un servidor Node.js autocontenido.

### Tailwind CSS 3 vía @astrojs/tailwind
- **Por qué:** Consistencia con el sistema de diseño. Se mantienen los estilos globales CSS custom vars existentes y se agregan las directivas Tailwind.
- **Paleta:** `primary` (50–900) basada en `#6c47ff` del tema existente.

### ESLint 9 Flat Config
- **Por qué:** ESLint 9 depreca `.eslintrc`; se usa flat config nativo con `eslint-plugin-astro`.
- **Parser:** `@typescript-eslint/parser` para archivos `.ts/.tsx`.

### Prettier + prettier-plugin-astro
- **Por qué:** Formateo consistente de archivos `.astro` además de TS/CSS.

### Vitest
- **Por qué:** Compatible con el ecosistema Vite/Astro, rápido, sin configuración extra para ESM.

## 6. Endpoints API nuevos

| Ruta | Método | Respuesta |
|---|---|---|
| `/api/health` | `GET` | `{ "status": "ok", "timestamp": "..." }` |

## 7. Endpoints backend faltantes (notas del análisis)

Los siguientes endpoints están documentados en la arquitectura pero **no existen** como Edge Functions ni como rutas del backend actual:

| Endpoint | Tipo | Dependencia |
|---|---|---|
| `POST /api/invoices/{id}/generate-pdf` | Laravel | Dompdf |
| `POST /api/tasks/{id}/estimate` | Laravel | OpenAI Structured Outputs |
| `POST /webhooks/github` | Laravel | Webhook listener |
| `POST /api/notifications/send-push` | Laravel | FCM SDK |
| `POST /api/calendar/sync-milestones` | Edge Function / Laravel | Google Calendar API |

> Estos se implementarán como Edge Functions de Supabase o como endpoints SSR en Astro según se defina.

## 8. Validación

```
✅ npm install       — 587 paquetes, 0 errores
✅ npm run lint       — 0 errores, 1 warning (env.d.ts unused interface — esperado)
✅ npm run typecheck  — 0 errores (astro check + tsc --noEmit)
✅ npm run test       — 1 test passed (health endpoint)
✅ npm run build      — Server build completo en ~3s
```
