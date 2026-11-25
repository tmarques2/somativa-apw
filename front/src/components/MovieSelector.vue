<script setup>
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

function goToPrev() {
  emit('select', props.activeIndex === 0 ? props.movies.length - 1 : props.activeIndex - 1)
}

function goToNext() {
  emit('select', (props.activeIndex + 1) % props.movies.length)
}
</script>

<template>
  <div class="flex flex-col items-end max-md:w-full max-md:items-start">
    <div class="flex h-[130px] w-full items-center justify-center gap-2 overflow-hidden sm:h-[170px] sm:gap-3 md:h-[210px] md:gap-[15px]">
        <RouterLink
          v-for="(movie, index) in movies"
          :key="movie.id"
          :to="{ name: 'detalhes', query: { id: movie.id } }"
          class="block border-0 bg-transparent p-0"
          :aria-label="`Ver detalhes de ${movie.title}`"
          :aria-current="activeIndex === index ? 'true' : undefined"
          :title="`Ver detalhes de ${movie.title}`"
        >
          <img
            :src="movie.posterUrl"
            :alt="movie.title"
            class="h-[105px] w-[70px] cursor-pointer object-cover opacity-80 brightness-[0.4] transition-all duration-[400ms] ease-in-out sm:h-[145px] sm:w-[96px] md:h-[180px] md:w-[120px]"
            :class="activeIndex === index
              ? 'scale-105 opacity-100 brightness-100'
              : 'scale-90 hover:scale-100 hover:brightness-80'"
          />
        </RouterLink>
    </div>

    <div class="mt-3 flex gap-3 sm:mt-5 sm:gap-[15px]">
      <button
        class="flex size-10 items-center justify-center rounded-full border border-white/40 bg-black/50 transition hover:border-white hover:bg-white/20 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
        type="button"
        aria-label="Filme anterior"
        @click="goToPrev"
      >
        <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <path d="m15 18-6-6 6-6" stroke="currentColor" stroke-width="2" />
        </svg>
      </button>
      <button
        class="flex size-10 items-center justify-center rounded-full border border-white/40 bg-black/50 transition hover:border-white hover:bg-white/20 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
        type="button"
        aria-label="Próximo filme"
        @click="goToNext"
      >
        <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
          <path d="m9 18 6-6-6-6" stroke="currentColor" stroke-width="2" />
        </svg>
      </button>
    </div>
  </div>
</template>