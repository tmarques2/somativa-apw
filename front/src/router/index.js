// Importa as funções que criam o roteador e o histórico de navegação do browser.
import { createRouter, createWebHistory } from 'vue-router';

// Cada objeto representa uma URL e o componente que será renderizado nela.
const routes = [
  {
    path: '/',
    name: 'Home',
    component: () => import('@/views/HomeView.vue'),
  },
  {
    path: '/about',
    name: 'About',
    component: () => import('@/views/AboutView.vue'),
  },
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/LoginView.vue'),
  },
  {
    path: '/catalogo',
    name: 'catalogo',
    component: () => import('@/views/CatalogoView.vue'),
  },
  {
    path: '/favoritos',
    name: 'favoritos',
    component: () => import('@/views/FavoriteView.vue'),
  },
  {
    path: '/detalhes',
    name: 'detalhes',
    component: () => import('@/views/MovieDetailsView.vue'),
  }
]

const router = createRouter ({
    history: createWebHistory(),
    routes,
});

// O router é importado pelo main.js e registrado na aplicação.
export default router;