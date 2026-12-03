/**
 * The owner used to render overlay contents when the caller has none (a controller called from plain code, or a
 * context object without an owner). `renderComponent` caches one renderer per owner, so this must be one stable
 * object per page.
 *
 * TODO(standalone): `src/standalone/owner.ts` (`createIonicOwner`, DESIGN §8.2) replaces this minimal owner. Until
 * then it only answers `lookup()` with `undefined`, so `@service` in overlay contents throws a clear error instead
 * of reading from an unrelated application.
 */

export interface MinimalOwner {
  lookup(fullName: string): unknown;
}

let shared: object | undefined;

export function sharedOwner(): object {
  shared ??= { lookup: () => undefined } satisfies MinimalOwner;
  return shared;
}

/** Lets the standalone mode install its own page-wide owner. Internal. */
export function setSharedOwner(owner: object | undefined): void {
  shared = owner;
}
