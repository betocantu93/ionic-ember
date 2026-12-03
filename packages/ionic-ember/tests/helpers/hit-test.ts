/**
 * Clicks whatever is topmost at the center of `target` (like a user, unlike `click()` which dispatches on the
 * element itself). Returns whether that was `target` or something inside it. The page is scrolled to the top first,
 * because inline overlays are positioned against the initial containing block.
 */
export function clickAtCenter(target: Element): boolean {
  window.scrollTo(0, 0);
  const rect = target.getBoundingClientRect();
  const x = rect.left + rect.width / 2;
  const y = rect.top + rect.height / 2;
  if (y < 0 || y > window.innerHeight || x < 0 || x > window.innerWidth) {
    throw new Error(
      `clickAtCenter: target is outside the viewport (${x}, ${y})`,
    );
  }
  const top = document.elementFromPoint(x, y);
  if (!top) return false;
  (top as HTMLElement).click();
  return top === target || target.contains(top);
}
