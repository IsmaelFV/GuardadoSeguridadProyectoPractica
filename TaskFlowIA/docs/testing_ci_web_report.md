# Testing & CI Pipeline — Web Frontend Report

**Rama:** `fix/web/testing-ci`  
**Fecha:** 2025-06-12  
**Alcance:** `web/` — Vitest unit tests, Playwright E2E smoke, GitHub Actions CI

---

## Resumen ejecutivo

Se implementó una pipeline de quality gates automatizados para el frontend web (Astro SSR):
unit tests con Vitest (72 tests, 8 suites), smoke E2E con Playwright (login → dashboard),
y un workflow de GitHub Actions con 4 gates obligatorios + E2E opcional.

---

## 1. Configuración de Vitest (`web/vitest.config.ts`)

### Cambios realizados

- **Path aliases**: Se agregaron resoluciones para `@/`, `@lib/`, `@components/`, `@config/`, `@utils/` que matchean `tsconfig.json`
- **Setup file**: `src/__tests__/setup.ts` stub para `import.meta.env` (SITE, Supabase keys)
- **Environment**: `node` (sin DOM — las pruebas son server-side)

---

## 2. Unit Tests (72 tests, 8 suites)

### Nuevos test files

| Archivo | Tests | Cobertura |
|---|---|---|
| `src/__tests__/security/headers.test.ts` | 8 | SECURITY_HEADERS constantes, applySecurityHeaders preserva status/body/headers existentes |
| `src/__tests__/security/csrf.test.ts` | 13 | validateOrigin: GET pass, same-origin pass, localhost dev pass, cross-origin block, Referer fallback, missing headers |
| `src/__tests__/security/validate.test.ts` | 23 | Zod schemas (taskCreate, memberInvite, invoiceCreate, timeManual, projectMemberAdd), parseBody (valid/invalid JSON/schema violation), parseQuery |
| `src/__tests__/repositories/memberRepository.test.ts` | 8 | isAdmin (admin_empresa → true, jefe_proyecto → true, miembro → false, sin roles → false, null data), listMembers (join correcto, vacío, default role) |
| `src/__tests__/auth/helpers.test.ts` | 7 | getSession (auth/no-auth/error), getUser (profile/no-session), requireUser (ok/throws 401) |

### Pre-existentes (sin cambios)

| Archivo | Tests |
|---|---|
| `src/lib/health.test.ts` | 1 |
| `src/lib/http/cookies.test.ts` | 6 |
| `src/lib/supabase/types.test.ts` | 6 |

### Patrones de testing

- **Supabase mock**: Chainable mock builder que simula `.from('table').select().eq().single()` → resuelve a `{ data, error }`
- **Auth mock**: `supabase.auth.getSession()` mockeado con `vi.fn().mockResolvedValue()`
- **RBAC testing**: Se inyectan diferentes resultados de `user_roles` + `roles` para verificar que `isAdmin()` evalúa correctamente
- **Sin import.meta.env en tests**: Setup global provee stubs vía `vi.stubEnv()`

---

## 3. E2E Smoke Tests (Playwright)

### Configuración (`web/playwright.config.ts`)

- **Browser**: Chromium only (optimizar CI time)
- **webServer**: Arranca `npm run dev` automáticamente si no hay server corriendo
- **Retries**: 1 (para manejar flakiness de red)
- **Artifacts**: Screenshot on failure, trace on first retry

### Tests (`web/e2e/smoke.spec.ts`)

| Test | Tipo | Requiere credenciales |
|---|---|---|
| Login page renders correctly | ✅ Always runs | No |
| Unauthenticated /dashboard redirects to /login | ✅ Always runs | No |
| Full login → dashboard flow | ⏭️ Skip si no hay E2E_EMAIL | Sí |
| GET /api/health returns ok | ✅ Always runs | No |

### Variables de entorno requeridas (CI secrets)

```
E2E_EMAIL          — Email de usuario de prueba
E2E_PASSWORD       — Password de usuario de prueba
PUBLIC_SUPABASE_URL
PUBLIC_SUPABASE_ANON_KEY
SUPABASE_SERVICE_ROLE_KEY
```

### Áreas flaky documentadas

- **Login flow**: Depende de Supabase Auth service y credenciales válidas. Si Supabase está offline o rate-limited, el test falla. Mitigación: skip cuando no hay credenciales.
- **Redirect behavior**: Puede variar entre redirect 302 a /login vs render inline de 401. El test maneja ambos escenarios.

---

## 4. GitHub Actions CI (`.github/workflows/web.yml`)

### Job `quality` (obligatorio)

Ejecuta en todo push/PR a `develop` o `main` cuando cambian archivos en `web/`.

```
1. Checkout
2. Setup Node 20 + npm cache
3. npm ci
4. npm run lint         ← ESLint
5. npm run typecheck    ← astro check + tsc --noEmit
6. npm run test         ← Vitest (72 tests)
7. npm run build        ← Astro build
```

### Job `e2e` (opcional)

Solo se ejecuta en `push` (no en PRs) y requiere que `quality` pase primero. Necesita secrets de Supabase configurados en el repo.

```
1. Checkout
2. Setup Node 20 + npm cache
3. npm ci
4. Install Playwright Chromium + deps
5. Run Playwright tests
6. Upload report artifact (7 days retention)
```

### Concurrency

```yaml
concurrency:
  group: web-${{ github.ref }}
  cancel-in-progress: true
```

Evita builds duplicados en la misma rama.

---

## 5. Scripts npm añadidos

| Script | Comando |
|---|---|
| `test:e2e` | `playwright test` |
| `test:e2e:install` | `playwright install chromium` |

---

## 6. Archivos creados/modificados

### Nuevos (8)

| Archivo | Propósito |
|---|---|
| `web/src/__tests__/setup.ts` | Vitest global setup (env stubs) |
| `web/src/__tests__/helpers/mockSupabase.ts` | Supabase chainable mock factory |
| `web/src/__tests__/security/headers.test.ts` | Tests cabeceras de seguridad |
| `web/src/__tests__/security/csrf.test.ts` | Tests CSRF/Origin validation |
| `web/src/__tests__/security/validate.test.ts` | Tests Zod schemas + parseBody/parseQuery |
| `web/src/__tests__/repositories/memberRepository.test.ts` | Tests RBAC isAdmin + listMembers |
| `web/src/__tests__/auth/helpers.test.ts` | Tests auth helpers (getSession/getUser/requireUser) |
| `web/e2e/smoke.spec.ts` | Playwright E2E smoke tests |

### Configuraciones nuevas (2)

| Archivo | Propósito |
|---|---|
| `web/playwright.config.ts` | Playwright config (Chromium, webServer, retries) |
| `.github/workflows/web.yml` | GitHub Actions CI pipeline |

### Modificados (2)

| Archivo | Cambio |
|---|---|
| `web/vitest.config.ts` | Path aliases + setupFiles |
| `web/package.json` | Scripts test:e2e, test:e2e:install + @playwright/test dep |

---

## 7. Validación

```
npm run lint       → 1 error pre-existente (approvals.astro), 0 nuevos
npm run typecheck  → 0 errors, 0 warnings, 18 hints (pre-existentes)
npm run test       → 72 tests passed (8 suites)
npm run build      → ✓ Complete (7.94s)
```
