import { renderComponent, renderSettled } from '@ember/renderer';
import type { FrameworkDelegate } from '@ionic/core/components';

/**
 * Minimal Ember framework delegate for `IonNav` (DESIGN §6.1 contract). To be merged with `EmberDelegate`
 * (`src/overlays/delegate.ts`): same behavior, kept separate only so both could be built in parallel.
 *
 * - A Glimmer component (class or template-only) is rendered with `renderComponent` into a new host `div` that
 *   gets core's `cssClasses` (`ion-page ion-page-invisible` for nav views), like React's and Vue's delegates.
 * - A tag name or an `HTMLElement` falls back to what core does without a delegate.
 * - `removeViewFromDom` destroys the render result and removes the host.
 */

interface RenderResult {
  destroy(): void;
}

/** Copies own property descriptors so `{ get title() { ... } }` stays a reactive getter (DESIGN §0 V6). */
export function toArgs(
  props: object | null | undefined,
): Record<string, unknown> {
  const args: Record<string, unknown> = {};
  if (!props) return args;
  for (const key of Object.keys(props)) {
    const desc = Object.getOwnPropertyDescriptor(props, key)!;
    Object.defineProperty(args, key, {
      enumerable: true,
      configurable: true,
      ...(desc.get
        ? { get: desc.get.bind(props) }
        : { value: desc.value, writable: true }),
    });
  }
  return args;
}

function componentOnReady(el: HTMLElement): Promise<void> {
  const ready = (el as unknown as { componentOnReady?: () => Promise<unknown> })
    .componentOnReady;
  return ready ? ready.call(el).then(() => undefined) : Promise.resolve();
}

export function NavDelegate(
  owner?: object,
): FrameworkDelegate & { destroyAll(): void } {
  const results = new Map<HTMLElement, RenderResult>();

  const attachViewToDom = async (
    container: HTMLElement,
    component: unknown,
    props: Record<string, unknown> | undefined = {},
    cssClasses: string[] = [],
  ): Promise<HTMLElement> => {
    if (typeof component === 'string' || component instanceof HTMLElement) {
      const el =
        typeof component === 'string'
          ? container.ownerDocument.createElement(component)
          : component;
      if (cssClasses.length) el.classList.add(...cssClasses);
      if (props) Object.assign(el, props);
      container.appendChild(el);
      await componentOnReady(el);
      return el;
    }

    const host = container.ownerDocument.createElement('div');
    if (cssClasses.length) host.classList.add(...cssClasses);
    container.appendChild(host);
    const result = renderComponent(component as object, {
      into: host,
      owner: owner ?? {},
      args: toArgs(props),
    });
    results.set(host, result);
    await renderSettled();
    return host;
  };

  const removeViewFromDom = (
    _container: unknown,
    host: HTMLElement,
  ): Promise<void> => {
    const result = results.get(host);
    results.delete(host);
    result?.destroy();
    host.remove();
    return Promise.resolve();
  };

  /** Destroys every view still rendered (the nav component is being destroyed). */
  const destroyAll = () => {
    for (const [host, result] of results) {
      result.destroy();
      host.remove();
    }
    results.clear();
  };

  return { attachViewToDom, removeViewFromDom, destroyAll };
}
