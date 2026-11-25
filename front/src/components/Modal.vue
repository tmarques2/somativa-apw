<script setup>
const props = defineProps({
  isOpen: {
    type: Boolean,
    default: false,
  },
  title: {
    type: String,
    default: '',
  },
  type: {
    type: String,
    default: 'alert',
    validator: (value) => ['alert', 'confirm'].includes(value),
  },
  confirmText: {
    type: String,
    default: 'OK',
  },
  cancelText: {
    type: String,
    default: 'Cancelar',
  },
  confirmClass: {
    type: String,
    default: 'primary',
    validator: (value) => ['primary', 'danger', 'success'].includes(value),
  },
})

const emit = defineEmits(['close', 'confirm'])

const confirmStyles = {
  primary: 'bg-[#6c757d] text-white',
  danger: 'bg-[#e50914] text-white',
  success: 'bg-[#28a745] text-white',
}
</script>

<template>
  <Teleport to="body">
    <div
      v-if="props.isOpen"
      class="fixed inset-0 z-[2000] flex items-center justify-center bg-black/75 p-4 backdrop-blur-[5px]"
      role="presentation"
      @click.self="emit('close')"
      @keydown.esc.window="emit('close')"
    >
      <section
        class="w-[90%] max-w-[500px] rounded-lg bg-[#1a1a1a] text-white shadow-[0_10px_30px_rgba(0,0,0,0.5)]"
        role="dialog"
        aria-modal="true"
        aria-labelledby="modal-title"
      >
        <header class="flex items-center justify-between border-b border-[#333] p-6">
          <h2 id="modal-title" class="text-2xl font-semibold">{{ props.title }}</h2>
          <button
            class="flex p-0 text-[#aaa] transition hover:text-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
            type="button"
            aria-label="Fechar"
            @click="emit('close')"
          >
            <svg class="size-6" viewBox="0 0 24 24" fill="none" aria-hidden="true">
              <path d="m6 6 12 12M18 6 6 18" stroke="currentColor" stroke-width="2" />
            </svg>
          </button>
        </header>

        <div class="px-6 py-6 text-base leading-relaxed text-[#ccc]">
          <slot />
        </div>

        <footer class="flex justify-end gap-3 border-t border-[#333] px-6 pb-6 pt-4">
          <button
            v-if="props.type === 'confirm'"
            class="rounded-md bg-[#6c757d] px-5 py-2.5 font-semibold text-white transition-opacity hover:opacity-80 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white"
            type="button"
            @click="emit('close')"
          >
            {{ props.cancelText }}
          </button>
          <button
            class="rounded-md px-5 py-2.5 font-semibold transition-opacity hover:opacity-80 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white disabled:cursor-not-allowed disabled:opacity-50"
            :class="confirmStyles[props.confirmClass]"
            type="button"
            @click="emit('confirm')"
          >
            {{ props.confirmText }}
          </button>
        </footer>
      </section>
    </div>
  </Teleport>
</template>