/**
 * Pages of `@ionic/react-router`'s test app (`react-router/test/base/src/pages`) for the e2e suite, as `Feature`s:
 * a part of `Router.map` plus registrations. The QUnit suite's features (`tests/helpers/react-app`) are reused as
 * they are; pages only the e2e suite needs live next to this file.
 */
import type { Feature } from '../../tests/helpers/react-app/index.gts';

export type { Feature };

/** Registrations (`template:a.b`, `route:a/b`) as modules of the strict resolver (`./templates/a/b`). */
export function modulesOf(features: Feature[]): Record<string, unknown> {
  const modules: Record<string, unknown> = {};
  for (const feature of features) {
    for (const [fullName, value] of Object.entries(feature.registrations)) {
      const [type, name] = fullName.split(':') as [string, string];
      modules[`./${type}s/${name.replace(/\./g, '/')}`] = { default: value };
    }
  }
  return modules;
}
