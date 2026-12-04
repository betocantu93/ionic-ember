/**
 * The browser side of a navigation, which Ember does not report (ROUTER-REQUIREMENTS.md R3): was it a new entry, a
 * replace or a traversal, and by how much. DESIGN 9.8. No Ember imports: the service passes what it knows about the
 * transition in `hint`.
 */
import type { RouteAction, RouteDirection } from '../core/route-info.ts';

export interface HistoryNavigation {
  /** Position of the current entry in this tab's session history. */
  position: number;
  /**
   * `'push'`: a new entry, or a traversal forward (reported as a push like Vue, so it animates forward).
   * `'replace'`: the current entry was replaced, or this is the first navigation of the app.
   * `'pop'`: a traversal back.
   */
  action: RouteAction;
  /** Entries moved, traversals only (negative = back). */
  delta?: number;
  /** Traversals only. */
  direction?: RouteDirection;
}

export interface ReadHint {
  /** The URL the transition ended on (router URL: path + query). */
  url: string;
  /** The transition replaced the current entry (staged by our API, else `transition.urlMethod === 'replace'`). */
  replace: boolean;
  /** The completed transition (EmberHistoryAdapter reads `transition.navigation`). */
  transition?: unknown;
}

export interface HistoryAdapter {
  /** Called once after every completed transition (`routeDidChange`). */
  read(hint: ReadHint): HistoryNavigation;
  /** Moves `delta` entries through the history, like `history.go(delta)`. Out of range does nothing. */
  go(delta: number): void;
  /** Whether this adapter is backed by `window.history`. */
  readonly canUseBrowserHistory: boolean;
  /** While a traversal's transition runs (before `read`): how many entries it moves. */
  pendingTraversal?(transition?: unknown): number | undefined;
  /** Forget (or undo) a traversal whose transition was aborted. */
  discardPending?(transition?: unknown): void;
}

/** Vue's history listener: a forward traversal is a push. */
export function traversal(position: number, delta: number): HistoryNavigation {
  return {
    position,
    action: delta >= 1 ? 'push' : 'pop',
    delta,
    direction: delta < 0 ? 'back' : 'forward',
  };
}
