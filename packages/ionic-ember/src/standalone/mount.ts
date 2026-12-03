import { renderComponent } from '@ember/renderer';
import type { IonicConfig } from '@ionic/core/components';
import { setupIonicEmber, getConfig } from '../setup.ts';
import { createIonicOwner, type IonicOwner } from './owner.ts';
import { toArgs } from './args.ts';

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type AnyComponent = any;

export interface MountOptions {
  /** The element to render into. Its content is replaced. */
  into: Element;
  /**
   * Args for the component. Keep reactivity with getters: `{ get user() { return state.user } }`, where `state`
   * has `@tracked` fields. A function is called once to read the keys and then for every access.
   */
  args?: Record<string, unknown> | (() => Record<string, unknown>);
  /** Share services (and the nav context) between mounts by passing the same owner. */
  owner?: object;
  /** Passed to `setupIonicEmber` the first time Ionic is set up on this page. */
  config?: IonicConfig;
}

export interface MountResult {
  owner: object;
  destroy(): void;
}

/**
 * Renders a Glimmer component with Ionic set up, without an Ember application.
 *
 *   import { mountIonic, createIonicOwner } from 'ionic-ember/standalone';
 *   const app = mountIonic(App, { into: document.querySelector('#app'), args: { get user() { return s.user } } });
 *   app.destroy();
 */
export function mountIonic(
  component: AnyComponent,
  options: MountOptions,
): MountResult {
  if (!getConfig()) setupIonicEmber(options.config);
  const ownsOwner = !options.owner;
  const owner = (options.owner ?? createIonicOwner()) as object;
  const result = renderComponent(component, {
    into: options.into,
    owner: owner as never,
    args: toArgs(options.args),
  });
  let destroyed = false;
  return {
    owner,
    destroy() {
      if (destroyed) return;
      destroyed = true;
      result.destroy();
      if (ownsOwner) (owner as IonicOwner).destroy();
    },
  };
}
