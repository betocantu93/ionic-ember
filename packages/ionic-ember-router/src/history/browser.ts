/**
 * For Ember's `history` and `hash` locations. Ember stores `{ path, uuid }` in `history.state` and no index, so the
 * position of each entry is added to that state as `ionPosition` (with `replaceState`, keeping Ember's members).
 * An entry that already has one is a traversal; one without is new. Positions survive a reload because they live
 * in `history.state` (Vue's `initialHistoryPosition` behavior).
 */
import {
  traversal,
  type HistoryAdapter,
  type HistoryNavigation,
  type ReadHint,
} from './adapter.ts';

export const POSITION_KEY = 'ionPosition';

type HistoryLike = Pick<History, 'state' | 'length' | 'go' | 'replaceState'>;

function readPosition(history: HistoryLike): number | undefined {
  const state = history.state as Record<string, unknown> | null | undefined;
  const value =
    state && typeof state === 'object' ? state[POSITION_KEY] : undefined;
  return typeof value === 'number' ? value : undefined;
}

export class BrowserHistoryAdapter implements HistoryAdapter {
  readonly canUseBrowserHistory = true;
  readonly #history: HistoryLike;
  #current: number | undefined;

  constructor(history: HistoryLike = window.history) {
    this.#history = history;
  }

  /** Position of the current entry, once the first navigation was read. */
  get position(): number | undefined {
    return this.#current;
  }

  read(hint: ReadHint): HistoryNavigation {
    const stamped = readPosition(this.#history);

    if (this.#current === undefined) {
      // First navigation of the app, or a reload (then the entry keeps its position). Vue: initial state is a
      // replace at `history.length - 1`.
      const position = stamped ?? Math.max(0, this.#history.length - 1);
      if (stamped === undefined) this.#stamp(position);
      this.#current = position;
      return { position, action: 'replace' };
    }

    if (stamped !== undefined) {
      if (stamped === this.#current) {
        // Same entry (the URL did not change, or was updated in place without a new state).
        return { position: stamped, action: 'replace' };
      }
      const delta = stamped - this.#current;
      this.#current = stamped;
      return traversal(stamped, delta);
    }

    const position = hint.replace ? this.#current : this.#current + 1;
    this.#stamp(position);
    this.#current = position;
    return { position, action: hint.replace ? 'replace' : 'push' };
  }

  /** On popstate the browser already moved to the target entry, which carries its position. */
  pendingTraversal(): number | undefined {
    const stamped = readPosition(this.#history);
    if (stamped === undefined || this.#current === undefined) return undefined;
    return stamped === this.#current ? undefined : stamped - this.#current;
  }

  go(delta: number): void {
    this.#history.go(delta);
  }

  #stamp(position: number): void {
    const state = this.#history.state as
      Record<string, unknown> | null | undefined;
    const base = state && typeof state === 'object' ? state : {};
    this.#history.replaceState({ ...base, [POSITION_KEY]: position }, '');
  }
}
