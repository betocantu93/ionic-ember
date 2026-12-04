import { tracked } from '@glimmer/tracking';

/** Nav lifecycle events, newest first. Passed to every page through `@rootParams` / `@componentProps`. */
export class NavLog {
  @tracked entries: string[] = [];

  add = (page: string, event: string) => {
    this.entries = [`${page} · ${event}`, ...this.entries].slice(0, 12);
  };

  clear = () => (this.entries = []);
}

export interface Planet {
  id: number;
  name: string;
  moons: number;
  note: string;
}

export const PLANETS: Planet[] = [
  {
    id: 1,
    name: 'Mercury',
    moons: 0,
    note: 'The smallest planet, and the closest to the Sun.',
  },
  {
    id: 2,
    name: 'Venus',
    moons: 0,
    note: 'Spins backwards: the Sun rises in the west.',
  },
  {
    id: 3,
    name: 'Earth',
    moons: 1,
    note: 'The only planet known to have liquid water on its surface.',
  },
  {
    id: 4,
    name: 'Mars',
    moons: 2,
    note: 'Home of Olympus Mons, the tallest volcano in the solar system.',
  },
  {
    id: 5,
    name: 'Jupiter',
    moons: 95,
    note: 'Its Great Red Spot is a storm larger than Earth.',
  },
];
