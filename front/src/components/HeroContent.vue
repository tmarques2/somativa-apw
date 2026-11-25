<script setup>
import { computed } from 'vue'
import MovieInfo from '@/components/MovieInfo.vue'
import MovieSelector from '@/components/MovieSelector.vue'

const props = defineProps({
  movies: {
    type: Array,
    required: true,
  },
  activeIndex: {
    type: Number,
    required: true,
  },
})

const emit = defineEmits(['select'])
const activeMovie = computed(() => props.movies[props.activeIndex])
</script>

<template>
  <div
    v-if="activeMovie"
    class="absolute bottom-[3%] left-4 z-20 flex w-[calc(100%-2rem)] flex-col items-start gap-4 md:bottom-[5%] md:left-[2.5%] md:w-[95%] md:flex-row md:items-end md:gap-[30px]"
  >
    <div class="min-w-0 flex-1">
      <MovieInfo
        :key="activeMovie.id"
        :movie="activeMovie"
        :active-index="activeIndex"
      />
    </div>

    <div class="flex w-full justify-start md:w-auto md:flex-1 md:justify-end">
      <MovieSelector
        :movies="movies"
        :active-index="activeIndex"
        @select="emit('select', $event)"
      />
    </div>
  </div>
</template>