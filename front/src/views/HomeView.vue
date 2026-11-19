<template>
  <main>
    <h1>Mangeflix</h1>
    <button @click="sair">Sair</button>
  </main>
</template>

<script setup>
import { useRouter } from 'vue-router'
import { clearAccessToken } from '@/stores/auth'

const router = useRouter()

function sair() {
  clearAccessToken()
  router.replace({ name: 'Login' })
}
</script>