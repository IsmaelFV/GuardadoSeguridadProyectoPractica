/**
 * Formatea una fecha en formato largo localizado.
 * @example formatDate(new Date('2024-01-15')) → "15 de enero de 2024"
 */
export function formatDate(date: Date, locale = 'es-ES'): string {
  return date.toLocaleDateString(locale, {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
  });
}

/**
 * Formatea una fecha en formato corto.
 * @example formatDateShort(new Date('2024-01-15')) → "15 ene 2024"
 */
export function formatDateShort(date: Date, locale = 'es-ES'): string {
  return date.toLocaleDateString(locale, {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
  });
}
