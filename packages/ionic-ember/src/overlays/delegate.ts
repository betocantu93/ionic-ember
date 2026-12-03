import { renderComponent, renderSettled } from '@ember/renderer';
import { componentOnReady } from '@ionic/core/components';
import type { FrameworkDelegate } from '@ionic/core/components';
import { sharedOwner } from './shared-owner.ts';

type Props = Record<string, unknown>;
type RenderResult = ReturnType<typeof renderComponent>;

/** Render results of every `EmberDelegate`, keyed by the host element `attachViewToDom` returned. */
const RESULTS = new WeakMap<HTMLElement, RenderResult>();

/**
 * Turns component props into `renderComponent` args: a plain object whose own enumerable properties are the args.
 *
 * - An object's property descriptors are copied, so getters stay getters and stay reactive
 *   (`{ get title() { return state.title } }`).
 * - A function (a thunk, `() => ({ ... })`) becomes an object with one getter per key of its first result; each
 *   getter calls the thunk again, so tracked state read inside it is tracked per arg. Keys must be stable.
 */
export function toArgs(props: unknown): Props {
  const args: Props = {};
  if (props == null) return args;
  if (typeof props === 'function') {
    const thunk = props as () => Props;
    const first = thunk() ?? {};
    for (const key of Object.keys(first)) {
      Object.defineProperty(args, key, {
        enumerable: true,
        configurable: true,
        get: () => thunk()?.[key],
      });
    }
    return args;
  }
  if (typeof props !== 'object') return args;
  const descriptors = Object.getOwnPropertyDescriptors(props);
  for (const key of Object.keys(descriptors)) {
    const descriptor = descriptors[key]!;
    if (!descriptor.enumerable) continue;
    Object.defineProperty(args, key, { ...descriptor, configurable: true });
  }
  return args;
}

function isElementLike(component: unknown): component is string | HTMLElement {
  return (
    typeof component === 'string' ||
    (typeof HTMLElement !== 'undefined' && component instanceof HTMLElement)
  );
}

/**
 * A `FrameworkDelegate` that renders Glimmer components (strict mode only, see DESIGN §1.6) with `renderComponent`
 * into a host `div` appended to the overlay. Used by `modalController`, `popoverController`, `useIonModal`,
 * `useIonPopover` and `IonNav`.
 *
 * `owner` is the owner the component is rendered with (its services, `getOwner(this)`); without one, a page-wide
 * minimal owner is used. A tag name or an element is handled as core does without a delegate.
 */
export function EmberDelegate(
  owner?: object,
): FrameworkDelegate & { destroyAll(): void } {
  /** Hosts this delegate rendered and has not removed yet. */
  const hosts = new Set<HTMLElement>();

  const attachViewToDom = async (
    container: HTMLElement,
    component: unknown,
    props: unknown = {},
    cssClasses: string[] = [],
  ): Promise<HTMLElement> => {
    if (component == null) {
      // Nothing to render (an inline overlay given this delegate): the container is the view.
      return container;
    }

    if (isElementLike(component)) {
      const el =
        typeof component === 'string'
          ? container.ownerDocument.createElement(component)
          : component;
      el.classList.add(...cssClasses.filter(Boolean));
      Object.assign(el, props);
      container.appendChild(el);
      await new Promise<void>((resolve) =>
        componentOnReady(el, () => resolve()),
      );
      return el;
    }

    const host = container.ownerDocument.createElement('div');
    host.classList.add(...cssClasses.filter(Boolean));
    container.appendChild(host);
    const result = renderComponent(component, {
      into: host,
      owner: owner ?? sharedOwner(),
      args: toArgs(props),
    });
    RESULTS.set(host, result);
    hosts.add(host);
    await renderSettled();
    return host;
  };

  const removeViewFromDom = (
    _container: unknown,
    view: HTMLElement | undefined,
  ): Promise<void> => {
    if (view) {
      hosts.delete(view);
      destroyView(view);
      view.remove();
    }
    return Promise.resolve();
  };

  /** Destroys every view still rendered by this delegate (its owner, e.g. an `IonNav`, is being destroyed). */
  const destroyAll = (): void => {
    for (const host of hosts) {
      destroyView(host);
      host.remove();
    }
    hosts.clear();
  };

  return { attachViewToDom, removeViewFromDom, destroyAll };
}

/** Destroys what `EmberDelegate` rendered into `host` (clears it). No-op for anything else. */
export function destroyView(host: HTMLElement): void {
  const result = RESULTS.get(host);
  if (!result) return;
  RESULTS.delete(host);
  result.destroy();
}
