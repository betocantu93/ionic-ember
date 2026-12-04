/* eslint-disable ember/no-private-routing-service -- a polyfill of what Ember would do inside its own router */
/**
 * EXPERIMENT (branch exp/upstream-history-api): what docs/rfcs/02-history-aware-navigation.md asks Ember for,
 * written as a patch on Ember 7.4/7.5's own classes so the router can be built against it and measured. In Ember
 * this would live in the location classes, `EmberRouter` and `RouterService`; nothing here is ionic-specific.
 *
 * - Locations keep the index of the current entry (`history.state.index` for `history` / `hash`, an in-memory stack
 *   for `none`), and report a traversal's delta before calling the URL callback.
 * - `location.go(delta)`, `getState()`, `setState(patch)`.
 * - `transition.navigation = { type, delta, index }`.
 * - `RouterService#go/back/forward`, `historyIndex`, `canGoBack`.
 */
import HistoryLocation from '@ember/routing/history-location';
import HashLocation from '@ember/routing/hash-location';
import NoneLocation from '@ember/routing/none-location';
import EmberRouter from '@ember/routing/router';
import RouterService from '@ember/routing/router-service';
import { set } from '@ember/object';

export type NavigationType =
  'push' | 'replace' | 'traverse' | 'reload' | 'initial';
export interface Navigation {
  type: NavigationType;
  delta: number;
  index: number;
}

/** The location side of the proposal. */
export interface IndexedLocation {
  index: number;
  go(delta: number): void;
  getState(): Readonly<Record<string, unknown>> | null;
  setState(patch: Record<string, unknown>): void;
  /** Set by the location just before it calls the URL callback for a traversal; read once by the router. */
  pendingTraversal?: { delta: number } | undefined;
}

const NAV = '__navigation';
const BASE = '__navigationListening';
const ABORTING = '__navigationAborting';
const INSTALLED = '__ionicEmberHistoryAwareNavigation';

type AnyRecord = Record<string, unknown>;
type Loc = AnyRecord & IndexedLocation;

function patch(proto: object, methods: AnyRecord): void {
  for (const [name, fn] of Object.entries(methods)) {
    Object.defineProperty(proto, name, {
      value: fn,
      writable: true,
      configurable: true,
    });
  }
}

function stateOf(history: History): AnyRecord | null {
  const s = history.state as unknown;
  return s && typeof s === 'object' ? (s as AnyRecord) : null;
}

