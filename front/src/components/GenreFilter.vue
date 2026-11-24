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
  <nav class="my-[30px] flex flex-wrap justify-center gap-3" aria-label="Filtro de gêneros">
    <button
      v-for="genre in props.genres"
      :key="genre"
      class="rounded-full border border-transparent bg-[#333]/70 px-5 py-2.5 text-[0.9rem] font-semibold text-white transition hover:bg-[#e50914] focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
      :class="{ 'bg-[#e50914]': genre === activeGenre }"
      type="button"
      :aria-pressed="genre === activeGenre"
      @click="emit('select-genre', genre)"
    >
      {{ genre }}
    </button>
  </nav>
</template>