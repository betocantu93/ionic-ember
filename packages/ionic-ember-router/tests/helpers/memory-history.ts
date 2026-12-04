/**
 * For Ember's `none` location (QUnit acceptance tests, embedded apps): keeps its own entries and index. `go(delta)`
 * asks the injected `navigate` to transition to the target entry's URL flagged as a traversal; the next `read()`
 * reports it as one.
 */
import {
  traversal,
  type HistoryAdapter,
  type HistoryNavigation,
  type ReadHint,
} from '#src/history/adapter.ts';

export type MemoryNavigate = (
  url: string,
  options: { traversal: true },
) => void;

export class MemoryHistoryAdapter implements HistoryAdapter {
  readonly canUseBrowserHistory = false;
  readonly #navigate: MemoryNavigate;
  #entries: string[] = [];
  #index = -1;
  #pending: { index: number; delta: number } | undefined;

  constructor(navigate: MemoryNavigate) {
    this.#navigate = navigate;
  }

  /** URLs of every entry, oldest first. */
  get entries(): readonly string[] {
    return this.#entries;
  }

  /** Index of the current entry; -1 before the first navigation. */
  get index(): number {
    return this.#index;
  }

  get canGoBack(): boolean {
    return this.#index > 0;
  }

  get canGoForward(): boolean {
    return this.#index < this.#entries.length - 1;
  }

  read(hint: ReadHint): HistoryNavigation {
    const pending = this.#pending;
    this.#pending = undefined;

    // A traversal we started. A redirect while traversing replaces the target entry's URL, like a browser would.
    if (
      pending &&
      (this.#entries[pending.index] === hint.url || hint.replace)
    ) {
      this.#index = pending.index;
      this.#entries[pending.index] = hint.url;
      return traversal(pending.index, pending.delta);
    }

    if (this.#index === -1) {
      this.#entries = [hint.url];
      this.#index = 0;
      return { position: 0, action: 'replace' };
    }

    if (hint.replace) {
      this.#entries[this.#index] = hint.url;
      return { position: this.#index, action: 'replace' };
    }

    if (this.#entries[this.#index] === hint.url) {
      // The URL did not change: nothing to record.
      return { position: this.#index, action: 'replace' };
    }

    // A new entry drops the forward history.
    this.#entries.splice(this.#index + 1, Infinity, hint.url);
    this.#index++;
    return { position: this.#index, action: 'push' };
  }

  go(delta: number): void {
    const index = this.#index + delta;
    if (delta === 0 || index < 0 || index >= this.#entries.length) return;
    if (this.#entries[index] === this.#entries[this.#index]) {
      // Same URL: a browser fires popstate, Ember's location sees no URL change and the router does nothing.
      this.#index = index;
      return;
    }
    this.#pending = { index, delta };
    this.#navigate(this.#entries[index]!, { traversal: true });
  }

  /**
   * `history.pushState(state, '', url)` done outside the router: a new entry, no navigation. With the current URL,
   * this is the "same-URL entry" that apps and libraries push (e.g. to intercept back).
   */
  pushState(url: string): void {
    this.#entries.splice(this.#index + 1, Infinity, url);
    this.#index++;
  }

  pendingTraversal(): number | undefined {
    return this.#pending?.delta;
  }

  /** Forget a traversal whose transition was aborted. */
  discardPending(): void {
    this.#pending = undefined;
  }
}
