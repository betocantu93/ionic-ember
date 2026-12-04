import { test, expect, type Page } from '@playwright/test';

/** Console errors and uncaught exceptions while the test runs. */
function watchErrors(page: Page): string[] {
  const errors: string[] = [];
  page.on('console', (message) => {
    if (message.type() === 'error') errors.push(message.text());
  });
  page.on('pageerror', (error) => errors.push(error.message));
  return errors;
}

async function visible(page: Page, selector: string) {
  await expect(page.locator(`${selector}:not(.ion-page-hidden)`).first()).toBeVisible();
}

test('every component page opens from the list and goes back', async ({ page }) => {
  const errors = watchErrors(page);
  await page.goto('./#/components');
  const names = await page
    .locator('[data-demo]')
    .evaluateAll((items) => items.map((item) => item.getAttribute('data-demo')!));
  expect(names.length).toBeGreaterThan(10);

  for (const name of names) {
    await page.locator(`[data-demo="${name}"]`).click();
    await visible(page, `[data-demo-page="${name}"]`);
    await expect(page).toHaveURL(new RegExp(`#/components/${name}$`));
    await page.locator(`[data-demo-page="${name}"] > ion-header ion-back-button`).click();
    await expect(page.locator(`[data-demo-page="${name}"]`)).toHaveCount(0);
  }
  expect(errors).toEqual([]);
});

test('a deep link opens the page, with a back button to the list', async ({ page }) => {
  const errors = watchErrors(page);
  await page.goto('./?ionic:mode=md#/components/buttons');
  await visible(page, '[data-demo-page="buttons"]');
  await expect(page.locator('html')).toHaveClass(/\bmd\b/);
  await page.locator('[data-demo-page="buttons"] ion-back-button').click();
  await expect(page).toHaveURL(/#\/components$/);
  expect(errors).toEqual([]);
});

test('navigation tab: push, back, slow model with its loading page', async ({ page }) => {
  const errors = watchErrors(page);
  await page.goto('./#/navigation');
  await page.locator('#nav-push').click();
  await visible(page, '.nav-item[data-id="1"]');
  await page.locator('.nav-item[data-id="1"] .next').click();
  await visible(page, '.nav-item[data-id="2"]');
  await expect(page).toHaveURL(/#\/navigation\/item\/2$/);
  await page.locator('.nav-item[data-id="2"] ion-back-button').click();
  await expect(page.locator('.nav-item[data-id="2"]')).toHaveCount(0);
  await page.locator('.nav-item[data-id="1"] ion-back-button').click();

  await page.locator('#nav-slow').click();
  await expect(page.locator('.nav-slow-loading')).toBeVisible({
    timeout: 1000,
  });
  await visible(page, '.nav-slow[data-id="1"]');
  await expect(page.locator('.nav-slow-loading')).toHaveCount(0);
  expect(errors).toEqual([]);
});

test('each tab keeps its stack', async ({ page }) => {
  await page.goto('./#/navigation');
  await page.locator('#nav-push').click();
  await visible(page, '.nav-item[data-id="1"]');
  await page.locator('#tab-button-components').click();
  await expect(page).toHaveURL(/#\/components$/);
  await page.locator('#tab-button-navigation').click();
  await expect(page).toHaveURL(/#\/navigation\/item\/1$/);
  await visible(page, '.nav-item[data-id="1"]');
});

test('the overlays and settings tabs open', async ({ page }) => {
  const errors = watchErrors(page);
  await page.goto('./#/overlays');
  await expect(page.locator('ion-title').first()).toContainText('Overlays');
  await page.locator('#tab-button-settings').click();
  await expect(page.locator('#mode')).toBeVisible();
  expect(errors).toEqual([]);
});

test('links show the hash URL, so opening one in a new tab lands on the same page', async ({ page }) => {
  await page.goto('./#/navigation');
  await visible(page, '#nav-push');
  // ion-item renders its link in its shadow root, from the `href` property.
  const hrefOf = (selector: string) => page.locator(`${selector} a`).first().getAttribute('href');
  await expect.poll(() => hrefOf('#nav-push')).toBe('#/navigation/item/1');
  await expect.poll(() => hrefOf('#nav-route')).toBe('#/navigation/item/7'); // @route + @model
  await expect.poll(() => hrefOf('#nav-relative')).toBe('#/navigation/relative'); // relative @routerLink

  await page.goto(`./${await hrefOf('#nav-push')}`);
  await visible(page, '.nav-item[data-id="1"]');
});
