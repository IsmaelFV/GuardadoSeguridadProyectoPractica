import type { SupabaseClient } from '@supabase/supabase-js';
import type { Database, User } from '@lib/supabase/types';
import { z } from 'zod';

/* ── Zod schemas ─────────────────────────────────────────── */

export const profileSchema = z.object({
  name: z
    .string()
    .min(2, 'El nombre debe tener al menos 2 caracteres')
    .max(100, 'El nombre no puede superar 100 caracteres')
    .trim(),
});

export const passwordSchema = z
  .object({
    currentPassword: z.string().min(1, 'La contraseña actual es obligatoria'),
    newPassword: z
      .string()
      .min(8, 'La nueva contraseña debe tener al menos 8 caracteres')
      .max(72, 'La contraseña no puede superar 72 caracteres'),
    confirmPassword: z.string(),
  })
  .refine((d) => d.newPassword === d.confirmPassword, {
    message: 'Las contraseñas no coinciden',
    path: ['confirmPassword'],
  });

export const preferencesSchema = z.object({
  notify_email: z.boolean().optional(),
  notify_in_app: z.boolean().optional(),
  language: z.enum(['es', 'en']).optional(),
});

export type ProfileInput = z.infer<typeof profileSchema>;
export type PasswordInput = z.infer<typeof passwordSchema>;
export type PreferencesInput = z.infer<typeof preferencesSchema>;

export interface UserPreferences {
  notify_email: boolean;
  notify_in_app: boolean;
  language: 'es' | 'en';
}

const DEFAULT_PREFERENCES: UserPreferences = {
  notify_email: true,
  notify_in_app: true,
  language: 'es',
};

/* ── Queries ─────────────────────────────────────────────── */

type Client = SupabaseClient<Database>;

/** Fetch full profile from public.users + auth metadata */
export async function getProfile(supabase: Client, userId: string) {
  const { data, error } = await supabase
    .from('users')
    .select('*')
    .eq('id', userId)
    .single();

  if (error) throw new Error('No se pudo cargar el perfil');
  return data as User;
}

/** Update display name in both public.users and auth metadata */
export async function updateProfile(
  supabase: Client,
  userId: string,
  input: ProfileInput,
) {
  // 1. Update auth user metadata
  const { error: authErr } = await supabase.auth.updateUser({
    data: { name: input.name },
  });
  if (authErr) throw new Error(authErr.message);

  // 2. Update public.users row
  const { error: dbErr } = await (supabase
    .from('users') as ReturnType<Client['from']>)
    .update({ name: input.name })
    .eq('id', userId) as unknown as { error: { message: string } | null };

  if (dbErr) throw new Error(dbErr.message);
}

/** Change password via Supabase Auth */
export async function changePassword(
  supabase: Client,
  input: PasswordInput,
) {
  const { error } = await supabase.auth.updateUser({
    password: input.newPassword,
  });
  if (error) throw new Error(error.message);
}

/** Read preferences from auth user_metadata */
export async function getPreferences(supabase: Client): Promise<UserPreferences> {
  const {
    data: { user },
    error,
  } = await supabase.auth.getUser();

  if (error || !user) return { ...DEFAULT_PREFERENCES };

  const meta = (user.user_metadata ?? {}) as Record<string, unknown>;
  return {
    notify_email: typeof meta.notify_email === 'boolean' ? meta.notify_email : DEFAULT_PREFERENCES.notify_email,
    notify_in_app: typeof meta.notify_in_app === 'boolean' ? meta.notify_in_app : DEFAULT_PREFERENCES.notify_in_app,
    language: meta.language === 'en' ? 'en' : DEFAULT_PREFERENCES.language,
  };
}

/** Save preferences into auth user_metadata */
export async function updatePreferences(
  supabase: Client,
  input: PreferencesInput,
) {
  const { error } = await supabase.auth.updateUser({ data: input });
  if (error) throw new Error(error.message);
}
