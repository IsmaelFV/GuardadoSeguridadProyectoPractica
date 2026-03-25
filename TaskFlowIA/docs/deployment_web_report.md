# Deployment — TaskFlowIA Web (SSR / Node.js)

## Resumen

Se configuró la aplicación web Astro SSR para despliegue en producción con Node.js standalone, incluyendo soporte para Docker y variables de entorno dinámicas.

---

## Arquitectura de despliegue

| Componente | Detalle |
|------------|---------|
| Framework | Astro 5.x SSR |
| Adapter | `@astrojs/node` — modo `standalone` |
| Runtime | Node.js 20 (Alpine en Docker) |
| Entry point | `dist/server/entry.mjs` |
| Health check | `GET /api/health` → `{ status, timestamp }` |

---

## Variables de entorno

| Variable | Requerida | Default | Descripción |
|----------|-----------|---------|-------------|
| `PUBLIC_SUPABASE_URL` | ✅ | — | URL del proyecto Supabase |
| `PUBLIC_SUPABASE_ANON_KEY` | ✅ | — | Clave anon (pública, expuesta al cliente) |
| `SUPABASE_SERVICE_ROLE_KEY` | ✅ | — | Clave service-role (server-only, nunca al cliente) |
| `PORT` | ❌ | `4321` | Puerto HTTP |
| `HOST` | ❌ | `0.0.0.0` | Dirección de binding |
| `SITE_URL` | ❌ | `https://taskflowai.com` | Origen canónico (CSRF, sitemap, OG) |

Ver `.env.example` para referencia completa.

---

## Ejecución sin Docker

```bash
# 1. Instalar dependencias
npm ci

# 2. Configurar variables de entorno
cp .env.example .env
# Editar .env con valores reales

# 3. Build de producción
npm run build

# 4. Iniciar servidor
npm run start          # equivale a: node dist/server/entry.mjs

# 5. Verificar
curl http://localhost:4321/api/health
# → {"status":"ok","timestamp":"..."}
```

---

## Docker

### Build de la imagen

```bash
docker build -t taskflowia-web .
```

### Ejecución

```bash
docker run -d \
  --name taskflowia-web \
  -p 4321:4321 \
  -e PUBLIC_SUPABASE_URL=https://xxx.supabase.co \
  -e PUBLIC_SUPABASE_ANON_KEY=eyJ... \
  -e SUPABASE_SERVICE_ROLE_KEY=eyJ... \
  -e SITE_URL=https://taskflowai.com \
  taskflowia-web
```

### Dockerfile — diseño multi-stage

| Stage | Base | Propósito |
|-------|------|-----------|
| `build` | `node:20-alpine` | `npm ci` + `astro build` |
| `runtime` | `node:20-alpine` | Solo deps de producción + `dist/` |

Características de seguridad:
- **USER node** — el proceso no corre como root
- **HEALTHCHECK** — `wget` a `/api/health` cada 30 s (start-period 10 s, 3 retries)
- **Imagen mínima** — solo `dist/` y dependencias de producción copiadas al runtime

### Health check

```bash
docker inspect --format='{{.State.Health.Status}}' taskflowia-web
# → healthy
```

---

## Reverse proxy (ejemplo Nginx)

```nginx
upstream astro {
    server 127.0.0.1:4321;
}

server {
    listen 443 ssl http2;
    server_name taskflowai.com;

    location / {
        proxy_pass http://astro;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

> Si se usa reverse proxy, considerar `HOST=127.0.0.1` para no exponer el puerto directamente.

---

## Checklist de despliegue

- [ ] Variables de entorno configuradas (`.env` o secrets del orquestador)
- [ ] `npm run build` o `docker build` exitoso
- [ ] `/api/health` responde 200
- [ ] Reverse proxy configurado con TLS
- [ ] Headers de seguridad activos (verificar con `securityheaders.com`)
- [ ] Logs monitoreados (stdout/stderr del proceso Node)
- [ ] Backups de Supabase configurados

---

## Archivos modificados / creados

| Archivo | Acción | Detalle |
|---------|--------|---------|
| `web/astro.config.mjs` | Modificado | PORT, HOST, SITE_URL dinámicos desde `process.env` |
| `web/package.json` | Modificado | Script `"start"` → `node dist/server/entry.mjs` |
| `web/.env.example` | Modificado | Expandido con PORT, HOST, SITE_URL, E2E vars |
| `web/Dockerfile` | Creado | Multi-stage node:20-alpine, HEALTHCHECK, USER node |
| `web/.dockerignore` | Creado | Excluye node_modules, dist, .env, tests, .git |
| `docs/deployment_web_report.md` | Creado | Este documento |
