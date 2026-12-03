import Modifier from 'ember-modifier';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { ArgsFor } from 'ember-modifier';
import { createAnimation } from '@ionic/core/components';
import type {
  Animation,
  AnimationCallbackOptions,
  AnimationDirection,
  AnimationFill,
  AnimationKeyFrames,
  AnimationLifecycle,
} from '@ionic/core/components';

interface PartialPropertyValue {
  property: string;
  value: unknown;
}
interface PropertyValue {
  property: string;
  fromValue: unknown;
  toValue: unknown;
}

/** @ionic/react's `CreateAnimationProps`, plus `register` (replaces `ref.animation`). */
export interface IonAnimationOptions {
  delay?: number;
  direction?: AnimationDirection;
  duration?: number;
  easing?: string;
  fill?: AnimationFill;
  iterations?: number;
  id?: string;

  afterAddRead?: () => void;
  afterAddWrite?: () => void;
  afterClearStyles?: string[];
  afterStyles?: { [property: string]: unknown };
  afterAddClass?: string | string[];
  afterRemoveClass?: string | string[];

  beforeAddRead?: () => void;
  beforeAddWrite?: () => void;
  beforeClearStyles?: string[];
  beforeStyles?: { [property: string]: unknown };
  beforeAddClass?: string | string[];
  beforeRemoveClass?: string | string[];

  onFinish?:
    | { callback: AnimationLifecycle; opts?: AnimationCallbackOptions }
    | { callback: AnimationLifecycle; opts?: AnimationCallbackOptions }[];

  keyframes?: AnimationKeyFrames;
  from?: PartialPropertyValue[] | PartialPropertyValue;
  to?: PartialPropertyValue[] | PartialPropertyValue;
  fromTo?: PropertyValue[] | PropertyValue;

  play?: boolean;
  pause?: boolean;
  stop?: boolean;
  destroy?: boolean;

  progressStart?: { forceLinearEasing: boolean; step?: number };
  progressStep?: { step: number };
  progressEnd?: { playTo: 0 | 1 | undefined; step: number; dur?: number };

  /** Receives the `Animation` once, when the modifier installs. */
  register?: (animation: Animation) => void;
}

interface IonAnimationSignature {
  Element: HTMLElement;
  Args: { Named: IonAnimationOptions };
}

type Props = Record<string, unknown>;

const RESERVED = new Set([
  'progressStart',
  'progressStep',
  'progressEnd',
  'pause',
  'stop',
  'destroy',
  'play',
  'from',
  'to',
  'fromTo',
  'onFinish',
  // Ember additions: `id` goes to `createAnimation` (on the Animation it is a property, not a method).
  'id',
  'register',
]);

const list = <T>(value: T | T[]): T[] =>
  Array.isArray(value) ? value : [value];

function checkConfig(animation: Animation, current: Props, prev: Props): void {
  for (const key of Object.keys(current)) {
    if (RESERVED.has(key) || current[key] === prev[key]) continue;
    const method = (animation as unknown as Record<string, unknown>)[key];
    if (typeof method === 'function')
      (method as (v: unknown) => void).call(animation, current[key]);
  }
  const from = current['from'] as IonAnimationOptions['from'];
  if (from && from !== prev['from'])
    list(from).forEach((v) => animation.from(v.property, v.value as string));
  const to = current['to'] as IonAnimationOptions['to'];
  if (to && to !== prev['to'])
    list(to).forEach((v) => animation.to(v.property, v.value as string));
  const fromTo = current['fromTo'] as IonAnimationOptions['fromTo'];
  if (fromTo && fromTo !== prev['fromTo']) {
    list(fromTo).forEach((v) =>
      animation.fromTo(v.property, v.fromValue as string, v.toValue as string),
    );
  }
  const onFinish = current['onFinish'] as IonAnimationOptions['onFinish'];
  if (onFinish && onFinish !== prev['onFinish']) {
    list(onFinish).forEach((v) => animation.onFinish(v.callback, v.opts));
  }
}

function checkProgress(
  animation: Animation,
  current: IonAnimationOptions,
  prev: IonAnimationOptions,
): void {
  const { progressStart, progressStep, progressEnd } = current;
  if (
    progressStart &&
    (prev.progressStart?.forceLinearEasing !==
      progressStart.forceLinearEasing ||
      prev.progressStart?.step !== progressStart.step)
  ) {
    animation.progressStart(
      progressStart.forceLinearEasing,
      progressStart.step,
    );
  }
  if (progressStep && prev.progressStep?.step !== progressStep.step) {
    animation.progressStep(progressStep.step);
  }
  if (
    progressEnd &&
    (prev.progressEnd?.playTo !== progressEnd.playTo ||
      prev.progressEnd?.step !== progressEnd.step ||
      prev.progressEnd?.dur !== progressEnd.dur)
  ) {
    animation.progressEnd(
      progressEnd.playTo,
      progressEnd.step,
      progressEnd.dur,
    );
  }
}

function checkPlayback(
  animation: Animation,
  current: IonAnimationOptions,
  prev: IonAnimationOptions,
): void {
  if (!prev.play && current.play) void animation.play();
  if (!prev.pause && current.pause) animation.pause();
  if (!prev.stop && current.stop) animation.stop();
  if (!prev.destroy && current.destroy) animation.destroy();
}

/**
 * @ionic/react's `CreateAnimation` as a modifier: animates the element it is on with core's `createAnimation`.
 * Named args are `CreateAnimationProps`; on each update only the args that changed are applied, and
 * `play`/`pause`/`stop`/`destroy` act when they turn `true`, as in React.
 *
 *   <div {{ionAnimation duration=300 fromTo=(hash property="opacity" fromValue="0" toValue="1") play=this.play}} />
 */
export default class IonAnimation extends Modifier<IonAnimationSignature> {
  animation?: Animation;
  private prev: IonAnimationOptions = {};

  constructor(owner: Owner, args: ArgsFor<IonAnimationSignature>) {
    super(owner, args);
    registerDestructor(this, () => this.animation?.destroy());
  }

  modify(el: HTMLElement, _positional: [], named: IonAnimationOptions): void {
    const current: IonAnimationOptions = { ...named };
    if (!this.animation) {
      const animation = createAnimation(current.id);
      animation.addElement(el);
      this.animation = animation;
      current.register?.(animation);
      checkConfig(animation, current as Props, {});
      checkPlayback(animation, current, {});
    } else {
      checkConfig(this.animation, current as Props, this.prev as Props);
      checkProgress(this.animation, current, this.prev);
      checkPlayback(this.animation, current, this.prev);
    }
    this.prev = current;
  }
}

export { IonAnimation as ionAnimation };
