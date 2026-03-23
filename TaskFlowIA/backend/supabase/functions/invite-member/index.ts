import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

serve(async (req: Request) => {
  // Solo permitir POST
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Method not allowed' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const { email, role, tenantId } = await req.json();

    if (!email || !tenantId) {
      return new Response(
        JSON.stringify({ error: 'email y tenantId son requeridos' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Verificar que quien invoca es admin del tenant
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(
        JSON.stringify({ error: 'No autorizado' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Cliente con token del usuario para verificar permisos
    const userClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_ANON_KEY')!,
      { global: { headers: { Authorization: authHeader } } },
    );

    const { data: { user: caller }, error: authError } =
      await userClient.auth.getUser();

    if (authError || !caller) {
      return new Response(
        JSON.stringify({ error: 'Token inválido' }),
        { status: 401, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Verificar que el caller pertenece al tenant
    const { data: callerRow } = await userClient
      .from('users')
      .select('id, tenant_id')
      .eq('id', caller.id)
      .eq('tenant_id', tenantId)
      .single();

    if (!callerRow) {
      return new Response(
        JSON.stringify({ error: 'No perteneces a este tenant' }),
        { status: 403, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Cliente con service_role para operaciones admin
    const adminClient = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    );

    // Verificar que el caller tiene rol admin_empresa o jefe_proyecto
    const { data: callerRoles } = await adminClient
      .from('user_roles')
      .select('role_id, roles(name)')
      .eq('user_id', caller.id)
      .eq('tenant_id', tenantId);

    const callerRoleNames = (callerRoles ?? []).map(
      (r: any) => r.roles?.name,
    );

    const canInvite =
      callerRoleNames.includes('admin_empresa') ||
      callerRoleNames.includes('jefe_proyecto');

    if (!canInvite) {
      return new Response(
        JSON.stringify({ error: 'No tienes permisos para invitar miembros' }),
        { status: 403, headers: { 'Content-Type': 'application/json' } },
      );
    }

    // Invitar usuario por email — Supabase crea el auth.user y envía email
    const { data: invited, error: inviteError } =
      await adminClient.auth.admin.inviteUserByEmail(email, {
        data: {
          tenant_id: tenantId,
          role: role ?? 'miembro',
        },
      });

    if (inviteError) {
      return new Response(
        JSON.stringify({ error: inviteError.message }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    return new Response(
      JSON.stringify({
        success: true,
        userId: invited.user?.id,
        message: `Invitación enviada a ${email}`,
      }),
      { status: 200, headers: { 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ error: 'Error interno del servidor' }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});
