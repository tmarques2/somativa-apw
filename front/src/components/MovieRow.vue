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
  <section class="my-8 px-3 sm:my-10 sm:px-[2.5%]">
    <h2 class="mb-5 text-center font-sans text-2xl font-bold text-white sm:text-3xl">
      {{ title }}
    </h2>

    <div class="flex gap-4 overflow-x-auto overflow-y-hidden pb-5 [scrollbar-width:none] [&::-webkit-scrollbar]:hidden sm:gap-8 lg:gap-12 2xl:justify-center">
      <RouterLink
        v-for="movie in movies"
        :key="movie.id"
        :to="{ name: 'detalhes', query: { id: movie.id } }"
        :title="movie.title"
        class="block h-[240px] w-[160px] shrink-0 rounded-xl transition duration-300 hover:shadow-[0_10px_20px_rgba(0,0,0,0.5)] sm:h-[285px] sm:w-[190px] sm:hover:scale-105 lg:h-[330px] lg:w-[220px]"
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