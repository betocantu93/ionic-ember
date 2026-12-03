import { expect, type Page } from '@playwright/test';

/** Opens a URL of the demo app and waits for its page to be shown (the dev server may reload once on first use). */
export async function open(page: Page, url: string, pageSelector: string): Promise<void> {
  await page.goto(url);
  await expect(page.locator(pageSelector)).toBeVisible({ timeout: 20_000 });
  await settle(page);
}

/** Waits until no page transition is running (the demo app exposes the router's test waiter). */
export async function settle(page: Page): Promise<void> {
  // Let a navigation that was just triggered (click, history.back) reach the router first.
  await page.waitForTimeout(50);
  await page.waitForFunction(
    () =>
      (window as unknown as { __ionicEmberSettled?: () => boolean }).__ionicEmberSettled?.() === true &&
      document.querySelectorAll('.ion-page-invisible').length === 0,
  );
}

export async function expectVisible(page: Page, selector: string): Promise<void> {
  const el = page.locator(selector);
  await expect(el).toBeVisible();
  await expect(el).not.toHaveClass(/ion-page-hidden/);
}

export async function expectHidden(page: Page, selector: string): Promise<void> {
  await expect(page.locator(selector)).toHaveClass(/ion-page-hidden/);
  await expect(page.locator(selector)).toHaveAttribute('aria-hidden', 'true');
}

/**
 * Ionic's swipe-back gesture: a horizontal drag from the left edge. `to` is where the pointer is released; past
 * half the width the navigation completes, short of it the page snaps back.
 */
export async function swipeBack(page: Page, to: number, y = 400): Promise<void> {
  const steps = 20;
  await page.mouse.move(5, y);
  await page.mouse.down();
  for (let i = 1; i <= steps; i++) {
    await page.mouse.move(5 + ((to - 5) * i) / steps, y);
    await page.waitForTimeout(16);
  }
  await page.mouse.up();
  await page.waitForTimeout(800);
}
