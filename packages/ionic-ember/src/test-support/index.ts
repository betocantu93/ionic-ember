import { renderSettled } from '@ember/renderer';

export type OverlayState = 'didPresent' | 'didDismiss';

export interface WaitForOverlayOptions {
  /** Milliseconds before the promise rejects. Default 5000. */
  timeout?: number;
}

type LifecycleEvent =
  'willPresent' | 'didPresent' | 'willDismiss' | 'didDismiss';
const LIFECYCLE: readonly LifecycleEvent[] = [
  'willPresent',
  'didPresent',
  'willDismiss',
  'didDismiss',
];

/** Last lifecycle event each overlay element dispatched, recorded from the moment this module loads. */
const lastEvent = new WeakMap<Element, LifecycleEvent>();

if (typeof document !== 'undefined') {
  for (const name of LIFECYCLE) {
    document.addEventListener(
      name,
      (event) => {
        if (event.target instanceof Element) lastEvent.set(event.target, name);
      },
      true,
    );
  }
}

function matches(
  target: Element | string,
  el: EventTarget | null,
): el is Element {
  if (!(el instanceof Element)) return false;
  return typeof target === 'string' ? el.matches(target) : el === target;
}

function reached(target: Element | string, state: OverlayState): boolean {
  const el =
    typeof target === 'string' ? document.querySelector(target) : target;
  if (!el) return false;
  return lastEvent.get(el) === state;
}

/**
 * Resolves once the overlay `target` (an element, or a selector for overlays created later by a controller or a
 * `use*` function) has dispatched `didPresent` or `didDismiss`, then waits for Ember to render. Resolves at once
 * when that was already the overlay's last lifecycle event. Overlays are animated off in tests, so this is quick.
 *
 * ```ts
 * await click('#open');
 * await waitForOverlay('ion-modal', 'didPresent');
 * ```
 */
export async function waitForOverlay(
  target: Element | string,
  state: OverlayState,
  { timeout = 5000 }: WaitForOverlayOptions = {},
): Promise<void> {
  if (!reached(target, state)) {
    await new Promise<void>((resolve, reject) => {
      const listener = (event: Event) => {
        if (!matches(target, event.target)) return;
        cleanup();
        resolve();
      };
      const timer = setTimeout(() => {
        cleanup();
        const name =
          typeof target === 'string'
            ? target
            : `<${target.tagName.toLowerCase()}>`;
        reject(
          new Error(
            `waitForOverlay: ${name} did not dispatch ${state} within ${timeout}ms`,
          ),
        );
      }, timeout);
      const cleanup = () => {
        clearTimeout(timer);
        document.removeEventListener(state, listener, true);
      };
      document.addEventListener(state, listener, true);
    });
  }
  await renderSettled();
}
