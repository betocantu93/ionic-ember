import { tracked } from '@glimmer/tracking';

export default class Session {
  @tracked user = 'Ana';
  @tracked notifications = false;
}
