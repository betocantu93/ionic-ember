import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import type { TOC } from '@ember/component/template-only';
import { IonList, IonItem, IonLabel, IonIcon } from 'ionic-ember';

export interface MenuItem {
  value: string;
  label: string;
  icon: string;
}

export interface PopoverMenuSignature {
  Args: { items: MenuItem[]; onSelect: (value: string) => void };
}

/** Contents of the `useIonPopover` example: a template-only component, its args typed like any other. */
const PopoverMenu: TOC<PopoverMenuSignature> = <template>
  <IonList @lines="none">
    {{#each @items as |item|}}
      <IonItem @button={{true}} @detail={{false}} class="popover-menu-item" {{on "click" (fn @onSelect item.value)}}>
        <IonIcon slot="start" @icon={{item.icon}} aria-hidden="true" />
        <IonLabel>{{item.label}}</IonLabel>
      </IonItem>
    {{/each}}
  </IonList>
</template>;

export default PopoverMenu;
