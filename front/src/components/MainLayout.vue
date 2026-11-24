<script setup>
import Footer from '@/components/Footer.vue'
import Navbar from '@/components/Navbar.vue'
</script>

<template>
  <div class="flex min-h-screen flex-col bg-[#0b0a0d]">
    <Navbar />
    <main class="w-full flex-1">
      <RouterView />
    </main>
    <Footer />
  </div>
</template>