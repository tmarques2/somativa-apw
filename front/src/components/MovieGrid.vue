<script setup>
import FavoriteButton from '@/components/FavoriteButton.vue'
import { resolveMovieImage } from '@/utils/movieImage'

defineProps({
  movies: {
    type: Array,
    default: () => [],
  },
})
</script>

<template>
  <div class="grid grid-cols-2 gap-3 py-4 sm:grid-cols-[repeat(auto-fill,minmax(220px,1fr))] sm:gap-5 sm:py-5 lg:grid-cols-[repeat(auto-fill,minmax(260px,1fr))] lg:gap-[35px]">
    <article
      v-for="movie in movies"
      :key="movie.id ?? movie.id_filme"
      class="relative flex min-w-0 flex-col overflow-hidden rounded-lg bg-[#2c2c2c] transition duration-300 sm:hover:scale-105 sm:hover:shadow-[0_8px_25px_rgba(255,0,0,0.3)]"
    >
      <div class="absolute right-3 top-3 z-10">
        <FavoriteButton
          :movie-id="movie.id ?? movie.id_filme"
          :movie-title="movie.titulo || movie.title"
        />
      </div>
      <RouterLink
        :to="{ name: 'detalhes', query: { id: movie.id ?? movie.id_filme } }"
        class="flex h-full flex-col text-inherit no-underline"
      >
        <img
          :src="resolveMovieImage(movie.imagem || movie.poster)"
          :alt="movie.titulo || movie.title"
          class="aspect-[2/3] w-full border-b-[3px] border-[#ff0000] object-cover"
        />
        <h2 class="line-clamp-2 flex min-h-14 flex-1 items-center justify-center overflow-hidden px-2 py-3 text-center text-sm font-semibold text-white sm:px-2.5 sm:text-base">
          {{ movie.titulo || movie.title }}
        </h2>
      </RouterLink>
    </article>
  </div>
</template>