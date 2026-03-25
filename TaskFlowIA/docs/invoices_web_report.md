# Módulo de Facturación (Invoices) — Web Report

## Resumen

Se implementó el módulo de facturación en el frontend web (Astro SSR), permitiendo a usuarios con rol `admin_empresa` o `jefe_proyecto` generar, listar, ver y descargar facturas basadas en registros de tiempo de un proyecto y período determinado.

## Archivos creados / modificados

### Nuevos

| Archivo | Descripción |
|---------|-------------|
| `web/src/lib/repositories/billingRepository.ts` | Repository: CRUD de facturas, agregación de time_entries, render HTML de factura |
| `web/src/pages/api/invoices/create.ts` | API POST: crea factura con líneas (service client para bypass RLS) |
| `web/src/pages/api/invoices/download.ts` | API GET: genera HTML imprimible/descargable de una factura |
| `web/src/pages/app/invoices/index.astro` | Página: lista de facturas con stats (total facturado, cantidad) |
| `web/src/pages/app/invoices/new.astro` | Página: formulario para generar nueva factura |
| `web/src/pages/app/invoices/[id].astro` | Página: detalle de factura con líneas desglosadas |

### Modificados

| Archivo | Cambio |
|---------|--------|
| `web/src/components/common/Header.astro` | Añadido icono de facturación (documento) en la barra de navegación |

## Arquitectura

### Flujo de creación de factura

1. Usuario selecciona proyecto, cliente, período y tarifa/hora en `new.astro`
2. Frontend envía POST a `/api/invoices/create`
3. API valida permisos (`userIsAdminOrJefe`) y campos
4. Repository usa `createServiceClient()` (service_role, bypass RLS) porque las tablas `invoices` e `invoice_lines` **no tienen política INSERT** — están diseñadas para inserción solo desde backend
5. Se consultan `time_entries` del proyecto/período, se agrupan por tarea
6. Se calcula: `amount = (minutes / 60) × rate_per_hour` por cada tarea
7. Se inserta factura + líneas en una secuencia
8. Se redirige al detalle de la factura creada

### Lectura

- Las consultas SELECT usan el cliente Supabase del usuario (respetan RLS)
- Solo `admin_empresa` y `jefe_proyecto` tienen permiso SELECT en `invoices`

### Descarga / PDF

- Se genera un documento HTML con estilos print-friendly
- Incluye botón "Imprimir / Guardar PDF" que invoca `window.print()`
- Se sirve como `text/html` desde `/api/invoices/download?id=<uuid>`

## Esquema de base de datos utilizado

### `invoices`
- `id` UUID PK
- `tenant_id` FK tenants
- `project_id` FK projects
- `customer` TEXT NOT NULL
- `period_start` DATE
- `period_end` DATE
- `total_amount` NUMERIC(12,2)
- `pdf_path` TEXT nullable (sin uso actual — requiere bucket de Storage)

### `invoice_lines`
- `id` UUID PK
- `tenant_id` FK tenants
- `invoice_id` FK invoices (CASCADE)
- `task_id` FK tasks
- `minutes` INTEGER
- `rate` NUMERIC(10,2)
- `amount` NUMERIC(12,2)

## RBAC

| Acción | Requisito |
|--------|-----------|
| Ver lista de facturas | `admin_empresa` o `jefe_proyecto` |
| Create factura | `admin_empresa` o `jefe_proyecto` (API valida + service client INSERT) |
| Ver detalle | `admin_empresa` o `jefe_proyecto` |
| Descargar HTML | `admin_empresa` o `jefe_proyecto` |

## Gaps conocidos y trabajo futuro

### Backend

1. **Bucket de Storage `invoices`**: No existe la migración SQL que lo cree. Cuando se implemente, las facturas podrían almacenar PDFs reales en `invoices/{tenant_id}/{invoice_id}.pdf`.
2. **Edge Function `invoices-generate`**: Mencionada en README, nunca implementada. Permitiría generación real de PDF con Puppeteer/wkhtmltopdf.
3. **Políticas INSERT/UPDATE/DELETE**: Las tablas solo permiten SELECT desde el cliente. La creación se hace con service_role. Si se quiere permitir edición desde el frontend, se necesitan nuevas políticas RLS.

### Frontend

4. **Filtros en la lista**: Se podría añadir filtrado por proyecto, rango de fechas y búsqueda por cliente.
5. **Edición/eliminación de facturas**: No implementada — requiere políticas RLS adicionales o uso de service client.
6. **Generación de PDF real**: Actualmente se genera HTML imprimible. Un PDF nativo requiere una librería server-side (Puppeteer, jsPDF) o un servicio externo.

## Validación

```
astro check  → 0 errors, 0 warnings, 16 hints (pre-existentes)
npm run build → Complete! (4.65s)
eslint (archivos nuevos) → 0 errors
```
