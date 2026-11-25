<script setup>
const props = defineProps({
  activeGenre: {
    type: String,
    default: 'Todos',
  },
  genres: {
    type: Array,
    default: () => [
      'Todos',
      'Romance',
      'Comédia',
      'Ação',
      'Aventura',
      'Fantasia',
      'Terror',
      'Drama',
      'Ficção Científica',
      'Suspense',
    ],
  },
})

const emit = defineEmits(['select-genre'])
</script>

<template>
  <nav
    class="my-5 flex flex-nowrap justify-start gap-2 overflow-x-auto px-1 py-2 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden sm:my-[30px] sm:flex-wrap sm:justify-center sm:gap-3 sm:overflow-visible"
    aria-label="Filtro de gêneros"
  >
    <button
      v-for="genre in props.genres"
      :key="genre"
      class="shrink-0 rounded-full border border-transparent bg-[#333]/70 px-4 py-2 text-sm font-semibold text-white transition hover:bg-[#e50914] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white sm:px-5 sm:py-2.5 sm:text-[0.9rem]"
      :class="{ 'bg-[#e50914]': genre === activeGenre }"
      type="button"
      :aria-pressed="genre === activeGenre"
      @click="emit('select-genre', genre)"
    >
      {{ genre }}
    </button>
  </nav>
</template>