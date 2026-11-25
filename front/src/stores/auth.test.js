import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import {
  clearAccessToken,
  getAccessTokenExpiration,
  getUsername,
  isAuthenticated,
  saveAccessToken,
} from './auth.js'

function createToken(expiration) {
  return `header.${btoa(JSON.stringify({ exp: expiration }))}.signature`
}

describe('auth store', () => {
  beforeEach(() => {
    vi.useFakeTimers()
    vi.setSystemTime(new Date('2026-11-25T12:00:00Z'))
    localStorage.clear()
  })

  afterEach(() => {
    localStorage.clear()
    vi.useRealTimers()
  })

  it('accepts a valid token and stores the trimmed username', () => {
    const expiration = Math.floor(Date.now() / 1000) + 3600
    saveAccessToken(createToken(expiration), '  thaifila  ')

    expect(isAuthenticated()).toBe(true)
    expect(getAccessTokenExpiration()).toBe(expiration * 1000)
    expect(getUsername()).toBe('thaifila')
  })

  it('clears an expired token', () => {
    saveAccessToken(createToken(Math.floor(Date.now() / 1000) - 1), 'thaifila')

    expect(isAuthenticated()).toBe(false)
    expect(localStorage.getItem('access_token')).toBeNull()
    expect(getUsername()).toBeNull()
  })

  it('rejects invalid authentication data', () => {
    expect(() => saveAccessToken('', 'thaifila')).toThrow()
    expect(() => saveAccessToken('token', '  ')).toThrow()

    localStorage.setItem('access_token', 'invalid')
    expect(getAccessTokenExpiration()).toBeNull()
    expect(localStorage.getItem('access_token')).toBeNull()

    clearAccessToken()
    expect(isAuthenticated()).toBe(false)
  })
})
