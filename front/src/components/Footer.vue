<script setup>
import logoImage from '@/assets/images/logo.png'
</script>

<template>
  <footer class="mt-[50px] border-t border-[#222] bg-[#0b0a0d] px-6 py-10 text-[#888] sm:px-10">
    <div class="mx-auto max-w-[1400px]">
      <div class="flex flex-wrap justify-between gap-10 max-md:flex-col max-md:items-center max-md:text-center">
        <div class="flex flex-wrap gap-10 max-md:flex-col max-md:items-center">
          <nav class="flex min-w-[150px] flex-col gap-[14px] max-md:items-center" aria-label="Links do rodapé">
            <h2 class="mb-2.5 border-b border-white/10 pb-1 text-base font-semibold text-[#eee]">Links:</h2>
            <RouterLink class="text-sm text-[#aaa] transition hover:text-white hover:underline" :to="{ name: 'Home' }">
              Início
            </RouterLink>
            <RouterLink class="text-sm text-[#aaa] transition hover:text-white hover:underline" :to="{ name: 'About' }">
              Sobre Nós
            </RouterLink>
            <RouterLink class="text-sm text-[#aaa] transition hover:text-white hover:underline" :to="{ name: 'catalogo' }">
              Catálogo
            </RouterLink>
          </nav>

          <div class="flex min-w-[150px] flex-col gap-[14px] max-md:items-center">
            <h2 class="mb-2.5 border-b border-white/10 pb-1 text-base font-semibold text-[#eee]">Siga-nos:</h2>
            <a class="flex items-center gap-2 text-sm text-[#aaa] transition hover:text-white hover:underline" href="#" @click.prevent>
              <svg class="size-5" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                <rect x="3" y="3" width="18" height="18" rx="5" stroke="currentColor" stroke-width="2" />
                <circle cx="12" cy="12" r="4" stroke="currentColor" stroke-width="2" />
                <circle cx="18" cy="6" r="1" fill="currentColor" />
              </svg>
              Instagram
            </a>
            <a class="flex items-center gap-2 text-sm text-[#aaa] transition hover:text-white hover:underline" href="#" @click.prevent>
              <svg class="size-5" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                <path d="M5 3a2 2 0 1 0 0 4 2 2 0 0 0 0-4ZM3.5 9h3v12h-3zM10 9h2.9v1.6h.1A3.2 3.2 0 0 1 16 8.8c3.1 0 3.7 2 3.7 4.7V21h-3v-6.7c0-1.6 0-3.6-2.2-3.6s-2.5 1.7-2.5 3.5V21h-3z" />
              </svg>
              LinkedIn
            </a>
            <a class="flex items-center gap-2 text-sm text-[#aaa] transition hover:text-white hover:underline" href="#" @click.prevent>
              <svg class="size-5" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                <path d="M12 .8a11.2 11.2 0 0 0-3.54 21.83c.56.1.76-.24.76-.54v-2.1c-3.1.68-3.76-1.32-3.76-1.32-.5-1.3-1.24-1.65-1.24-1.65-1.02-.7.08-.69.08-.69 1.13.08 1.73 1.16 1.73 1.16 1 1.72 2.63 1.22 3.27.93.1-.73.39-1.22.71-1.5-2.47-.28-5.07-1.24-5.07-5.52 0-1.22.44-2.21 1.16-2.99-.12-.29-.5-1.42.11-2.96 0 0 .95-.3 3.08 1.14a10.7 10.7 0 0 1 5.61 0c2.14-1.44 3.08-1.14 3.08-1.14.61 1.54.23 2.67.11 2.96.72.78 1.16 1.77 1.16 2.99 0 4.29-2.6 5.23-5.08 5.51.4.35.76 1.03.76 2.08v3.08c0 .3.2.65.77.54A11.2 11.2 0 0 0 12 .8Z" />
              </svg>
              GitHub
            </a>
          </div>
        </div>

        <RouterLink :to="{ name: 'Home' }" aria-label="Voltar ao início" class="shrink-0">
          <img
            :src="logoImage"
            alt="Mangeflix"
            class="h-[50px] w-auto object-contain transition-opacity hover:opacity-80"
          />
        </RouterLink>
      </div>

      <div class="my-[30px] h-px w-full bg-[#222]" />
      <p class="text-center text-xs text-[#666]">© 2025 THAIFLIX, Todos os direitos reservados.</p>
    </div>
  </footer>
</template>