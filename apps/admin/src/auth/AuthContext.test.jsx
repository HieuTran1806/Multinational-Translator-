import { render, screen, waitFor } from '@testing-library/react';
import { useEffect } from 'react';
import { afterEach, expect, it, vi } from 'vitest';
import { request } from '../api/client.js';
import { AuthProvider, useAuth } from './AuthContext.jsx';

function Child() {
  useEffect(() => {
    request('/api/v1/admin/pois').catch(() => {});
  }, []);
  return null;
}

afterEach(() => vi.unstubAllGlobals());

it('sends the stored bearer token on requests fired by the first child effect', async () => {
  sessionStorage.setItem(
    'tm_admin_session',
    JSON.stringify({
      accessToken: 'tok-123',
      expiresAt: new Date(Date.now() + 60_000).toISOString(),
      account: { username: 'admin01', role: 'ADMIN' },
    }),
  );
  const fetchMock = vi.fn().mockResolvedValue(
    new Response(JSON.stringify({ items: [], page: 0, size: 20, totalItems: 0, totalPages: 0 }), {
      status: 200,
      headers: { 'Content-Type': 'application/json' },
    }),
  );
  vi.stubGlobal('fetch', fetchMock);

  render(
    <AuthProvider>
      <Child />
    </AuthProvider>,
  );

  await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
  const [, init] = fetchMock.mock.calls[0];
  expect(init.headers.Authorization).toBe('Bearer tok-123');
});

it('allows a valid login even when a legacy client-side deadline has elapsed', async () => {
  const account = { id: 123, username: 'admin01', role: 'ADMIN' };
  const legacyKey = 'tm_admin_password_deadline_123';
  localStorage.setItem(legacyKey, String(Date.now() - 60_000));
  const response = {
    account,
    accessToken: 'tok-valid',
    expiresAt: new Date(Date.now() + 60_000).toISOString(),
  };
  vi.stubGlobal('fetch', vi.fn().mockResolvedValue(
    new Response(JSON.stringify(response), { status: 200 }),
  ));
  function LoginProbe() {
    const { login, isAuthenticated } = useAuth();
    return <button onClick={() => login('admin01', 'test-password').catch(() => {})}>
      {isAuthenticated ? 'Authenticated' : 'Login'}
    </button>;
  }
  try {
    render(<AuthProvider><LoginProbe /></AuthProvider>);
    screen.getByRole('button', { name: 'Login' }).click();
    expect(await screen.findByRole('button', { name: 'Authenticated' })).toBeInTheDocument();
    expect(JSON.parse(sessionStorage.getItem('tm_admin_session')).accessToken).toBe('tok-valid');
  } finally {
    localStorage.removeItem(legacyKey);
  }
});
