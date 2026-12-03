import Component from '@glimmer/component';
import { getOwner } from '@ember/owner';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';

/** Destroyed instances of `Greeting`, for destroy assertions. */
export const destroyedGreetings: Greeting[] = [];

export interface GreetingSignature {
  Args: { name: string; suffix?: string };
}

export class Greeting extends Component<GreetingSignature> {
  constructor(owner: Owner, args: GreetingSignature['Args']) {
    super(owner, args);
    registerDestructor(this, () => destroyedGreetings.push(this));
  }

  get ownerValue(): unknown {
    return getOwner(this);
  }

  <template>
    <p class="greeting">Hola {{@name}}{{@suffix}}</p>
  </template>
}

/** Records the owner it was rendered with. */
export const seenOwners: unknown[] = [];

export class OwnerProbe extends Component {
  constructor(owner: Owner, args: object) {
    super(owner, args);
    seenOwners.push(getOwner(this));
  }

  <template>
    <span class="owner-probe">probe</span>
  </template>
}
