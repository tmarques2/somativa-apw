<script setup>
import { onMounted, onUnmounted, ref } from 'vue'

const banners = [
  { id: 1, imageUrl: 'https://i.pinimg.com/1200x/51/a7/1c/51a71c289b66efbd4bbd4abc96bd23f2.jpg', title: 'Banner 1' },
  { id: 2, imageUrl: 'https://i.pinimg.com/736x/71/e3/d8/71e3d8e53ea730c06b9424341f362bfd.jpg', title: 'Banner 2' },
  { id: 3, imageUrl: 'https://i.pinimg.com/736x/9b/c3/d1/9bc3d1c1cd018be19f265d1bc9ef28e9.jpg', title: 'Banner 3' },
  { id: 4, imageUrl: 'https://i.pinimg.com/736x/3d/c3/d2/3dc3d26d02d666ab5b664c8d039f4b2f.jpg', title: 'Banner 4' },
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
    class="relative mx-auto mb-6 h-[240px] w-full overflow-hidden rounded-2xl bg-[#1a1a1a] sm:mb-[30px] sm:h-[360px] sm:rounded-[24px] md:h-[400px] lg:h-[450px] lg:rounded-[30px]"
    role="region"
    aria-label="Carrossel de filmes"
  >
    <div
      class="flex h-full w-full transition-transform duration-500 ease-in-out"
      :style="{ transform: `translateX(-${currentIndex * 100}%)` }"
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
