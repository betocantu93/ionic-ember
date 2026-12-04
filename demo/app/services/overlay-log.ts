import Service from '@ember/service';
import { tracked } from '@glimmer/tracking';

export interface LogEntry {
  id: number;
  source: string;
  role: string;
  data: string;
}

/** What `role` and `data` look like in the log: `undefined` stays visible, objects become compact JSON. */
export function show(value: unknown): string {
  if (value === undefined) return 'undefined';
  if (typeof value === 'string') return JSON.stringify(value);
  try {
    return JSON.stringify(value) ?? String(value);
  } catch {
    return String(value);
  }
}

/**
 * The Overlays tab's live log: every overlay on the page reports its `role` and `data` here. It is a service so
 * that the modal and popover contents (Glimmer components rendered with the app's owner) can inject it too.
 */
export default class OverlayLogService extends Service {
  @tracked entries: LogEntry[] = [];
  private nextId = 1;

  get last(): LogEntry | undefined {
    return this.entries[0];
  }

  add = (source: string, role: unknown, data?: unknown): void => {
    const entry: LogEntry = {
      id: this.nextId++,
      source,
      role: role === undefined ? 'undefined' : String(role),
      data: show(data),
    };
    this.entries = [entry, ...this.entries].slice(0, 30);
  };

  /** Logs an overlay's dismiss event (`event.detail` is `{ data, role }`). */
  dismissed = (source: string, event: CustomEvent<{ data?: unknown; role?: string }>): void => {
    this.add(source, event.detail.role, event.detail.data);
  };

  clear = (): void => {
    this.entries = [];
  };
}

declare module '@ember/service' {
  interface Registry {
    'overlay-log': OverlayLogService;
  }
}
