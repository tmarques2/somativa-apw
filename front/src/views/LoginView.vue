<template>
    <main class="relative flex min-h-screen w-full items-center justify-center overflow-hidden bg-black px-5 py-8">
        <video class="absolute inset-0 h-full w-full object-cover brightness-[.7]" autoplay loop muted playsinline
            aria-hidden="true">
            <source :src="backgroundVideo" type="video/mp4" />
        </video>

        <section
            class="relative z-10 w-full max-w-[450px] rounded-lg bg-black/85 px-7 py-10 text-white shadow-2xl sm:px-16 sm:py-12">
            <div class="mb-8 text-center text-3xl font-black tracking-[0.12em]" aria-label="Mangeflix">
                <span class="text-white">MANGE</span><span class="text-[#e50914]">FLIX</span>
            </div>

            <h1 class="mb-7 text-center text-3xl font-semibold">Fazer Login</h1>

            <form class="flex flex-col gap-5" @submit.prevent="entrar">
                <div class="flex flex-col">
                    <label for="email" class="mb-2 text-sm text-neutral-300">Usuário</label>
                    <input id="email" v-model="username"
                        class="rounded border border-[#555] bg-[#333] px-4 py-3 text-white placeholder:text-neutral-400 focus:border-[#e50914] focus:outline-none focus:ring-2 focus:ring-red-600/30"
                        type="text" placeholder="Digite seu usuário" autocomplete="username" />
                </div>

                <div class="flex flex-col">
                    <label for="senha" class="mb-2 text-sm text-neutral-300">Senha</label>
                    <input id="senha" v-model="senha"
                        class="rounded border border-[#555] bg-[#333] px-4 py-3 text-white placeholder:text-neutral-400 focus:border-[#e50914] focus:outline-none focus:ring-2 focus:ring-red-600/30"
                        type="password" placeholder="Digite sua senha" autocomplete="current-password" />
                </div>

                <p v-if="erro" class="text-sm text-orange-400" role="alert">{{ erro }}</p>

                <button
                    class="mt-3 self-center rounded bg-[#e50914] px-10 py-3 font-bold text-white transition-opacity hover:opacity-80"
                    type="submit">
                    Entrar
                </button>
            </form>

            <p class="mt-7 text-center text-sm text-neutral-400">
                Ainda não tem conta?
                <router-link class="text-red-500 hover:text-red-400" to="/cadastro">Criar uma conta</router-link>
            </p>
        </section>
    </main>
</template>

<script setup>
import { ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import backgroundVideo from '@/assets/videos/background-video.mp4'

import api from '@/services/api'
import { saveAccessToken } from '@/stores/auth'

const router = useRouter()
const route = useRoute()
const username = ref('')
const senha = ref('')
const erro = ref('')

async function entrar() {

    if (!username.value || !senha.value) {
        erro.value = 'Preencha usuário e senha.'
        return
    }

    try {
        const resposta = await api.post('token/', {
            username: username.value,
            password: senha.value,
        })
        saveAccessToken(resposta.data.access)
        erro.value = ''
        const redirect = route.query.redirect
        const destino = typeof redirect === 'string' && redirect.startsWith('/') && !redirect.startsWith('//')
            ? redirect
            : '/'
        router.replace(destino)
    } catch (e) {
        erro.value = e.response?.status === 401
            ? 'Usuário ou senha incorretos.'
            : 'Não foi possível conectar à API. Verifique se o servidor está rodando.'
    }
}
</script>