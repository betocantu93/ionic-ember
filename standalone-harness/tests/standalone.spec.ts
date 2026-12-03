import { test, expect } from '@playwright/test';

test.describe('standalone (no Ember application)', () => {
  test('mounts Ionic components rendered by Glimmer, hydrated in ios mode', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('[data-test-title]')).toHaveText('Sin app de Ember');
    await expect(page.locator('ion-toggle')).toHaveClass(/hydrated/);
    await expect(page.locator('ion-toggle')).toHaveClass(/ios/);
    await expect(page.locator('html')).toHaveClass(/ion-ce/);
  });

  test('two-way bindings and a service shared between two mounts', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('[data-test-second]')).toHaveText('Ana · off');
    await page.locator('ion-toggle').click();
    await expect(page.locator('[data-test-state]')).toHaveText('on');
    await expect(page.locator('[data-test-second]')).toHaveText('Ana · on');

    const input = page.locator('ion-input input');
    await input.fill('Beto');
    await expect(page.locator('[data-test-greeting]')).toHaveText('Hola Beto');
    await expect(page.locator('[data-test-second]')).toHaveText('Beto · on');
  });

  test('destroy() empties both hosts', async ({ page }) => {
    await page.goto('/');
    await page.locator('[data-test-destroy]').click();
    await expect(page.locator('body')).toHaveAttribute('data-destroyed', 'true');
    await expect(page.locator('#app')).toBeEmpty();
    await expect(page.locator('#second')).toBeEmpty();
  });
});

test.describe('standalone overlays and IonNav', () => {
  test('useIonModal renders a Glimmer component that injects the mount owner\'s service', async ({ page }) => {
    await page.goto('/');
    await page.locator('ion-input input').fill('Beto');
    await page.locator('[data-test-open-modal]').click();
    await expect(page.locator('ion-modal [data-test-modal-body]')).toHaveText('Abierto con useIonModal — Beto');
    await page.locator('[data-test-modal-close]').click();
    await expect(page.locator('ion-modal')).toHaveCount(0);
  });

  test('IonNav pushes and pops Glimmer pages', async ({ page }) => {
    await page.goto('/');
    await expect(page.locator('[data-test-nav] ion-title').first()).toHaveText('IonNav sin router');
    await page.locator('[data-test-nav-push]').click();
    await expect(page.locator('[data-test-nav-detail]')).toHaveText('Elemento 7');
    await page.locator('[data-test-nav-back]').click();
    await expect(page.locator('[data-test-nav-detail]')).toHaveCount(0);
  });

  test('destroy() also removes the nav pages', async ({ page }) => {
    await page.goto('/');
    await page.locator('[data-test-nav-push]').click();
    await expect(page.locator('[data-test-nav-detail]')).toBeVisible();
    await page.evaluate(() => (window as unknown as { harness: { owner: unknown } }).harness && document.querySelector<HTMLElement>('[data-test-destroy]')?.click());
    await expect(page.locator('#nav')).toBeEmpty();
  });
});
