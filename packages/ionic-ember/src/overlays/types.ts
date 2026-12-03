import type { OverlayEventDetail } from '@ionic/core/components';
import type { TemplateOnlyComponent } from '@ember/component/template-only';

/** The four callbacks every `use*` overlay function accepts in `present(options)` (same as @ionic/react). */
export interface HookOverlayOptions {
  onDidDismiss?: (event: CustomEvent<OverlayEventDetail>) => void;
  onDidPresent?: (event: CustomEvent<OverlayEventDetail>) => void;
  onWillDismiss?: (event: CustomEvent<OverlayEventDetail>) => void;
  onWillPresent?: (event: CustomEvent<OverlayEventDetail>) => void;
}

type NamedArgsOfSignature<S> = S extends { Args: infer A }
  ? A extends { Named?: object; Positional?: unknown[] }
    ? keyof A extends 'Named' | 'Positional'
      ? A extends { Named: infer N }
        ? N
        : object
      : A
    : A
  : object;

/**
 * The named args of a Glimmer component: the second constructor parameter of a class component, or the `Args` of a
 * template-only component's signature. Anything else accepts any args.
 */
export type ArgsOf<C> = C extends abstract new (owner: never, args: infer A) => unknown
  ? A
  : C extends TemplateOnlyComponent<infer S>
    ? NamedArgsOfSignature<S>
    : Record<string, unknown>;

/** Args for overlay contents: a plain object (getters stay reactive) or a thunk returning one (keys must be stable). */
export type ArgsOrThunk<A> = A | (() => A);

/** A strict-mode component value (class or template-only) usable as overlay contents. */
export type OverlayComponent = object;
