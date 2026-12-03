import { waitUntil } from '@ember/test-helpers';

/**
 * The `href` a link would open, as Cypress's `have.attr('href')` reads it from React Router's `<a>`:
 * `ion-router-link` keeps it on the `<a>` in its shadow root.
 */
export async function linkHref(selector: string): Promise<string | null> {
  const host = document.querySelector(selector)!;
  const anchor = await waitUntil(() => host.shadowRoot?.querySelector('a'));
  return anchor.getAttribute('href');
}
