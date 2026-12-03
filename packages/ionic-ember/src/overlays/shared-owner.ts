import { sharedStandaloneOwner } from '../standalone/owner.ts';

/**
 * The owner used to render overlay contents when the caller has none (a controller called from plain code, or a
 * context object without an owner). `renderComponent` caches one renderer per owner, so this is one stable object
 * per page: the standalone mode's shared owner (`sharedStandaloneOwner`), which can hold services
 * (`owner.register('service:session', Session)`).
 */
export function sharedOwner(): object {
  return sharedStandaloneOwner();
}
