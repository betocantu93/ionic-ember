/**
 * React Router 6's relative link resolution (`resolveTo`, `resolvePath`), for `routerLink`s that do not start with
 * `/`. A link resolves against the URL matched by the route it is rendered in; each `..` goes up one route level,
 * not one URL segment.
 */

/** Whether `to` is a relative link: not absolute (`/x`), protocol-relative (`//host`) or with a scheme (`mailto:`). */
export function isRelativeLink(to: string): boolean {
  return !/^(\/|[a-z][a-z\d+.-]*:)/i.test(to);
}

/**
 * Resolves `to` from a route.
 *
 * @param routePathnames The URLs matched by the route the link is rendered in and by each of its ancestors, root
 *   first, one per level that adds to the URL (React Router's `getPathContributingMatches`).
 * @param locationPathname The current pathname, for a link that only changes the search or hash.
 */
export function resolveTo(
  to: string,
  routePathnames: readonly string[],
  locationPathname: string,
): string {
  const parsed = parsePath(to);
  const isEmptyPath = to === '' || parsed.pathname === '';
  const toPathname = isEmptyPath ? '/' : parsed.pathname;

  let from: string;
  if (toPathname === undefined) {
    from = locationPathname;
  } else {
    let index = routePathnames.length - 1;
    // `..` at the start goes up route levels, not URL segments.
    if (toPathname.startsWith('..')) {
      const segments = toPathname.split('/');
      while (segments[0] === '..') {
        segments.shift();
        index -= 1;
      }
      parsed.pathname = segments.join('/');
    }
    from = index >= 0 ? routePathnames[index]! : '/';
  }

  let pathname = parsed.pathname
    ? parsed.pathname.startsWith('/')
      ? parsed.pathname
      : resolvePathname(parsed.pathname, from)
    : from;

  const hasExplicitTrailingSlash =
    !!toPathname && toPathname !== '/' && toPathname.endsWith('/');
  const hasCurrentTrailingSlash =
    (isEmptyPath || toPathname === '.') && locationPathname.endsWith('/');
  if (
    !pathname.endsWith('/') &&
    (hasExplicitTrailingSlash || hasCurrentTrailingSlash)
  )
    pathname += '/';

  return pathname + normalize(parsed.search, '?') + normalize(parsed.hash, '#');
}

function parsePath(path: string): {
  pathname?: string;
  search?: string;
  hash?: string;
} {
  const out: { pathname?: string; search?: string; hash?: string } = {};
  let rest = path;
  const hashIndex = rest.indexOf('#');
  if (hashIndex >= 0) {
    out.hash = rest.slice(hashIndex);
    rest = rest.slice(0, hashIndex);
  }
  const searchIndex = rest.indexOf('?');
  if (searchIndex >= 0) {
    out.search = rest.slice(searchIndex);
    rest = rest.slice(0, searchIndex);
  }
  if (rest) out.pathname = rest;
  return out;
}

function resolvePathname(relativePath: string, fromPathname: string): string {
  const segments = fromPathname.replace(/\/+$/, '').split('/');
  for (const segment of relativePath.split('/')) {
    if (segment === '..') {
      if (segments.length > 1) segments.pop();
    } else if (segment !== '.') {
      segments.push(segment);
    }
  }
  return segments.length > 1 ? segments.join('/') : '/';
}

function normalize(part: string | undefined, prefix: string): string {
  if (!part || part === prefix) return '';
  return part.startsWith(prefix) ? part : prefix + part;
}
