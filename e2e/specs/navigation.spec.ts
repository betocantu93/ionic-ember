import { test, expect } from '@playwright/test';
import { open, settle, expectVisible, expectHidden } from './helpers.ts';

test.describe('stack navigation with browser history', () => {
  test('push animates forward and keeps the previous page hidden', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await expect(page).toHaveURL(/\/page2$/);
    await expectVisible(page, '#page2');
    await expectHidden(page, '#home');
    await expect(page.locator('#page2')).toHaveClass(/can-go-back/);
  });

  // React 9 (StackManager `isViewItemPreservableOnPop`): a leaf view without params stays mounted, hidden, after a
  // pop, so its state survives back/forward. It is unmounted by the next push.
  test('browser back pops the page and keeps it hidden until the next push', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await page.goBack();
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
    await expectHidden(page, '#page2');
    await page.click('#to-item-1');
    await settle(page);
    await expect(page.locator('#page2')).toHaveCount(0);
  });

  test('browser forward pushes the page again', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await page.goBack();
    await settle(page);
    await page.goForward();
    await settle(page);
    await expect(page).toHaveURL(/\/page2$/);
    await expectVisible(page, '#page2');
    await expectHidden(page, '#home');
  });

  test('forward during the back animation ends on the forward page', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await page.goBack();
    await page.waitForTimeout(100);
    await page.goForward();
    await settle(page);
    await expect(page).toHaveURL(/\/page2$/);
    await expectVisible(page, '#page2');
    await expectHidden(page, '#home');
  });

  test('ion-back-button goes back through history', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await page.click('#to-page3');
    await settle(page);
    await page.locator('#page3 ion-back-button').click();
    await settle(page);
    await expect(page).toHaveURL(/\/page2$/);
    await expectVisible(page, '#page2');
    await expectHidden(page, '#page3');
    // history.back() was used, not a new entry: one more back leaves the app's first page.
    await page.locator('#page2 ion-back-button').click();
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
  });

  test('a deep link has no history: the back button uses its defaultHref', async ({ page }) => {
    await open(page, '/page3', '#page3');
    await page.locator('#page3 ion-back-button').click();
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
  });

  test('a reload keeps the history positions (back still works)', async ({ page }) => {
    await open(page, '/', '#home');
    await page.click('#to-page2');
    await settle(page);
    await page.reload();
    await expect(page.locator('#page2')).toBeVisible();
    await settle(page);
    await page.goBack();
    await settle(page);
    await expect(page).toHaveURL(/\/$/);
    await expectVisible(page, '#home');
  });

  test('the same route with other params is a new page', async ({ page }) => {
    await open(page, '/item/1', '.item-page[data-id="1"]');
    await page.locator('.item-page[data-id="1"] .next').click();
    await settle(page);
    await expect(page).toHaveURL(/\/item\/2$/);
    await expectVisible(page, '.item-page[data-id="2"]');
    await expectHidden(page, '.item-page[data-id="1"]');
    await page.goBack();
    await settle(page);
    await expectVisible(page, '.item-page[data-id="1"]');
    await expect(page.locator('.item-page[data-id="2"]')).toHaveCount(0);
  });
});
