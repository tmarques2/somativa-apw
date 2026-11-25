const ACCESS_TOKEN_KEY = 'access_token'
const USERNAME_KEY = 'authenticated_username'

//função pra pegar o token de acesso do localStorage
export function getAccessToken() {
  return localStorage.getItem(ACCESS_TOKEN_KEY)
}

export function getUsername() {
  return localStorage.getItem(USERNAME_KEY)
}

// função pra salvar o token de acesso no localStorage (login)
export function saveAccessToken(token, username) {
  if (typeof token !== 'string' || !token) {
    throw new Error('A resposta de autenticação não contém um token de acesso.')
  }
  if (typeof username !== 'string' || !username.trim()) {
    throw new Error('O nome de usuário da conta autenticada não foi informado.')
  }

  localStorage.setItem(ACCESS_TOKEN_KEY, token)
  localStorage.setItem(USERNAME_KEY, username.trim())
}

// função pra limpar o token de acesso do localStorage (logout)
export function clearAccessToken() {
  localStorage.removeItem(ACCESS_TOKEN_KEY)
  localStorage.removeItem(USERNAME_KEY)
}

export function getAccessTokenExpiration() {
  const token = getAccessToken()
  if (!token) return null

  try {
    const payload = token.split('.')[1]
    if (!payload) throw new Error('Token inválido.')

    const base64 = payload.replace(/-/g, '+').replace(/_/g, '/')
    const decoded = atob(base64.padEnd(Math.ceil(base64.length / 4) * 4, '='))
    const { exp } = JSON.parse(decoded)

    if (typeof exp !== 'number') {
      throw new Error('Token sem data de expiração válida.')
    }

    return exp * 1000
  } catch {
    clearAccessToken()
    return null
  }
}

// função pra verificar se o usuário está autenticado
export function isAuthenticated() {
  const expiresAt = getAccessTokenExpiration()
  if (!expiresAt) return false

  if (expiresAt <= Date.now()) {
    clearAccessToken()
    return false
  }

  return true
}