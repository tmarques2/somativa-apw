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
    <div class="flex h-[210px] w-[390px] max-w-full items-center overflow-hidden">
      <div
        class="flex w-max items-center gap-[15px] transition-transform duration-[400ms] ease-in-out"
        :class="{
          'translate-x-[135px]': activeIndex === 0,
          'translate-x-0': activeIndex === 1,
          '-translate-x-[135px]': activeIndex === 2,
        }"
      >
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
            class="h-[180px] w-[120px] cursor-pointer object-cover opacity-80 brightness-[0.4] transition-all duration-[400ms] ease-in-out"
            :class="activeIndex === index
              ? 'scale-[1.15] opacity-100 brightness-100'
              : 'scale-[0.9] hover:scale-100 hover:brightness-80'"
          />
        </RouterLink>
      </div>
    </div>

    <div class="mt-5 flex gap-[15px]">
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