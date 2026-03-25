/**
 * Configuración central del sitio.
 * Úsalo como fuente de verdad para nombre, descripción, navegación y enlaces.
 */

export const SITE = {
  name: 'TaskFlowAI',
  tagline: 'Tu plataforma inteligente de gestión.',
  description:
    'TaskFlowAI — Tu plataforma inteligente de gestión de equipos y proyectos.',
  url: 'https://taskflowai.com',
  ogImage: '/og-image.png',
  twitter: '@taskflowai',
  locale: 'es-ES',
} as const;

export const NAV_LINKS = [
  { href: '/', label: 'Inicio' },
  { href: '/features', label: 'Funciones' },
  { href: '/pricing', label: 'Precios' },
  { href: '/about', label: 'Nosotros' },
] as const;

export const FOOTER_LINKS = [
  {
    heading: 'Producto',
    links: [
      { href: '/features', label: 'Funciones' },
      { href: '/pricing', label: 'Precios' },
      { href: '/changelog', label: 'Novedades' },
    ],
  },
  {
    heading: 'Empresa',
    links: [
      { href: '/about', label: 'Nosotros' },
      { href: '/blog', label: 'Blog' },
      { href: '/contact', label: 'Contacto' },
    ],
  },
  {
    heading: 'Legal',
    links: [
      { href: '/privacy', label: 'Privacidad' },
      { href: '/terms', label: 'Términos' },
    ],
  },
] as const;
