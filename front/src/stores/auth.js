const ACCESS_TOKEN_KEY = 'access_token'

//função pra pegar o token de acesso do localStorage
export function getAccessToken() {
  return localStorage.getItem(ACCESS_TOKEN_KEY)
}

// função pra salvar o token de acesso no localStorage (login)
export function saveAccessToken(token) {
  if (typeof token !== 'string' || !token) {
    throw new Error('A resposta de autenticação não contém um token de acesso.')
  }

  localStorage.setItem(ACCESS_TOKEN_KEY, token)
}

// função pra limpar o token de acesso do localStorage (logout)
export function clearAccessToken() {
  localStorage.removeItem(ACCESS_TOKEN_KEY)
}

// função pra verificar se o usuário está autenticado
export function isAuthenticated() {
  const token = getAccessToken()
  if (!token) return false

  try {
    const payload = token.split('.')[1]
    if (!payload) throw new Error('Token inválido.')

    const base64 = payload.replace(/-/g, '+').replace(/_/g, '/')
    const decoded = atob(base64.padEnd(Math.ceil(base64.length / 4) * 4, '='))
    const { exp } = JSON.parse(decoded)

    if (typeof exp !== 'number' || exp * 1000 <= Date.now()) {
      clearAccessToken()
      return false
    }

    return true
  } catch {
    clearAccessToken()
    return false
  }
}