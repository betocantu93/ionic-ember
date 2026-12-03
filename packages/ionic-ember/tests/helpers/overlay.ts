import { settled } from '@ember/test-helpers';

export { waitForOverlay } from '#src/test-support/index.ts';

const OVERLAYS =
  'ion-modal, ion-popover, ion-alert, ion-action-sheet, ion-loading, ion-toast';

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
    for (const el of Array.from(
      document.querySelectorAll('[aria-hidden="true"], [inert]'),
    )) {
      if (
        el.id === 'ember-testing' ||
        el.id === 'ember-testing-container' ||
        el.id === 'qunit-fixture'
      ) {
        el.removeAttribute('aria-hidden');
        el.removeAttribute('inert');
      }
    }
  });
}

/** Every overlay element of `tag` in the document. */
export function overlays<K extends keyof HTMLElementTagNameMap>(
  tag: K,
): HTMLElementTagNameMap[K][] {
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

/** First `button`/`ion-button`/`ion-item` under `root` (light DOM, then open shadow roots) whose text includes `text`
 * (whitespace collapsed). */
export function findByText(
  root: ParentNode | null | undefined,
  text: string,
  selector = 'button, ion-button, ion-item',
): HTMLElement {
  if (!root) throw new Error(`findByText: no root for "${text}"`);
  const search = (node: ParentNode): HTMLElement | undefined => {
    for (const el of Array.from(node.querySelectorAll<HTMLElement>(selector))) {
      // Whitespace is collapsed: formatted templates wrap long button labels.
      if (el.textContent.replace(/\s+/g, ' ').includes(text)) return el;
    }
    for (const el of Array.from(node.querySelectorAll('*'))) {
      if (el.shadowRoot) {
        const found = search(el.shadowRoot);
        if (found) return found;
      }
    }
    return undefined;
  };
  const found = search(root);
  if (!found)
    throw new Error(
      `findByText: nothing matching "${selector}" with text "${text}"`,
    );
  return found;
}
