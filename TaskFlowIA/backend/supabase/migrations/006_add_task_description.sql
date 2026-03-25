-- ============================================================
-- TaskFlowIA · Migración 006 – TASK DESCRIPTION
-- Aplicar DESPUÉS de 005_task_attachments.sql
-- Añade la columna `description` a public.tasks para
-- permitir descripciones detalladas de cada tarea.
-- ============================================================

-- ============================================================
-- 1. COLUMNA DESCRIPTION EN TASKS
-- ============================================================

alter table public.tasks
  add column if not exists description text;

-- ============================================================
-- FIN DE MIGRACIÓN 006
-- ============================================================
