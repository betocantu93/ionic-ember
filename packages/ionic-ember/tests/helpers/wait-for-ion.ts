import { settled, waitUntil } from '@ember/test-helpers';

/** Waits until Stencil hydrated the element (`.hydrated`) and Ember settled. */
export async function hydrated<T extends Element>(el: T | null, timeout = 5000): Promise<T> {
  if (!el) throw new Error('hydrated(): element not found');
  await waitUntil(() => el.classList.contains('hydrated'), { timeout });
  await settled();
  return el;
}

/** Resolves on the next animation frame (Stencil batches writes to rAF). */
export function nextFrame(): Promise<void> {
  return new Promise((resolve) => requestAnimationFrame(() => resolve()));
}

/** Waits for Stencil's component updates (componentOnReady) and a frame. */
export async function ionReady(el: Element): Promise<void> {
  const ready = (el as unknown as { componentOnReady?: () => Promise<unknown> }).componentOnReady;
  if (ready) await ready.call(el);
  await nextFrame();
  await settled();
}
