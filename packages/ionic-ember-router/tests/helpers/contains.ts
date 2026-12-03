/**
 * Cypress `cy.get(selector).should('contain', text)`: some element matching `selector`, hidden or not, contains
 * `text`, with whitespace collapsed as Cypress does.
 */
export function assertSomeContains(
  assert: Assert,
  selector: string,
  text: string,
): void {
  const texts = Array.from(document.querySelectorAll(selector)).map((el) =>
    (el.textContent ?? '').replace(/\s+/g, ' ').trim(),
  );
  assert.pushResult({
    result: texts.some((t) => t.includes(text)),
    actual: texts,
    expected: text,
    message: `some ${selector} contains "${text}"`,
  });
}
