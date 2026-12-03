import type { OverlayEventDetail } from '@ionic/core/components';
import type {
  Invokable,
  UnwrapNamedArgs,
} from '@glint/template/-private/integration';

/** The four callbacks every `use*` overlay function accepts in `present(options)` (same as @ionic/react). */
export interface HookOverlayOptions {
  onDidDismiss?: (event: CustomEvent<OverlayEventDetail>) => void;
  onDidPresent?: (event: CustomEvent<OverlayEventDetail>) => void;
  onWillDismiss?: (event: CustomEvent<OverlayEventDetail>) => void;
  onWillPresent?: (event: CustomEvent<OverlayEventDetail>) => void;
}

/** Named args of a Glint invokable (class or template-only component under Glint's type environment). */
type NamedArgsOfInvokable<A> = A extends [
  // eslint-disable-next-line @typescript-eslint/no-unused-vars -- only the last element is read
  ...positional: infer _P,
  named?: infer N,
]
  ? UnwrapNamedArgs<NonNullable<N>>
  : object;

/**
 * The named args of a Glimmer component, read from its Glint invoke signature (class and template-only components
 * alike), else from a class component's constructor. Anything else accepts any args.
 */
export type ArgsOf<C> =
  C extends Invokable<(...args: infer A) => unknown>
    ? NamedArgsOfInvokable<A>
    : C extends abstract new (owner: never, args: infer A) => unknown
      ? A
      : Record<string, unknown>;

/** Args for overlay contents: a plain object (getters stay reactive) or a thunk returning one (keys must be stable). */
export type ArgsOrThunk<A> = A | (() => A);

/** A strict-mode component value (class or template-only) usable as overlay contents. */
export type OverlayComponent = object;
