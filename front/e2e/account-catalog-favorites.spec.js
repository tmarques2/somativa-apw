import { expect, test } from '@playwright/test'

test('keeps registration within common viewports without vertical scrolling', async ({ page }) => {
  for (const viewport of [
    { width: 390, height: 667 },
    { width: 1024, height: 600 },
    { width: 1280, height: 600 },
    { width: 1280, height: 720 },
  ]) {
    await page.setViewportSize(viewport)
    await page.goto('/cadastro')

    await expect(page.getByRole('heading', { name: 'Crie sua conta' })).toBeVisible()
    const pageSize = await page.evaluate(() => ({
      scrollHeight: document.scrollingElement.scrollHeight,
      clientHeight: document.scrollingElement.clientHeight,
    }))
    expect(pageSize.scrollHeight).toBeLessThanOrEqual(pageSize.clientHeight)
  }
})

test('registers, signs in, loads the catalog, and saves an account favorite', async ({ page }) => {
  const favorites = []
  let nextFavoriteId = 1
  const accessToken = `e30.${Buffer.from(
    JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 }),
  ).toString('base64url')}.signature`
  const fulfillJson = (route, status, json) => route.fulfill({
    status,
    json,
    headers: { 'access-control-allow-origin': '*' },
  })

  await page.route(
    'https://backend-somativa-apw-production.up.railway.app/api/**',
    async (route) => {
    const request = route.request()
    const url = new URL(request.url())
    const path = url.pathname.replace('/api/', '')

    if (request.method() === 'OPTIONS') {
      await route.fulfill({
        status: 204,
        headers: {
          'access-control-allow-origin': '*',
          'access-control-allow-methods': 'GET, POST, DELETE, OPTIONS',
          'access-control-allow-headers': 'Authorization, Content-Type',
        },
        },
      )
    } else if (path === 'usuarios/cadastro/' && request.method() === 'POST') {
      await fulfillJson(route, 201, { id: 2 })
    } else if (path === 'token/' && request.method() === 'POST') {
      await fulfillJson(route, 200, { access: accessToken, refresh: 'refresh-token' })
    } else if (path === 'filmes/' && request.method() === 'GET') {
      await fulfillJson(route, 200, [{
          id: 1,
          titulo: 'Interestelar',
          sinopse: 'Uma equipe parte em busca de um novo lar.',
          ano_lancamento: 2014,
          duracao_minutos: 169,
          avaliacao: '8.7',
          imagem: 'interstelar-poster.jpg',
          genero: [1],
        }])
    } else if (path === 'generos/' && request.method() === 'GET') {
      await fulfillJson(route, 200, [{ id: 1, nome: 'Drama' }])
    } else if (path === 'favoritos/' && request.method() === 'GET') {
      await fulfillJson(route, 200, favorites)
    } else if (path === 'favoritos/' && request.method() === 'POST') {
      const body = request.postDataJSON()
      const favorite = {
        id: nextFavoriteId++,
        filme: body.filme,
        usuario: 2,
        data_favoritado: '2026-01-01T00:00:00Z',
      }
      favorites.push(favorite)
      await fulfillJson(route, 201, favorite)
    } else if (/^favoritos\/\d+\/$/.test(path) && request.method() === 'DELETE') {
      const favoriteId = Number(path.split('/')[1])
      const index = favorites.findIndex((favorite) => favorite.id === favoriteId)
      if (index >= 0) favorites.splice(index, 1)
      await route.fulfill({
        status: 204,
        headers: { 'access-control-allow-origin': '*' },
      })
    } else {
      await fulfillJson(route, 404, { detail: 'Rota não simulada.' })
    }
  })

  await page.goto('/cadastro')
  await page.getByLabel('Usuário').fill('cinefilo')
  await page.getByLabel('Email').fill('cinefilo@example.com')
  await page.getByLabel('Senha').fill('N0va-senha-segura!2026')
  await page.getByRole('button', { name: 'Criar conta' }).click()

  await expect(page).toHaveURL(/\/login$/)
  const passwordInput = page.locator('#senha')
  await expect(passwordInput).toHaveAttribute('type', 'password')
  await page.getByRole('button', { name: 'Mostrar senha' }).click()
  await expect(passwordInput).toHaveAttribute('type', 'text')
  await page.getByRole('button', { name: 'Ocultar senha' }).click()
  await expect(passwordInput).toHaveAttribute('type', 'password')
  await page.getByLabel('Usuário').fill('cinefilo')
  await page.locator('#senha').fill('N0va-senha-segura!2026')
  await page.getByRole('button', { name: 'Entrar' }).click()

  await expect(page).toHaveURL('/')
  const featuredHeading = page.getByRole('heading', { name: 'Destaques' })
  await expect(featuredHeading).toBeVisible()
  const featuredRow = featuredHeading.locator('xpath=following-sibling::div')
  await expect(featuredRow).toHaveCSS('overflow-x', 'auto')
  expect(
    await featuredRow.evaluate((element) =>
      getComputedStyle(element, '::-webkit-scrollbar').display,
    ),
  ).toBe('none')

  await page.goto('/catalogo')
  await expect(page.getByRole('heading', { name: 'Interestelar' })).toBeVisible()
  const movieCard = page.locator('article').filter({
    has: page.getByRole('heading', { name: 'Interestelar' }),
  }).first()
  const cardBounds = await movieCard.boundingBox()
  const posterBounds = await movieCard.locator('img').boundingBox()
  const favoriteBounds = await movieCard.getByRole('button').boundingBox()
  expect(cardBounds).not.toBeNull()
  expect(posterBounds).not.toBeNull()
  expect(favoriteBounds).not.toBeNull()
  expect(Math.abs(posterBounds.y - cardBounds.y)).toBeLessThan(1)
  expect(favoriteBounds.x).toBeGreaterThan(cardBounds.x + cardBounds.width / 2)

  await page.getByRole('button', { name: 'Adicionar Interestelar aos favoritos' }).click()
  await expect(page.getByRole('button', { name: 'Remover Interestelar dos favoritos' })).toBeVisible()

  await page.goto('/favoritos')
  await expect(page.getByRole('heading', { name: 'Seus filmes favoritos' })).toBeVisible()
  await expect(page.getByRole('heading', { name: 'Interestelar' })).toBeVisible()
  await page.getByRole('button', { name: 'Remover Interestelar dos favoritos' }).click()
  await expect(page.getByRole('heading', { name: 'Sua lista ainda está vazia' })).toBeVisible()
})
