<script setup>
import logoImage from '@/assets/images/logo.png'
</script>

<template>
  <div class="fixed inset-0 z-[9999] flex h-screen w-screen flex-col items-center justify-center bg-[#0b0a0d]">
    <img
      :src="logoImage"
      alt="Mangeflix"
      class="h-20 w-auto animate-pulse"
    />
    <span class="mt-5 text-base font-medium tracking-[1px] text-[#aaa]">
      Carregando...
    </span>
  </div>
</template>