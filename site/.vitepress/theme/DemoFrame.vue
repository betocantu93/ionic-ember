<script setup lang="ts">
/**
 * The demo app (`/demo`, built from the repository's `demo/` package) in a phone-sized frame, opened at `path`
 * (a hash route such as `/components/buttons`). It follows the site's light/dark theme; the iOS/Material switch
 * reloads it in the other mode.
 */
import { computed, ref } from "vue";
import { useData, withBase } from "vitepress";

const props = withDefaults(defineProps<{ path?: string; height?: number }>(), {
  path: "/",
  height: 720,
});
const { isDark } = useData();
const mode = ref<"ios" | "md">("ios");

const src = computed(() => {
  const query = new URLSearchParams({
    "ionic:mode": mode.value,
    dark: isDark.value ? "1" : "0",
  });
  return `${withBase("/demo/")}?${query}#${props.path}`;
});
</script>

<template>
  <figure class="demo-frame">
    <div class="demo-frame__bar">
      <button
        :class="{ active: mode === 'ios' }"
        type="button"
        @click="mode = 'ios'"
      >
        iOS
      </button>
      <button
        :class="{ active: mode === 'md' }"
        type="button"
        @click="mode = 'md'"
      >
        Material
      </button>
      <a :href="src" target="_blank" rel="noopener">Open ↗</a>
    </div>
    <div class="demo-frame__device" :style="{ height: `${height}px` }">
      <iframe
        :key="src"
        :src="src"
        title="ionic-ember demo"
        loading="lazy"
      ></iframe>
    </div>
  </figure>
</template>
