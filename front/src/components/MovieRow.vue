<script setup>
defineProps({
  title: {
    type: String,
    required: true,
  },
  movies: {
    type: Array,
    required: true,
  },
})
</script>

<template>
  <section class="my-10 px-[2.5%]">
    <h2 class="mb-5 text-center font-sans text-3xl font-bold text-white">
      {{ title }}
    </h2>

    <div class="flex gap-20 overflow-x-auto overflow-y-hidden pb-5 2xl:justify-center">
      <RouterLink
        v-for="movie in movies"
        :key="movie.id"
        :to="{ name: 'detalhes', query: { id: movie.id } }"
        :title="movie.title"
        class="block h-[330px] w-[220px] shrink-0 rounded-xl transition duration-300 hover:scale-105 hover:shadow-[0_10px_20px_rgba(0,0,0,0.5)]"
      >
        <img
          :src="movie.posterUrl"
          :alt="movie.title"
          class="h-full w-full rounded-xl object-cover"
        />
      </RouterLink>
    </div>
  </section>
</template>