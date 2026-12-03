/**
 * QUnit helpers for apps that use `ionic-ember-router` (`import { ... } from 'ionic-ember-router/test-support'`).
 * They are the counterparts of the Cypress commands of `@ionic/react-router`'s test app
 * (`test/base/tests/e2e/support/commands.js`): `cy.ionPageVisible` → `assertIonPageVisible`, `cy.go('back')` →
 * `browserBack`, `cy.ionBackClick` → `ionBackClick`, and so on.
 *
 * Pages are found by `data-pageid` (what the upstream pages set on `IonPage`), else by `id`.
 *
 * Browser back/forward go through the `HistoryAdapter` of `service:ion-router`: with Ember's `none` location
 * (acceptance tests) that is the in-memory history, which traverses like a browser would.
 */
import { click, getContext, settled } from '@ember/test-helpers';
import type { TestContext } from '@ember/test-helpers';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import * as QUnit from 'qunit';
import type IonRouterService from './services/ion-router.ts';

type OwnerLike = Owner | { owner: Owner } | undefined;

function ownerOf(from: OwnerLike): Owner {
  if (from && 'owner' in from) return from.owner;
  if (from) return from;
  const context = getContext() as TestContext | undefined;
  if (!context?.owner) {
    throw new Error(
      'ionic-ember-router/test-support: no test context. Pass the owner, or call this inside a test that ran setupApplicationTest.',
    );
  }
  return context.owner;
}

/** `service:ion-router` of the app under test. */
export function ionRouterService(from?: OwnerLike): IonRouterService {
  return ownerOf(from).lookup('service:ion-router');
}

/** `history.go(delta)` through the router's history adapter, then waits for the transition and page animations. */
export async function browserGo(
  delta: number,
  from?: OwnerLike,
): Promise<void> {
  ionRouterService(from).history.go(delta);
  await settled();
}

/** The browser's back button (`cy.go('back')`). */
export function browserBack(from?: OwnerLike): Promise<void> {
  return browserGo(-1, from);
}

/** The browser's forward button (`cy.go('forward')`). */
export function browserForward(from?: OwnerLike): Promise<void> {
  return browserGo(1, from);
}

/**
 * Android's hardware back button (`cy.ionHardwareBackEvent()`). Does what core's `startHardwareBackButton` does on
 * a `backbutton` event, whatever the `hardwareBackButton` config says: dispatches `ionBackButton` on `document`,
 * collects the handlers registered on it and runs the one with the highest priority (`processNextHandler` runs the
 * next one).
 */
export async function hardwareBack(): Promise<void> {
  interface Registered {
    priority: number;
    handler: (processNextHandler: () => void) => Promise<unknown> | void;
    id: number;
  }
  let handlers: Registered[] = [];
  let index = 0;
  const event = new CustomEvent('ionBackButton', {
    bubbles: false,
    detail: {
      register(priority: number, handler: Registered['handler']) {
        handlers.push({ priority, handler, id: index++ });
      },
    },
  });
  document.dispatchEvent(event);

  const processHandlers = (): void => {
    if (handlers.length === 0) return;
    let selected = handlers[0]!;
    for (const h of handlers) if (h.priority >= selected.priority) selected = h;
    handlers = handlers.filter((h) => h.id !== selected.id);
    void selected.handler(processHandlers);
  };
  processHandlers();
  await settled();
}

// -------------------------------------------------------------------------------------------------------------
// Pages
// -------------------------------------------------------------------------------------------------------------

function pageSelector(id: string): string {
  return `.ion-page[data-pageid="${id}"], .ion-page#${CSS.escape(id)}:not([data-pageid])`;
}

/** Every `.ion-page` element with this page id. */
export function findIonPages(id: string): HTMLElement[] {
  return Array.from(document.querySelectorAll<HTMLElement>(pageSelector(id)));
}

function isShown(el: HTMLElement): boolean {
  return (
    !el.classList.contains('ion-page-hidden') &&
    !el.classList.contains('ion-page-invisible')
  );
}

function pushResult(
  result: boolean,
  actual: unknown,
  expected: unknown,
  message: string,
): void {
  const current = (QUnit.config as { current?: { assert?: Assert } }).current;
  const assert = current?.assert;
  if (!assert)
    throw new Error(
      `ionic-ember-router/test-support: ${message} (no current QUnit test)`,
    );
  assert.pushResult({ result, actual, expected, message });
}

function describePages(list: HTMLElement[]): string[] {
  return list.map((el) =>
    [...el.classList].filter((c) => c.startsWith('ion-page')).join(' '),
  );
}

/** `cy.ionPageVisible(id)`: exactly one page with this id, neither `ion-page-hidden` nor `ion-page-invisible`. */
export function assertIonPageVisible(id: string, message?: string): void {
  const found = findIonPages(id);
  pushResult(
    found.length === 1 && isShown(found[0]!),
    describePages(found),
    ['ion-page'],
    message ?? `page "${id}" is visible`,
  );
}

