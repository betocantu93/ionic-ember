/**
 * Playwright util `trackPeakMatchCount`: the most elements matching `selector` (and containing `text`) seen at once
 * from now until the returned function is called.
 */
export function trackPeakMatchCount(
  selector: string,
  text?: string,
): () => number {
  const count = () => {
    const matches = Array.from(document.querySelectorAll(selector));
    return text
      ? matches.filter((el) => el.textContent?.includes(text)).length
      : matches.length;
  };
  let peak = count();
  const observer = new MutationObserver(() => {
    peak = Math.max(peak, count());
  });
  observer.observe(document.body, {
    subtree: true,
    childList: true,
    characterData: true,
  });
  return () => {
    observer.disconnect();
    return Math.max(peak, count());
  };
}
