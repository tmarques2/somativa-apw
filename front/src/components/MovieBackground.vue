<script setup>
defineProps({
  movies: {
    type: Array,
    required: true,
  },
  activeIndex: {
    type: Number,
    required: true,
  },
})
</script>

<template>
  <div class="absolute inset-0 z-0" aria-hidden="true">
    <img
      v-for="(movie, index) in movies"
      :key="movie.id"
      :src="movie.backgroundUrl"
      alt=""
      class="absolute inset-0 h-full w-full object-cover object-[center_30%] opacity-0 transition-opacity duration-[1200ms] ease-in-out"
      :class="{ 'opacity-100': index === activeIndex }"
    />
    <div class="absolute inset-0 bg-gradient-to-r from-black/50 via-black/10 to-transparent" />
    <div class="absolute inset-0 bg-gradient-to-t from-black/30 via-transparent to-transparent" />
  </div>
</template>