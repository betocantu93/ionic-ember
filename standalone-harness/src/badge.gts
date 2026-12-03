import Component from '@glimmer/component';
import { service } from '@ember/service';
import { IonChip } from 'ionic-ember';
import type Session from './session.ts';

/** A second mount sharing the first mount's owner, so it sees the same Session. */
export default class SecondMount extends Component {
  @service declare session: Session;
  <template><IonChip data-test-second>{{this.session.user}} · {{if this.session.notifications "on" "off"}}</IonChip></template>
}
