<script setup>
import { onMounted, onUnmounted, ref } from 'vue'
import batmanBanner from '@/assets/images/banner-batman.jpg'
import malevolaBanner from '@/assets/images/banner_malevola.jpg'
import matrixBanner from '@/assets/images/matrix.jpg'

const banners = [
  { id: 1, imageUrl: batmanBanner, title: 'Batman: O Cavaleiro das Trevas' },
  { id: 2, imageUrl: malevolaBanner, title: 'Malévola' },
  { id: 3, imageUrl: matrixBanner, title: 'The Matrix' },
]

const currentIndex = ref(0)
let autoplayTimer

function goToNext() {
  currentIndex.value = (currentIndex.value + 1) % banners.length
}

function goToPrev() {
  currentIndex.value = (currentIndex.value - 1 + banners.length) % banners.length
}

function goToSlide(index) {
  currentIndex.value = index
}

onMounted(() => {
  autoplayTimer = window.setInterval(goToNext, 5000)
})

onUnmounted(() => {
  window.clearInterval(autoplayTimer)
})
</script>

<template>
  <section
    class="relative mx-auto mb-[30px] h-[450px] w-full overflow-hidden rounded-[30px] bg-[#1a1a1a] max-sm:h-[280px] max-sm:rounded-2xl"
    role="region"
    aria-label="Carrossel de filmes"
  >
    <div
      class="flex h-full w-full transition-transform duration-500 ease-in-out"
      :class="{
        '-translate-x-full': currentIndex === 1,
        '-translate-x-[200%]': currentIndex === 2,
      }"
    >
      <div
        v-for="banner in banners"
        :key="banner.id"
        class="relative h-full min-w-full"
      >
        <img
          :src="banner.imageUrl"
          :alt="banner.title"
          class="h-full w-full object-cover object-center brightness-[0.7]"
        />
      </div>
    </div>

    <button
      class="absolute left-[15px] top-1/2 z-10 flex size-11 -translate-y-1/2 items-center justify-center rounded-full border-0 bg-black/30 p-2 text-[2rem] text-white transition-colors hover:bg-black/60 focus-visible:outline-2 focus-visible:outline-offset-[3px] focus-visible:outline-[#e50914]"
      type="button"
      aria-label="Slide anterior"
      @click="goToPrev"
    >
      &#10094;
    </button>

    <button
      class="absolute right-[15px] top-1/2 z-10 flex size-11 -translate-y-1/2 items-center justify-center rounded-full border-0 bg-black/30 p-2 text-[2rem] text-white transition-colors hover:bg-black/60 focus-visible:outline-2 focus-visible:outline-offset-[3px] focus-visible:outline-[#e50914]"
      type="button"
      aria-label="Próximo slide"
      @click="goToNext"
    >
      &#10095;
    </button>

    <div
      class="absolute bottom-[15px] left-1/2 z-10 flex -translate-x-1/2 gap-[10px]"
      aria-label="Escolher slide"
    >
      <button
        v-for="(banner, index) in banners"
        :key="banner.id"
        class="size-[10px] shrink-0 rounded-full border-0 bg-white/50 p-0 transition-colors focus-visible:outline-2 focus-visible:outline-offset-[3px] focus-visible:outline-[#e50914]"
        :class="{ 'bg-[#e50914]': currentIndex === index }"
        type="button"
        :aria-label="`Ir para ${banner.title}`"
        :aria-current="currentIndex === index ? 'true' : undefined"
        @click="goToSlide(index)"
      />
    </div>
  </section>
</template>
