# Project Detail & Member Management — Web Module Report

**Branch:** `fix/web/project-detail`  
**Base:** `fix/web/projects` (commit 1c5c62e)  
**Date:** 2025-01-XX

---

## Summary

This prompt adds the **project detail view** and **project member management** to the Astro SSR frontend. Users can now view project metadata, see assigned team members, and (with appropriate permissions) add, remove, or change the role of project members.

---

## Files Created

| File | Purpose |
|------|---------|
| `web/src/lib/repositories/projectMembersRepository.ts` | Data-access layer for project members (CRUD + available users query) |
| `web/src/pages/app/projects/[id]/index.astro` | Project detail page — metadata cards, member list, navigation tabs |
| `web/src/pages/app/projects/[id]/members.astro` | Member management page — add/remove members, change roles inline |
| `web/src/pages/api/projects/members/add.ts` | API route: POST — add a user to a project with a given role |
| `web/src/pages/api/projects/members/remove.ts` | API route: POST — remove a user from a project |
| `web/src/pages/api/projects/members/role.ts` | API route: POST — change a member's project role |

## Files Modified

| File | Change |
|------|--------|
| `web/src/pages/app/projects/index.astro` | Project cards now link to `/app/projects/:id` (detail) instead of `/app/projects/:id/edit` |

---

## Architecture

### Repository Layer (`projectMembersRepository.ts`)

Five functions, all tenant-scoped:

- **`getMembersWithUsers(supabase, tenantId, projectId)`** — Returns `MemberWithUser[]` (members enriched with `user_name` and `user_email`). Uses two queries since hand-written DB types don't support nested select generics.
- **`getAvailableUsers(supabase, tenantId, projectId)`** — Returns active tenant users that are NOT already project members. Used to populate the "add member" dropdown.
- **`addMember(supabase, tenantId, projectId, userId, role)`** — Inserts into `project_members`. RLS `pm_manage` policy enforces admin_empresa / jefe_proyecto.
- **`removeMember(supabase, tenantId, projectId, userId)`** — Deletes from `project_members`. Same RLS enforcement.
- **`changeMemberRole(supabase, tenantId, projectId, userId, newRole)`** — Updates `project_role`. Same RLS enforcement.

### Project Detail Page (`[id]/index.astro`)

- **Auth:** Inline via `createServerSupabase` + `getUser` → redirect to login if null.
- **Data:** Loads project, members with user info, and task count in parallel.
- **UI:** Status badge, project name/client, navigation tabs (Detail | Members | Edit), 6-card info grid (dates, budget hours, tasks, members, created), and a member list with avatars, names, emails, and role badges.

### Members Management Page (`[id]/members.astro`)

- **Auth:** Same inline pattern.
- **Add member form:** Dropdown of available users + role selector + submit button. Calls `/api/projects/members/add`.
- **Current members list:** Each row shows avatar, name, email, inline role `<select>` for live role changes, and a "Remove" button.
- **Role change:** `<select>` change event calls `/api/projects/members/role`. On error, reverts to previous value.
- **Remove:** Confirmation dialog → calls `/api/projects/members/remove` → removes row from DOM on success.

### API Routes

All three follow the established pattern:
1. `createServerSupabase(request)` → `requireUser(supabase)` (throws 401 if unauthenticated)
2. Parse JSON body with try/catch
3. Validate required fields (`project_id`, `user_id`, optionally `role`)
4. Call repository function with `user.tenant_id` scoping
5. Merge `Set-Cookie` headers on success response
6. Return JSON `{ ok: true, ... }` on success, `{ error: string }` on failure

---

## Security

- **Tenant isolation:** All queries filter by `tenant_id` from the authenticated user's profile. No cross-tenant access possible.
- **RLS enforcement:** Insert, update, and delete on `project_members` are protected by the `pm_manage` RLS policy, which only allows `admin_empresa` and `jefe_proyecto` roles.
- **Input validation:** All API routes validate required fields and role values server-side.
- **Authentication:** Every page and API route requires an authenticated session.

---

## Navigation Flow

```
/app/projects (list)
  └─ /app/projects/:id (detail)  ← NEW
       ├─ /app/projects/:id/members (manage members)  ← NEW
       └─ /app/projects/:id/edit (edit form)  ← existing
```

---

## Validation

| Check | Result |
|-------|--------|
| `npm run lint` | 0 errors, 1 pre-existing warning |
| `npx astro check` | 0 errors, 0 warnings |
| `npm run build` | ✅ Complete |
