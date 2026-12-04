const ids: Record<string, number> = { main: 0 };

/** `@ionic/react`'s `generateId(type)`: a counter per type, returned as a string. */
export function generateId(type = 'main'): string {
  const id = (ids[type] ?? 0) + 1;
  ids[type] = id;
  return id.toString();
}
