import { settled } from '@ember/test-helpers';

export { waitForOverlay } from '#src/test-support/index.ts';

const OVERLAYS = 'ion-modal, ion-popover, ion-alert, ion-action-sheet, ion-loading, ion-toast';

/**
 * Overlays live under `ion-app` or `body`, outside the rendering test's root. After each test: remove any left
 * behind (a failed test, a controller overlay still dismissing) and undo the root lock core puts on the page.
 */
export function setupOverlayCleanup(hooks: NestedHooks): void {
  hooks.afterEach(async function () {
    await settled();
    for (const el of Array.from(document.querySelectorAll(OVERLAYS))) {
      if (!el.closest('#ember-testing')) el.remove();
    }
    document.body.classList.remove('backdrop-no-scroll');
    for (const el of Array.from(document.querySelectorAll('[aria-hidden="true"], [inert]'))) {
      if (el.id === 'ember-testing' || el.id === 'ember-testing-container' || el.id === 'qunit-fixture') {
        el.removeAttribute('aria-hidden');
        el.removeAttribute('inert');
      }
    }
  });
}

/** Every overlay element of `tag` in the document. */
export function overlays<K extends keyof HTMLElementTagNameMap>(tag: K): HTMLElementTagNameMap[K][] {
  return Array.from(document.querySelectorAll(tag));
}

/** Clicks an element the way a user would: `click()` dispatches a real click event (works across shadow roots). */
export function realClick(el: Element | null | undefined): void {
  if (!el) throw new Error('realClick: element not found');
  (el as HTMLElement).click();
}

/** Whether an overlay element is shown (presented and not `overlay-hidden`). */
export function isVisible(el: Element | null | undefined): boolean {
  if (!el || !el.isConnected) return false;
  if (el.classList.contains('overlay-hidden')) return false;
  return getComputedStyle(el).display !== 'none';
}
