$root = "c:\Users\rafae\Desktop\Practicas\TaskFlowIA\lib"

$replacements = [ordered]@{
    "Ingresa al espacio y continÃºa con la configuración inicial."  = "Ingresa al espacio y continúa con la configuración inicial."
    "La acción existe en la interfaz pero aÃºn no tiene lógica real." = "La acción existe en la interfaz pero aún no tiene lógica real."
    "Ingresa al espacio y continúa con la configuracin inicial."    = "Ingresa al espacio y continúa con la configuración inicial."
    "NÃºmero inválido"                                              = "Número inválido"
    "role: 'lder de proyecto'"                                      = "role: 'líder de proyecto'"
    "Se necesita una decisin sobre la poltica antes de conectar la API." = "Se necesita una decisión sobre la política antes de conectar la API."
    "eyebrow: 'Personalizacin'"                                     = "eyebrow: 'Personalización'"
    "del cursor para tu sesin."                                     = "del cursor para tu sesión."
    "heroLabel: 'Configuracin visual universal'"                    = "heroLabel: 'Configuración visual universal'"
    "sesiones y polticas"                                           = "sesiones y políticas"
    "expiracin de tokens, backups y auditora."                      = "expiración de tokens, backups y auditoría."
    "title: 'Sesin y expiracin'"                                    = "title: 'Sesión y expiración'"
    "subtitle: 'Parmetros mock para SPA y mobile.'"                 = "subtitle: 'Parámetros mock para SPA y mobile.'"
    "muestra Ãºnicamente el nombre"                                  = "muestra únicamente el nombre"
    "Un solo tenant â€" solo mostrar"                               = "Un solo tenant – solo mostrar"
    "MÃºltiples tenants â€" selector"                               = "Múltiples tenants – selector"
    "Rutas pÃºblicas (sin autenticación"                            = "Rutas públicas (sin autenticación"
    "EvalÃºa si GoRouter"                                           = "Evalúa si GoRouter"
    "re-evalÃºa el redirect"                                        = "re-evalúa el redirect"
    "re-evalÃºe los redirects"                                      = "re-evalúe los redirects"
    "ruta pÃºblica â†' redirigir"                                   = "ruta pública → redirigir"
    "ChangeNotifier â€" puente"                                     = "ChangeNotifier – puente"
    "Instancia Ãºnica del repositorio de time tracking."            = "Instancia única del repositorio de time tracking."
    "Instancia Ãºnica del repositorio de miembros."                 = "Instancia única del repositorio de miembros."
    "Instancia Ãºnica del repositorio de autenticación."            = "Instancia única del repositorio de autenticación."
    "Instancia Ãºnica del repositorio de dashboard."                = "Instancia única del repositorio de dashboard."
    "Instancia Ãºnica del repositorio de adjuntos."                 = "Instancia única del repositorio de adjuntos."
    "Instancia Ãºnica del repositorio de notificaciones."           = "Instancia única del repositorio de notificaciones."
    "Instancia Ãºnica del repositorio de proyectos."                = "Instancia única del repositorio de proyectos."
    "Instancia Ãºnica del repositorio de tareas."                   = "Instancia única del repositorio de tareas."
    "Instancia Ãºnica del repositorio de reportes."                 = "Instancia única del repositorio de reportes."
    "Icono segÃºn extensión"                                        = "Icono según extensión"
    "Muestra un overlay con las Ãºltimas notificaciones"            = "Muestra un overlay con las últimas notificaciones"
    "Footer â€" ir a página"                                        = "Footer – ir a página"
    "GoRouter re-evalÃºa los redirects"                             = "GoRouter re-evalúa los redirects"
    "del workspace (Ãºltimas entradas"                              = "del workspace (últimas entradas"
    "NÃºmero de notificaciones"                                     = "Número de notificaciones"
    "Devuelve el nÃºmero total de proyectos"                        = "Devuelve el número total de proyectos"
    "Devuelve el nÃºmero total de tareas"                           = "Devuelve el número total de tareas"
    "Devuelve el nÃºmero de tareas completadas"                     = "Devuelve el número de tareas completadas"
    "Devuelve los IDs Ãºnicos de usuarios"                          = "Devuelve los IDs únicos de usuarios"
    "Devuelve las Ãºltimas entradas"                                = "Devuelve las últimas entradas"
    "Devuelve el nÃºmero de notificaciones"                         = "Devuelve el número de notificaciones"
    "Generación local simple â€" Supabase"                          = "Generación local simple – Supabase"
    "ya no es válido â€" limpiar"                                   = "ya no es válido – limpiar"
    "Sin tareas â†' reporte vacío"                                  = "Sin tareas → reporte vacío"
    "Obtener task_id â†' project_id"                                = "Obtener task_id → project_id"
    "en public.tasks â€" omitida"                                   = "en public.tasks – omitida"
    "â€" â€""                                                        = "– –"
    "Porcentaje de tareas completadas (0â€"100)."                    = "Porcentaje de tareas completadas (0–100)."
    "Lista de actividad reciente (Ãºltimos 10"                      = "Lista de actividad reciente (últimos 10"
    "? '`${_fmt(from!)} â€" `${_fmt(to!)}'"                         = "? '`${_fmt(from!)} – `${_fmt(to!)}'"
    "pÃºblico para uso desde"                                       = "público para uso desde"
    "â€" `${_fmt(to!)}"                                              = "– `${_fmt(to!)}"
}

$files = Get-ChildItem -Path $root -Recurse -Filter "*.dart"
$totalFixed = 0

foreach ($file in $files) {
    $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
    $changed = $false
    foreach ($key in $replacements.Keys) {
        if ($content.Contains($key)) {
            $content = $content.Replace($key, $replacements[$key])
            $changed = $true
        }
    }
    if ($changed) {
        [System.IO.File]::WriteAllText($file.FullName, $content, (New-Object System.Text.UTF8Encoding $false))
        Write-Host "Corregido: $($file.Name)"
        $totalFixed++
    }
}

Write-Host ""
Write-Host "Total archivos corregidos: $totalFixed"
