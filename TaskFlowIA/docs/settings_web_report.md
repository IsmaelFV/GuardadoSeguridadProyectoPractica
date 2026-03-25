# Settings Module — Web Report

## Resumen

Módulo de configuración de usuario para la web de TaskFlowAI. Permite al usuario actualizar su perfil, gestionar preferencias de notificación/idioma y cambiar su contraseña. Toda la validación se realiza con **Zod** tanto en servidor como en cliente.

## Archivos creados

| Archivo | Descripción |
|---------|-------------|
| `web/src/lib/repositories/profileRepository.ts` | Repositorio con queries, schemas Zod y funciones para perfil, preferencias y contraseña |
| `web/src/pages/api/settings/profile.ts` | API POST — actualiza nombre en `public.users` + `auth.users.user_metadata` |
| `web/src/pages/api/settings/password.ts` | API POST — cambio de contraseña vía `supabase.auth.updateUser` |
| `web/src/pages/api/settings/preferences.ts` | API POST — guarda preferencias (notificaciones, idioma) en `auth.users.user_metadata` |
| `web/src/pages/app/settings/index.astro` | Página con 3 pestañas: Perfil, Preferencias, Seguridad |

## Archivos modificados

| Archivo | Cambio |
|---------|--------|
| `web/src/components/common/Header.astro` | Icono de engranaje (⚙) con enlace a `/app/settings` junto a NotificationBell |

## Arquitectura

### Almacenamiento de datos

- **Perfil (nombre)**: se actualiza en *dos* lugares simultáneamente:
  1. `public.users.name` — tabla con RLS (UPDATE self)
  2. `auth.users.raw_user_meta_data.name` — vía `supabase.auth.updateUser({ data })`
- **Preferencias**: almacenadas en `auth.users.raw_user_meta_data` (campos `notify_email`, `notify_in_app`, `language`). No requiere tabla adicional.
- **Contraseña**: vía `supabase.auth.updateUser({ password })`.

### Schemas Zod

| Schema | Validaciones |
|--------|-------------|
| `profileSchema` | `name`: 2-100 chars, trim |
| `passwordSchema` | `currentPassword` requerido, `newPassword` 8-72 chars, `confirmPassword` debe coincidir |
| `preferencesSchema` | `notify_email` boolean, `notify_in_app` boolean, `language` enum('es','en') |

### UI

Página única `/app/settings` con navegación por pestañas:

1. **Perfil** — Nombre editable, email (solo lectura), fecha de alta
2. **Preferencias** — Toggles para notificaciones email/app, selector de idioma
3. **Seguridad** — Formulario de cambio de contraseña con 3 campos

### Patron de API

Todos los endpoints siguen el patrón existente:
```
POST /api/settings/{action}
→ createServerSupabase(request)
→ requireUser(supabase)
→ Zod parse body
→ repository function
→ JSON response + Set-Cookie headers
```

## Gaps conocidos

| Prioridad | Gap | Impacto |
|-----------|-----|---------|
| P2 | El email no se puede cambiar desde la UI (requiere flujo de verificación Supabase) | Bajo — decisión de diseño |
| P2 | `currentPassword` se envía pero Supabase `updateUser` no lo verifica (solo valida sesión activa) | Medio — se podría usar `signInWithPassword` para verificar antes |
| P3 | Las preferencias de notificación se almacenan pero aún no se consumen en el backend de notificaciones | Bajo — requiere lógica en Edge Functions |

## Validación

- ✅ `npx astro check` — 0 errores (warnings preexistentes no relacionados)
- ✅ `npm run build` — Build completo sin errores
