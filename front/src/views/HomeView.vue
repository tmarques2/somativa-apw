<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import HeroContent from '@/components/HeroContent.vue'
import LoadingScreen from '@/components/LoadingScreen.vue'
import MovieBackground from '@/components/MovieBackground.vue'
import MovieRow from '@/components/MovieRow.vue'
import { featuredData, movieData } from '@/data/movieData'

const heroMovies = ref([])
const featuredMovies = ref([])
const activeIndex = ref(0)
const isLoading = ref(true)
let loadingTimer
let autoplayTimer

function selectMovie(index) {
  activeIndex.value = index
}

onMounted(() => {
  loadingTimer = window.setTimeout(() => {
    heroMovies.value = movieData
    featuredMovies.value = featuredData
    isLoading.value = false
    autoplayTimer = window.setInterval(() => {
      activeIndex.value = (activeIndex.value + 1) % heroMovies.value.length
    }, 5000)
  }, 500)
})

onUnmounted(() => {
  window.clearTimeout(loadingTimer)
  window.clearInterval(autoplayTimer)
})
</script>

<template>
  <main class="min-h-screen bg-[#0b0a0d] text-white">
    <LoadingScreen v-if="isLoading" />

    <template v-else>
      <section class="relative h-[100svh] min-h-[680px] w-full overflow-hidden sm:min-h-[720px] md:h-screen md:min-h-[600px]">
        <MovieBackground
          :movies="heroMovies"
          :active-index="activeIndex"
        />

        <HeroContent
          :movies="heroMovies"
          :active-index="activeIndex"
          @select="selectMovie"
        />
      </section>

      <MovieRow title="Destaques" :movies="featuredMovies" />
    </template>
  </main>
</template>
