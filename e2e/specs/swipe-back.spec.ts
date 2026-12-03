import { test, expect } from '@playwright/test';
import { open, settle, expectVisible, expectHidden, swipeBack } from './helpers.ts';

test.describe('swipe to go back (iOS)', () => {
  test('a completed swipe navigates back', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await swipeBack(page, 360);
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
    await expect(page.locator('#page2')).toHaveCount(0);
  });

  test('a cancelled swipe stays on the page', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await swipeBack(page, 60);
    await settle(page);
    await expect(page).toHaveURL(/\/page2$/);
    await expectVisible(page, '#page2');
    await expectHidden(page, '#home');
  });

  test('no swipe on the first page', async ({ page }) => {
    await open(page, '/', '#home');
    await swipeBack(page, 360);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
  });

  test('swipe inside a tab goes back within the tab', async ({ page }) => {
    await open(page, '/tabs/tab1', '#tab1');
    await page.click('#to-child');
    await settle(page);
    await swipeBack(page, 360);
    await settle(page);
    await expect(page).toHaveURL(/\/tabs\/tab1$/);
    await expectVisible(page, '#tab1');
  });
});