/** `cy.ionPageHidden(id)`: exactly one page with this id, with `ion-page-hidden`. */
export function assertIonPageHidden(id: string, message?: string): void {
  const found = findIonPages(id);
  pushResult(
    found.length === 1 && found[0]!.classList.contains('ion-page-hidden'),
    describePages(found),
    ['ion-page ion-page-hidden'],
    message ?? `page "${id}" is hidden`,
  );
}

/** `cy.ionPageDoesNotExist(id)`. */
export function assertIonPageDoesNotExist(id: string, message?: string): void {
  const found = findIonPages(id);
  pushResult(
    found.length === 0,
    describePages(found),
    [],
    message ?? `page "${id}" does not exist`,
  );
}

/** Whether `el` is inside a page that is hidden or waiting to enter. */
function inHiddenPage(el: Element): boolean {
  for (
    let p = el.closest('.ion-page');
    p;
    p = p.parentElement?.closest('.ion-page') ?? null
  ) {
    if (!isShown(p as HTMLElement)) return true;
  }
  return false;
}

/** Whitespace collapsed, as `cy.contains` compares text. */
function normalize(text: string | null): string {
  return (text ?? '').replace(/\s+/g, ' ').trim();
}

/**
 * The first element matching `selector` whose text contains `text` (`cy.contains(selector, text)`), preferring
 * one that is not inside a hidden page.
 */
export function findByText(selector: string, text: string): HTMLElement {
  const all = Array.from(
    document.querySelectorAll<HTMLElement>(selector),
  ).filter((el) => normalize(el.textContent).includes(normalize(text)));
  const el = all.find((e) => !inHiddenPage(e)) ?? all[0];
  if (!el)
    throw new Error(
      `ionic-ember-router/test-support: no ${selector} contains "${text}"`,
    );
  return el;
}

/** `cy.ionNav(selector, text)`: click the element that contains `text`, wait for the navigation. */
export async function ionNav(selector: string, text: string): Promise<void> {
  await click(findByText(selector, text));
}

/** `cy.ionTabClick(text)`. */
export async function ionTabClick(text: string): Promise<void> {
  await click(findByText('ion-tab-button', text));
}

/** `cy.ionBackClick(pageId)`: click the `ion-back-button` of that page. */
export async function ionBackClick(pageId: string): Promise<void> {
  const page = findIonPages(pageId).find(isShown) ?? findIonPages(pageId)[0];
  const button = page?.querySelector('ion-back-button');
  if (!button)
    throw new Error(
      `ionic-ember-router/test-support: page "${pageId}" has no ion-back-button`,
    );
  await click(button);
}

/** `cy.ionMenuClick()`: the first `ion-menu-button`. */
export async function ionMenuClick(): Promise<void> {
  const button = document.querySelector('ion-menu-button');
  if (!button)
    throw new Error('ionic-ember-router/test-support: no ion-menu-button');
  await click(button);
}

/** `cy.ionMenuNav(text)`: the `ion-item` with this text (inside the menu or not). */
export async function ionMenuNav(text: string): Promise<void> {
  await click(findByText('ion-menu ion-item', text));
}

// -------------------------------------------------------------------------------------------------------------
// Lifecycle
// -------------------------------------------------------------------------------------------------------------

export const LIFECYCLE_EVENTS = [
  'ionViewWillEnter',
  'ionViewDidEnter',
  'ionViewWillLeave',
  'ionViewDidLeave',
] as const;
export type LifecycleEventName = (typeof LIFECYCLE_EVENTS)[number];

export interface LifecycleLog {
  /** Every event, in order, as `"<page id>:<event>"`. */
  readonly entries: string[];
  /** The events one page received, in order. */
  forPage(id: string): LifecycleEventName[];
  /** How many times a page received an event. */
  count(id: string, event: LifecycleEventName): number;
  clear(): void;
  stop(): void;
}

/**
 * Records the four `ionView*` events of every page (`test/base/src/utils/lifecycleEvents.ts`). Listens on
 * `document` in the capture phase, so pages need no handler. Stops when the test's owner is destroyed.
 */
export function lifecycleLog(from?: OwnerLike): LifecycleLog {
  const entries: string[] = [];
  const listener = (event: Event) => {
    const el = event.target as HTMLElement | null;
    if (!el?.classList?.contains('ion-page')) return;
    const id = el.dataset['pageid'] ?? el.id;
    entries.push(`${id}:${event.type}`);
  };
  for (const name of LIFECYCLE_EVENTS)
    document.addEventListener(name, listener, true);
  let stopped = false;
  const stop = () => {
    if (stopped) return;
    stopped = true;
    for (const name of LIFECYCLE_EVENTS)
      document.removeEventListener(name, listener, true);
  };
  let owner: Owner | undefined;
  try {
    owner = ownerOf(from);
  } catch {
    owner = undefined;
  }
  if (owner) registerDestructor(owner, stop);
  return {
    entries,
    forPage(id) {
      const prefix = `${id}:`;
      return entries
        .filter((e) => e.startsWith(prefix))
        .map((e) => e.slice(prefix.length) as LifecycleEventName);
    },
    count(id, event) {
      return entries.filter((e) => e === `${id}:${event}`).length;
    },
    clear() {
      entries.length = 0;
    },
    stop,
  };
}
