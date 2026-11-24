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
    class="absolute bottom-[5%] left-[2.5%] z-20 flex w-[95%] items-end gap-[30px] max-md:flex-col max-md:items-start max-md:gap-4"
  >
    <div class="min-w-0 flex-1">
      <MovieInfo
        :key="activeMovie.id"
        :movie="activeMovie"
        :active-index="activeIndex"
      />
    </div>

    <div class="flex flex-1 justify-end max-md:w-full max-md:justify-start">
      <MovieSelector
        :movies="movies"
        :active-index="activeIndex"
        @select="emit('select', $event)"
      />
    </div>
  </div>
</template>