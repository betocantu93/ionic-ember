/**
 * EXPERIMENT (branch exp/upstream-history-api): the history adapter when Ember reports how each navigation moves
 * through history (`transition.navigation`, `location.go`; docs/rfcs/02). Replaces `BrowserHistoryAdapter` (which
 * stamps `ionPosition` into `history.state`) and `MemoryHistoryAdapter` (which keeps its own stack for `none`).
 */
import {
  traversal,
  type HistoryAdapter,
  type HistoryNavigation,
  type ReadHint,
} from './adapter.ts';
import {
  navigationOf,
  type IndexedLocation,
} from '../upstream/history-aware-navigation.ts';

type MemoryLocation = IndexedLocation & {
  pushEntry?(url: string): void;
};

export class EmberHistoryAdapter implements HistoryAdapter {
  readonly canUseBrowserHistory: boolean;
  /** Ember sets up its location when routing starts, after this adapter is made. */
  readonly #getLocation: () => MemoryLocation;

  constructor(location: () => IndexedLocation, inMemory: boolean) {
    this.#getLocation = location;
    this.canUseBrowserHistory = !inMemory;
  }

  get #location(): MemoryLocation {
    return this.#getLocation();
  }

  get index(): number {
    return this.#location.index;
  }

  read(hint: ReadHint): HistoryNavigation {
    const nav = navigationOf(hint.transition);
    if (!nav) return { position: this.#location.index, action: 'replace' };
    switch (nav.type) {
      case 'traverse':
        return nav.delta === 0
          ? { position: nav.index, action: 'replace' }
          : traversal(nav.index, nav.delta);
      case 'push':
        return { position: nav.index, action: 'push' };
      default:
        return { position: nav.index, action: 'replace' };
    }
  }

  pendingTraversal(transition?: unknown): number | undefined {
    const nav = navigationOf(transition);
    return nav?.type === 'traverse' && nav.delta !== 0 ? nav.delta : undefined;
  }

  go(delta: number): void {
    this.#location.go(delta);
  }

  /** Tests: an entry pushed outside the router (`history.pushState`). */
  pushState(url: string): void {
    this.#location.pushEntry?.(url);
  }
}
