/** @type {import('tailwindcss').Config} */
export default {
  content: ['./src/**/*.{astro,html,js,jsx,md,mdx,svelte,ts,tsx,vue}'],
  theme: {
    extend: {
      colors: {
        primary: {
          50: '#f0ecff',
          100: '#ddd5ff',
          200: '#bfadff',
          300: '#9c80ff',
          400: '#7d57ff',
          500: '#6c47ff',
          600: '#5a2de6',
          700: '#4a22bf',
          800: '#3c1b99',
          900: '#2f1573',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
};
