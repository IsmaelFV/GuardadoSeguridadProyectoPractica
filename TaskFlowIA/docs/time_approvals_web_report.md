# Time Approvals — Web Module Report

## Estado: Pendiente de migración backend

### Resumen

Se implementó la estructura completa para el flujo de aprobación de tiempos
(Admin / Jefe de proyecto), pero la funcionalidad está **bloqueada** porque
el esquema actual de `time_entries` no incluye columnas de aprobación.

La UI muestra una pantalla informativa con los cambios requeridos en el backend.
Cuando se aplique la migración, solo será necesario activar las queries en el
repositorio (`timeApprovalRepository.ts`) y actualizar la flag
`isApprovalSchemaReady`.

---

## Archivos creados / modificados

| Archivo | Tipo | Descripción |
|---------|------|-------------|
| `web/src/lib/repositories/timeApprovalRepository.ts` | **Nuevo** | Repositorio stub: tipos, feature-flag, funciones placeholder |
| `web/src/pages/app/time/approvals.astro` | **Nuevo** | Página de aprobaciones con fallback informativo |
| `web/src/pages/api/time/approvals/list.ts` | **Nuevo** | GET — lista pendientes (devuelve vacío hasta migración) |
| `web/src/pages/api/time/approvals/approve.ts` | **Nuevo** | POST — aprobar entrada (501 hasta migración) |
| `web/src/pages/api/time/approvals/reject.ts` | **Nuevo** | POST — rechazar entrada (501 hasta migración) |
| `web/src/pages/app/time/index.astro` | **Modificado** | Botón "Aprobaciones" visible solo para admin/jefe |

---

## Arquitectura

### RBAC

- La página `/app/time/approvals` redirige a `/app/time` si el usuario no
  tiene rol `admin_empresa` o `jefe_proyecto`.
- Los 3 endpoints API verifican el rol antes de procesar; devuelven 403 si
  no tiene permisos.
- El botón en el Timesheet solo se renderiza server-side para usuarios con rol.

### Feature flag — `isApprovalSchemaReady()`

Función en `timeApprovalRepository.ts` que actualmente retorna `false`.
Cuando el backend tenga las columnas de aprobación, se puede cambiar a
una comprobación dinámica consultando la columna `status` de `time_entries`.

### Flujo esperado (post-migración)

1. El usuario registra tiempo → `status = 'pending'` por defecto.
2. Admin/Jefe accede a `/app/time/approvals` → ve registros pendientes.
3. Puede **Aprobar** (→ `status = 'approved'`, `approved_by`, `approved_at`)
   o **Rechazar** (→ `status = 'rejected'`).
4. El usuario ve el estado de sus registros en su Timesheet.

---

## Migración SQL requerida

```sql
-- 1. Agregar columnas de aprobación a time_entries
ALTER TABLE public.time_entries
  ADD COLUMN status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'approved', 'rejected')),
  ADD COLUMN approved_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  ADD COLUMN approved_at TIMESTAMPTZ;

-- 2. Índice para listar pendientes por tenant
CREATE INDEX idx_time_entries_approval
  ON public.time_entries (tenant_id, status)
  WHERE status = 'pending';

-- 3. Política RLS: solo admin/jefe puede cambiar estado de aprobación
CREATE POLICY time_entries_approve ON public.time_entries
  FOR UPDATE
  USING (
    tenant_id = (SELECT tenant_id FROM public.users WHERE id = auth.uid())
    AND user_has_role('admin_empresa') OR user_has_role('jefe_proyecto')
  )
  WITH CHECK (
    tenant_id = (SELECT tenant_id FROM public.users WHERE id = auth.uid())
  );
```

---

## Gaps conocidos

| # | Gap | Impacto | Solución |
|---|-----|---------|----------|
| 1 | Sin columnas `status`, `approved_by`, `approved_at` | Feature completa bloqueada | Aplicar migración SQL arriba |
| 2 | Sin política DELETE en `time_entries` | Delete funciona a nivel app pero falla en DB | Agregar `CREATE POLICY time_entries_delete ...` |
| 3 | Sin notificación al usuario | El usuario no se entera si aprueban/rechazan | Integrar con módulo de notificaciones |
| 4 | Sin historial de cambios | No queda registro de quién cambió qué | Considerar tabla `time_approval_history` |

---

## Validación

```
astro check  → 0 errors, 0 warnings
tsc --noEmit → 0 errors
npm run build → Complete!
```

---

## Próximos pasos

1. Aplicar migración SQL con columnas de aprobación.
2. Actualizar `isApprovalSchemaReady()` para detectar columnas dinámicamente.
3. Implementar queries reales en `listPendingApprovals`, `approveTimeEntry`,
   `rejectTimeEntry`.
4. Añadir componente `ApprovalQueue` con tabla interactiva.
5. Integrar notificaciones para aprobar/rechazar.
