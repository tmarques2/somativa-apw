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
  <div class="grid grid-cols-[repeat(auto-fill,minmax(260px,1fr))] gap-[35px] py-5">
    <article
      v-for="movie in movies"
      :key="movie.id ?? movie.id_filme"
      class="relative flex flex-col overflow-hidden rounded-lg bg-[#2c2c2c] transition duration-300 hover:scale-105 hover:shadow-[0_8px_25px_rgba(255,0,0,0.3)]"
    >
      <FavoriteButton
        class="absolute right-3 top-3 z-10"
        :movie-id="movie.id ?? movie.id_filme"
        :movie-title="movie.titulo || movie.title"
      />
      <RouterLink
        :to="{ name: 'detalhes', query: { id: movie.id ?? movie.id_filme } }"
        class="flex h-full flex-col text-inherit no-underline"
      >
        <img
          :src="resolveMovieImage(movie.imagem || movie.poster)"
          :alt="movie.titulo || movie.title"
          class="h-[380px] w-full border-b-[3px] border-[#ff0000] object-cover"
        />
        <h2 class="flex flex-1 items-center justify-center overflow-hidden text-ellipsis whitespace-nowrap px-2.5 py-[15px] text-center text-base font-semibold text-white">
          {{ movie.titulo || movie.title }}
        </h2>
      </RouterLink>
    </article>
  </div>
</template>