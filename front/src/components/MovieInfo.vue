<script setup>
import { useRouter } from 'vue-router'

const props = defineProps({
  movie: {
    type: Object,
    required: true,
  },
  activeIndex: {
    type: Number,
    required: true,
  },
})

const router = useRouter()
const movieIndex = String(props.activeIndex + 1).padStart(2, '0')

function showDetails() {
  router.push({ name: 'detalhes', query: { id: props.movie.id } })
}
</script>

<template>
  <div class="w-full max-w-[850px] text-white">
    <span class="mb-[-10px] block text-4xl font-light tracking-[-2px] text-white/40 sm:text-5xl md:mb-[-15px] md:text-[4rem]">
      TOP {{ movieIndex }}
    </span>

    <h1 class="mb-3 break-words text-3xl font-bold leading-tight drop-shadow-[0_4px_10px_rgba(0,0,0,0.5)] sm:text-4xl md:mb-[15px] md:text-[3.5rem]">
      {{ movie.title }}
    </h1>

    <div class="mb-3 flex flex-wrap items-center gap-2 text-sm text-[#ccc] sm:mb-5 sm:gap-[15px] sm:text-[0.95rem]">
      <div class="flex gap-0.5 text-lg text-[#FFD700]" aria-label="5 de 5 estrelas">
        <span v-for="star in 5" :key="star" aria-hidden="true">★</span>
      </div>
      <span>{{ movie.genres.join(', ') }}</span>
      <span class="rounded bg-[#f7b731] px-2 py-1 text-xs font-bold text-[#333]">
        {{ movie.rating }}
      </span>
    </div>

    <p class="mb-4 line-clamp-3 max-w-[700px] text-sm leading-relaxed text-[#ccc] sm:text-base md:mb-[30px] md:line-clamp-none">
      {{ movie.description }}
    </p>

    <button
      class="flex items-center gap-2.5 rounded-[5px] border-0 bg-[#e50914] px-[25px] py-3 font-bold text-white transition hover:scale-[1.03] hover:bg-[#f40612] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
      type="button"
      @click="showDetails"
    >
      <svg
        class="size-[18px]"
        viewBox="0 0 24 24"
        fill="currentColor"
        aria-hidden="true"
      >
        <path d="M8 5.5a1 1 0 0 1 1.5-.86l10 6.5a1 1 0 0 1 0 1.72l-10 6.5A1 1 0 0 1 8 18.5z" />
      </svg>
      <span>Saiba Mais</span>
    </button>
  </div>
</template>