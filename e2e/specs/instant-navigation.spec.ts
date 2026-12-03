import { test, expect } from '@playwright/test';
import { open, settle, expectVisible, expectHidden } from './helpers.ts';

/**
 * `/slow/:id` has a model hook that takes 1.2 s and a `slow-loading` template (DESIGN 9.7.1). Pages must move
 * before the hook resolves: the loading page on a push, the mounted page on back.
 */
test.describe('navigations whose model hook is slow', () => {
  test('a push shows the loading page at once, then the real page in its place', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-slow-1');
    await expect(page.locator('#slow-loading')).toBeVisible({ timeout: 500 });
    await expect(page).toHaveURL(/\/$/);
    await expect(page.locator('#home')).toHaveClass(/ion-page-hidden/, { timeout: 1000 });

    await expect(page.locator('.slow-page[data-id="1"]')).toBeVisible({ timeout: 3000 });
    await settle(page);
    await expect(page).toHaveURL(/\/slow\/1$/);
    await expect(page.locator('#slow-loading')).toHaveCount(0);
    await expectHidden(page, '#home');
    await expect(page.locator('.slow-page[data-id="1"]')).toHaveClass(/can-go-back/);
  });

  test('back to a mounted page animates before its model hook resolves', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-slow-1');
    await expect(page.locator('.slow-page[data-id="1"]')).toBeVisible({ timeout: 3000 });
    await settle(page);
    await page.click('.slow-page[data-id="1"] .next');
    await expect(page.locator('.slow-page[data-id="2"]')).toBeVisible({ timeout: 3000 });
    await settle(page);

    const loadedAt = await page.locator('.slow-page[data-id="1"] p').textContent();
    await page.click('.slow-page[data-id="2"] ion-back-button');
    // The hook takes 1.2 s; the iOS animation ends well before.
    await expect(page.locator('.slow-page[data-id="2"]')).toHaveClass(/ion-page-hidden/, { timeout: 900 });
    await expect(page.locator('.slow-page[data-id="1"]')).not.toHaveClass(/ion-page-hidden/);
    await expect(page.locator('.slow-page[data-id="1"] p')).toHaveText(loadedAt!);
    await expect(page.locator('#slow-loading')).toHaveCount(0);

    // Then the model resolves: same page, new @model.
    await expect(page.locator('.slow-page[data-id="1"] p')).not.toHaveText(loadedAt!, { timeout: 3000 });
    await settle(page);
    await expect(page.locator('.slow-page[data-id="2"]')).toHaveCount(0);
  });

  test('back on the loading page cancels the navigation', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-slow-1');
    await expect(page.locator('#slow-loading')).toBeVisible({ timeout: 500 });
    await page.waitForTimeout(600);
    await page.click('#slow-loading ion-back-button');
    await expect(page.locator('#slow-loading')).toHaveCount(0, { timeout: 1000 });
    await page.waitForTimeout(1500);
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
    await expect(page.locator('.slow-page')).toHaveCount(0);
  });

  test('back on the loading page of a browser forward moves the history back', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-slow-1');
    await expect(page.locator('.slow-page[data-id="1"]')).toBeVisible({ timeout: 3000 });
    await settle(page);
    await page.goBack();
    await settle(page);
    await page.goForward();
    await expect(page.locator('#slow-loading')).toBeVisible({ timeout: 500 });
    await page.waitForTimeout(500);
    await page.click('#slow-loading ion-back-button');
    await page.waitForTimeout(1800);
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
    await expect(page.locator('#slow-loading')).toHaveCount(0);
  });
});
