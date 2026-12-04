import { capabilities, setModifierManager } from '@ember/modifier';
import type { ModifierLike } from '@glint/template';

type Callback = (visible: boolean) => void;

interface State {
  observer?: IntersectionObserver;
  callback?: Callback;
}

interface InViewSignature {
  Element: Element;
  Args: { Positional: [callback: Callback] };
}

/**
 * `{{inView this.setVisible}}`: calls back with `true` while at least half of the element is on screen. Written on
 * Ember's modifier manager API because the demo app does not depend on `ember-modifier`.
 */
class InView {}

setModifierManager(
  () => ({
    capabilities: capabilities('3.22'),
    createModifier: (): State => ({}),
    installModifier(
      state: State,
      element: Element,
      args: { positional: unknown[] },
    ) {
      state.callback = args.positional[0] as Callback;
      state.observer = new IntersectionObserver(
        ([entry]) => state.callback?.(entry!.isIntersecting),
        {
          threshold: 0.5,
        },
      );
      state.observer.observe(element);
    },
    updateModifier(state: State, args: { positional: unknown[] }) {
      state.callback = args.positional[0] as Callback;
    },
    destroyModifier(state: State) {
      state.observer?.disconnect();
    },
  }),
  InView,
);

export default InView as unknown as ModifierLike<InViewSignature>;