export function installHistoryAwareNavigation(): void {
  const g = globalThis as AnyRecord;
  if (g[INSTALLED]) return;
  g[INSTALLED] = true;

  // ---------------------------------------------------------------------------------------------------- history
  const H = HistoryLocation.prototype as unknown as AnyRecord;
  const hInit = H['initState'] as (this: Loc) => void;
  const hOnUpdate = H['onUpdateURL'] as (
    this: Loc,
    cb: (url: string) => void,
  ) => void;
  patch(H, {
    initState(this: Loc & { history: History }) {
      const history = (this.history ??= window.history);
      const stamped = stateOf(history)?.['index'];
      this.index =
        typeof stamped === 'number' ? stamped : Math.max(0, history.length - 1);
      hInit.call(this);
      if (stateOf(history)?.['index'] !== this.index)
        history.replaceState({ ...stateOf(history), index: this.index }, '');
    },
    pushState(this: Loc & { history: History }, path: string) {
      this.index += 1;
      this.history.pushState(
        { path, uuid: crypto.randomUUID(), index: this.index },
        '',
        path,
      );
    },
    replaceState(this: Loc & { history: History }, path: string) {
      this.history.replaceState(
        { path, uuid: crypto.randomUUID(), index: this.index },
        '',
        path,
      );
    },
    onUpdateURL(
      this: Loc & { history: History },
      callback: (url: string) => void,
    ) {
      hOnUpdate.call(this, (url: string) => {
        const target = stateOf(this.history)?.['index'];
        if (typeof target === 'number') {
          this.pendingTraversal = { delta: target - this.index };
          this.index = target;
        } else {
          // An entry made outside the router (history.pushState by hand): a new entry after the current one.
          this.index += 1;
          this.history.replaceState(
            { ...stateOf(this.history), index: this.index },
            '',
          );
        }
        callback(url);
      });
    },
    go(this: Loc & { history: History }, delta: number) {
      this.history.go(delta);
    },
    getState(this: Loc & { history: History }) {
      return (stateOf(this.history)?.['app'] as AnyRecord | undefined) ?? null;
    },
    setState(this: Loc & { history: History }, patchValue: AnyRecord) {
      const state = stateOf(this.history) ?? {};
      this.history.replaceState(
        { ...state, app: { ...(state['app'] as AnyRecord), ...patchValue } },
        '',
      );
    },
  });

  // ------------------------------------------------------------------------------------------------------- hash
  const Hs = HashLocation.prototype as unknown as AnyRecord;
  const hsSet = Hs['setURL'] as (this: Loc, path: string) => void;
  const hsReplace = Hs['replaceURL'] as (this: Loc, path: string) => void;
  const hsOnUpdate = Hs['onUpdateURL'] as (
    this: Loc,
    cb: (url: string) => void,
  ) => void;
  const stamp = (loc: Loc) =>
    window.history.replaceState(
      { ...stateOf(window.history), index: loc.index },
      '',
    );
  patch(Hs, {
    initState(this: Loc) {
      const stamped = stateOf(window.history)?.['index'];
      this.index =
        typeof stamped === 'number'
          ? stamped
          : Math.max(0, window.history.length - 1);
      stamp(this);
    },
    setURL(this: Loc, path: string) {
      hsSet.call(this, path);
      this.index += 1;
      stamp(this);
    },
    replaceURL(this: Loc, path: string) {
      hsReplace.call(this, path);
      stamp(this);
    },
    onUpdateURL(this: Loc, callback: (url: string) => void) {
      hsOnUpdate.call(this, (url: string) => {
        const target = stateOf(window.history)?.['index'];
        if (typeof target === 'number') {
          this.pendingTraversal = { delta: target - this.index };
          this.index = target;
        } else {
          this.index += 1;
          stamp(this);
        }
        callback(url);
      });
    },
    go(delta: number) {
      window.history.go(delta);
    },
    getState() {
      return (
        (stateOf(window.history)?.['app'] as AnyRecord | undefined) ?? null
      );
    },
    setState(patchValue: AnyRecord) {
      const state = stateOf(window.history) ?? {};
      window.history.replaceState(
        { ...state, app: { ...(state['app'] as AnyRecord), ...patchValue } },
        '',
      );
    },
  });

  // ------------------------------------------------------------------------------------------------------- none
  type NoneLoc = Loc & {
    path: string;
    entries?: { path: string; state: AnyRecord | null }[];
    handleURL(url: string): void;
    undoTraversal(delta: number): void;
  };
  const N = NoneLocation.prototype as unknown as AnyRecord;
  const nSet = N['setURL'] as (this: NoneLoc, path: string) => void;
  const nHandle = N['handleURL'] as (this: NoneLoc, url: string) => void;
  const entries = (loc: NoneLoc) =>
    (loc.entries ??= [{ path: loc.path ?? '', state: null }]);
  patch(N, {
    index: 0,
    setURL(this: NoneLoc, path: string) {
      const list = entries(this);
      list.splice(this.index + 1, Infinity, { path, state: null });
      this.index += 1;
      nSet.call(this, path);
    },
    replaceURL(this: NoneLoc, path: string) {
      entries(this)[this.index] = { path, state: null };
      nSet.call(this, path);
    },
    /** A URL change from outside the router (a test's `visit`, an embedder): a new entry. */
    handleURL(this: NoneLoc, url: string) {
      if (!this.pendingTraversal) {
        const list = entries(this);
        if (list[this.index]?.path !== url || this.entries === undefined) {
          list.splice(this.index + 1, Infinity, { path: url, state: null });
          this.index = list.length - 1;
        }
      }
      nHandle.call(this, url);
    },
    go(this: NoneLoc, delta: number) {
      const list = entries(this);
      const target = this.index + delta;
      if (delta === 0 || target < 0 || target >= list.length) return;
      this.pendingTraversal = { delta };
      this.index = target;
      nHandle.call(this, list[target]!.path);
    },
    /** `history.pushState(state, '', url)` done outside the router: a new entry, no navigation (tests). */
    pushEntry(this: NoneLoc, url: string) {
      entries(this).splice(this.index + 1, Infinity, {
        path: url,
        state: null,
      });
      this.index += 1;
    },
    /**
     * Undo a traversal whose transition was aborted. Browsers keep the moved URL (Ember's long-standing behavior);
     * in memory there is no URL to keep, so the stack goes back to where the app is.
     */
    undoTraversal(this: NoneLoc, delta: number) {
      const list = entries(this);
      const back = this.index - delta;
      if (back < 0 || back >= list.length) return;
      this.index = back;
      nSet.call(this, list[back]!.path);
    },
    getState(this: NoneLoc) {
      return entries(this)[this.index]?.state ?? null;
    },
    setState(this: NoneLoc, patchValue: AnyRecord) {
      const entry = entries(this)[this.index];
      if (entry) entry.state = { ...entry.state, ...patchValue };
    },
  });

  // ----------------------------------------------------------------------------------------------------- router
  type Router = AnyRecord & {
    location: Loc;
    on(name: string, fn: (t: AnyRecord) => void): void;
    _routerMicrolib: AnyRecord & { activeTransition?: AnyRecord };
    __navigationListening?: boolean;
  };
  const R = EmberRouter.prototype as unknown as AnyRecord;
  const rSetup = R['setupRouter'] as (this: Router) => boolean;
  const rHandle = R['handleURL'] as (this: Router, url: string) => unknown;
  let transitionProto: object | undefined;
  patch(R, {
    /** A URL change that starts no transition (same URL) consumes the location's traversal too. */
    handleURL(this: Router, url: string) {
      try {
        return rHandle.call(this, url);
      } finally {
        if (this.location && typeof this.location === 'object')
          this.location.pendingTraversal = undefined;
      }
    },
    setupRouter(this: Router) {
      const result = rSetup.call(this);
      if (!this[BASE]) {
        this[BASE] = true;
        let first = true;
        this.on('routeWillChange', (t: AnyRecord) => {
          if (t[NAV] || t['isIntermediate']) return;
          if (t['isAborted']) {
            // `abort()` reports a fresh transition back to `from`: it carries the navigation that was aborted, so a
            // listener can put the URL back (a traversal already moved it).
            const aborted = this._routerMicrolib[ABORTING] as
              AnyRecord | undefined;
            const prev = aborted?.[NAV] as
              Navigation | (() => Navigation) | undefined;
            const nav = typeof prev === 'function' ? prev() : prev;
            if (!nav) return;
            t[NAV] = nav;
            // In memory an aborted traversal is undone: the app is still where it was. (A browser keeps the moved
            // URL, Ember's long-standing behavior; the RFC asks whether it should go back too.)
            const memory = this.location as Partial<NoneLoc>;
            if (
              nav.type === 'traverse' &&
              nav.delta !== 0 &&
              memory.undoTraversal &&
              memory.index === nav.index
            ) {
              memory.undoTraversal(nav.delta);
              set(this, 'currentURL', (memory as NoneLoc).path);
            }
            return;
          }
          const loc = this.location as Partial<Loc>;
          const pending = loc.pendingTraversal;
          loc.pendingTraversal = undefined;
          const index = loc.index ?? 0;
          if (pending) {
            t[NAV] = { type: 'traverse', delta: pending.delta, index };
          } else {
            // A redirect while a traversal runs keeps the traversal.
            const active = this._routerMicrolib.activeTransition;
            const prev =
              active && active !== t
                ? (active[NAV] as Navigation | (() => Navigation) | undefined)
                : undefined;
            const prevNav = typeof prev === 'function' ? prev() : prev;
            if (prevNav && prevNav.type === 'traverse') t[NAV] = prevNav;
            else if (first) t[NAV] = { type: 'initial', delta: 0, index };
            else
              // Push or replace is only known once `.method(...)` had its chance: decide on read. `null` is a
              // URL-driven transition (`handleURL`, a test's `visit`): the location already holds the new entry.
              t[NAV] = (): Navigation => {
                const method = t['urlMethod'];
                if (method == null) return { type: 'push', delta: 0, index };
                // The same rule router_js `_updateURL` applies: a replaceWith that aborts a push still pushes.
                const replaces =
                  t['isCausedByInitialTransition'] ||
                  (method === 'replace' &&
                    (!t['isCausedByAbortingTransition'] ||
                      t['isCausedByAbortingReplaceTransition'] ||
                      t['queryParamsOnly']));
                return replaces
                  ? { type: 'replace', delta: 0, index }
                  : { type: 'push', delta: 0, index: index + 1 };
              };
          }
          first = false;
          if (!transitionProto) {
            transitionProto = Object.getPrototypeOf(t) as object;
            const proto = transitionProto as AnyRecord;
            const abort = proto['abort'] as (this: AnyRecord) => unknown;
            proto['abort'] = function (this: AnyRecord) {
              // `this.router` is router_js's router, one per app.
              const router = this['router'] as AnyRecord;
              const before = router[ABORTING];
              router[ABORTING] = this;
              try {
                return abort.call(this);
              } finally {
                router[ABORTING] = before;
              }
            };
            Object.defineProperty(transitionProto, 'navigation', {
              configurable: true,
              get(this: AnyRecord): Navigation | undefined {
                const v = this[NAV] as
                  Navigation | (() => Navigation) | undefined;
                return typeof v === 'function' ? v() : v;
              },
            });
          }
        });
      }
      return result;
    },
  });

  // ------------------------------------------------------------------------------------------------ router service
  const S = RouterService.prototype as unknown as AnyRecord;
  const loc = (s: AnyRecord) =>
    (s['_router'] as Router).location as Partial<Loc>;
  patch(S, {
    go(this: AnyRecord, delta: number) {
      const l = loc(this);
      if (typeof l.go !== 'function')
        throw new Error('this location cannot go(delta)');
      l.go(delta);
    },
    back(this: AnyRecord & { go(d: number): void }) {
      this.go(-1);
    },
    forward(this: AnyRecord & { go(d: number): void }) {
      this.go(1);
    },
  });
  Object.defineProperty(S, 'historyIndex', {
    configurable: true,
    get(this: AnyRecord) {
      return loc(this).index ?? 0;
    },
  });
  Object.defineProperty(S, 'canGoBack', {
    configurable: true,
    get(this: AnyRecord) {
      return (loc(this).index ?? 0) > 0;
    },
  });
}

/** `transition.navigation`, once installed. */
export function navigationOf(transition: unknown): Navigation | undefined {
  return (transition as { navigation?: Navigation } | undefined)?.navigation;
}
