import Component from '@glimmer/component';
import type Owner from '@ember/owner';
import { defineCustomElement } from 'ionicons/components/ion-icon.js';
import ionBind from '../modifiers/ion-bind.ts';
import { getConfig } from '../setup.ts';
import type { NativeArgs } from '../types.ts';

defineCustomElement();

export interface IonIconSignature {
  Element: HTMLElement;
  Args: NativeArgs & {
    color?: string;
    flipRtl?: boolean;
    icon?: string;
    ios?: string;
    md?: string;
    lazy?: boolean;
    mode?: 'ios' | 'md';
    /** Has no effect; import icons from `ionicons/icons` and pass them as `@icon`. */
    name?: string;
    size?: string;
    src?: string;
    ariaLabel?: string;
    ariaHidden?: string;
  };
  Blocks: { default: [] };
}

const NAME_WARNING =
  'In ionic-ember, you import icons from "ionicons/icons" and set the icon you imported to the "icon" property. Setting the "name" property has no effect.';

/** `<ion-icon>` with the same `ios`/`md` selection as @ionic/react's `IonIcon`. */
export default class IonIcon extends Component<IonIconSignature> {
  constructor(owner: Owner, args: IonIconSignature['Args']) {
    super(owner, args);
    if (args.name) console.warn(NAME_WARNING);
  }

  get resolved(): Record<string, unknown> {
    const { icon, ios, md, mode, name: _name, ...rest } = this.args;
    const iconMode = mode ?? (getConfig()?.get('mode') as string | undefined);
    let iconToUse = icon;
    if (ios || md)
      iconToUse =
        iconMode === 'ios' ? (ios ?? md ?? icon) : (md ?? ios ?? icon);
    return {
      ...rest,
      ...(iconToUse !== undefined ? { icon: iconToUse } : {}),
      ...(mode ? { mode } : {}),
    };
  }

  <template>
    <ion-icon {{ionBind this.resolved}} ...attributes>{{yield}}</ion-icon>
  </template>
}
