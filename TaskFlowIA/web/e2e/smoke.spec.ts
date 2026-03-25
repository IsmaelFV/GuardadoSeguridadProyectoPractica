/**
 * Smoke E2E: Login → Tenant redirect → Dashboard.
 *
 * ⚠️  FLAKY AREA: Depends on a running Supabase instance and valid
 *     test credentials. CI should set E2E_EMAIL + E2E_PASSWORD env vars.
 *     If Supabase is offline, these tests will fail on the login step.
 *
 * When E2E_EMAIL is not set, the test degrades to verifying that the
 * login page renders and unauthenticated access redirects properly.
 */
import { test, expect } from '@playwright/test';

const email = process.env.E2E_EMAIL ?? '';
const password = process.env.E2E_PASSWORD ?? '';
const hasCredentials = email.length > 0 && password.length > 0;

test.describe('Smoke: Login → Dashboard', () => {
  test('login page renders correctly', async ({ page }) => {
    await page.goto('/login');
    // The page should contain a login form with email + password fields
    await expect(page.locator('input[type="email"], input[name="email"]')).toBeVisible({ timeout: 10_000 });
    await expect(page.locator('input[type="password"], input[name="password"]')).toBeVisible();
  });

  test('unauthenticated /dashboard redirects to /login', async ({ page }) => {
    await page.goto('/dashboard');
    // Should eventually land on /login (or show unauthorized)
    await page.waitForURL(/\/(login|auth)/, { timeout: 10_000 }).catch(() => {
      // Some implementations show inline 401 instead of redirect
    });
    const url = page.url();
    const isLoginOrDashboardBlocked =
      url.includes('/login') || url.includes('/auth') || (await page.content()).includes('Unauthorized');
    expect(isLoginOrDashboardBlocked).toBe(true);
  });

  test('full login flow reaches dashboard', async ({ page, browserName }) => {
    test.skip(!hasCredentials, 'E2E_EMAIL / E2E_PASSWORD not set — skipping authenticated test');

    await page.goto('/login');

    // Fill login form
    await page.locator('input[type="email"], input[name="email"]').fill(email);
    await page.locator('input[type="password"], input[name="password"]').fill(password);

    // Submit — click main button or form submit
    const submitBtn = page.locator('button[type="submit"], button:has-text("Iniciar"), button:has-text("Login")');
    await submitBtn.click();

    // Wait for navigation to dashboard or tenant selection
    await page.waitForURL(/\/(dashboard|tenant|onboarding)/, { timeout: 15_000 });
    const url = page.url();

    if (url.includes('/dashboard')) {
      // Direct to dashboard — verify key elements
      await expect(page.locator('h1, [data-testid="dashboard-title"]')).toBeVisible({ timeout: 5_000 });
    } else if (url.includes('/tenant') || url.includes('/onboarding')) {
      // Tenant selection / onboarding step
      await expect(page.locator('body')).toContainText(/.+/);
    }
  });
});

test.describe('Smoke: Health endpoint', () => {
  test('GET /api/health returns ok', async ({ request }) => {
    const res = await request.get('/api/health');
    expect(res.status()).toBe(200);
    const body = await res.json();
    expect(body.status).toBe('ok');
  });
});
