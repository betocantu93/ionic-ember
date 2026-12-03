import { test, expect } from '@playwright/test';
import { open, settle, expectVisible, expectHidden } from './helpers.ts';

test.describe('routed tabs with browser history', () => {
  test('switching tabs keeps each tab mounted', async ({ page }) => {
    await open(page, '/tabs/tab1', '#tab1');
    await page.click('#tab-button-tab2');
    await settle(page);
    await expect(page).toHaveURL(/\/tabs\/tab2$/);
    await expectVisible(page, '#tab2');
    await expectHidden(page, '#tab1');
    await expect(page.locator('#tab-button-tab2')).toHaveClass(/tab-selected/);
  });

  test('a tab remembers its stack', async ({ page }) => {
    await open(page, '/tabs/tab1', '#tab1');
    await page.click('#to-child');
    await settle(page);
    await page.click('#tab-button-tab2');
    await settle(page);
    await page.click('#tab-button-tab1');
    await settle(page);
    await expect(page).toHaveURL(/\/tabs\/tab1\/child$/);
    await expectVisible(page, '#tab1-child');
  });

  test('browser back after a tab switch returns to the previous tab', async ({ page }) => {
    await open(page, '/tabs/tab1', '#tab1');
    await page.click('#tab-button-tab2');
    await settle(page);
    await page.goBack();
    await settle(page);
    await expect(page).toHaveURL(/\/tabs\/tab1$/);
    await expectVisible(page, '#tab1');
    await expect(page.locator('#tab-button-tab1')).toHaveClass(/tab-selected/);
  });

  test('leaving the tabs and coming back keeps the selected tab', async ({ page }) => {
    await open(page, '/tabs/tab1', '#tab1');
    await page.click('#to-other');
    await settle(page);
    await expectVisible(page, '#other');
    await page.locator('#other ion-back-button').click();
    await settle(page);
    await expect(page).toHaveURL(/\/tabs\/tab1$/);
    await expectVisible(page, '#tab1');
  });
});
