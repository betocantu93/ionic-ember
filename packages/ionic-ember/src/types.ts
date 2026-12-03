/**
 * Native element properties a wrapper also accepts as `@args` (React accepts them as props). They are assigned as
 * properties like any other arg; nullish values remove the attribute.
 */
export interface NativeArgs {
  id?: string | null;
  title?: string | null;
  hidden?: boolean;
  lang?: string;
  dir?: string;
  tabIndex?: number;
  slot?: string;
  class?: string;
}
