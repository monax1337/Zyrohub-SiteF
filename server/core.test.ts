import test from 'node:test';
import assert from 'node:assert/strict';
import {
  NonceCache,
  calculateOrderTotals,
  evaluateKeyAccess,
  generateLicenseKey,
  hashPassword,
  resolveProtectedFile,
  signSessionToken,
  verifyPassword,
  verifySessionToken,
  type LicenseKeyRecord,
} from './core';
import {
  computeAaioSignature,
  computeCryptoBotSignature,
  computeCryptomusSignature,
  getPaymentGatewaysStatus,
  verifyAaioWebhook,
  verifyCryptoBotWebhook,
  verifyCryptomusWebhook,
  verifyPlategaWebhook,
} from './payments';

test('generateLicenseKey produces formatted alphanumeric keys', () => {
  const k1 = generateLicenseKey('ZYRO');
  const k2 = generateLicenseKey('ZYRO');
  assert.match(k1, /^ZYRO-[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}$/);
  assert.notEqual(k1, k2);
});

test('calculateOrderTotals computes server-side USD and RUB prices with promo', () => {
  const usd = calculateOrderTotals([{ productId: 'premium-30d', quantity: 2 }], 'USD', 'ZYRO10');
  assert.equal(usd.ok, true);
  if (usd.ok) {
    assert.equal(usd.subtotal, 19.98);
    assert.equal(usd.discount, 2);
    assert.equal(usd.total, 17.98);
  }

  const rub = calculateOrderTotals([{ productId: 'premium-7d', quantity: 1 }], 'RUB', 'START15');
  assert.equal(rub.ok, true);
  if (rub.ok) {
    assert.equal(rub.subtotal, 459);
    assert.equal(rub.discount, 69);
    assert.equal(rub.total, 390);
  }

  assert.equal(calculateOrderTotals([{ productId: 'fake', quantity: 1 }], 'USD').ok, false);
  assert.equal(calculateOrderTotals([{ productId: 'premium-7d', quantity: 99 }], 'USD').ok, false);
});

test('evaluateKeyAccess handles missing, banned, expired, bind, and HWID mismatch', () => {
  const baseKey: LicenseKeyRecord = {
    id: 'k1',
    key: 'ZYRO-AAAA-BBBB-CCCC',
    tier: 'Premium',
    durationLabel: '30 Days',
    createdAt: '2026-01-01T00:00:00.000Z',
    expiresAt: '2026-02-01T00:00:00.000Z',
    hwid: null,
    hwidBoundAt: null,
    banned: false,
    banReason: null,
    orderId: null,
    note: null,
    lastUsedAt: null,
    activations: 0,
  };
  const now = Date.parse('2026-01-10T00:00:00.000Z');

  assert.equal(evaluateKeyAccess(undefined, 'hwid-1234', now).code, 'KEY_NOT_FOUND');
  assert.equal(evaluateKeyAccess({ ...baseKey, banned: true }, 'hwid-1234', now).code, 'KEY_BANNED');
  assert.equal(
    evaluateKeyAccess({ ...baseKey, expiresAt: '2026-01-05T00:00:00.000Z' }, 'hwid-1234', now).code,
    'KEY_EXPIRED'
  );
  assert.equal(evaluateKeyAccess(baseKey, 'x', now).code, 'HWID_REQUIRED');

  const first = evaluateKeyAccess(baseKey, 'DEVICE-ABC-123', now);
  assert.equal(first.allowed, true);
  assert.equal(first.bindHwid, 'DEVICE-ABC-123');

  const bound = { ...baseKey, hwid: 'DEVICE-ABC-123' };
  assert.equal(evaluateKeyAccess(bound, 'DEVICE-ABC-123', now).allowed, true);
  assert.equal(evaluateKeyAccess(bound, 'OTHER-DEVICE-999', now).code, 'HWID_MISMATCH');
});

test('password hashing uses scrypt and timing-safe verification', () => {
  const { salt, hash } = hashPassword('MyStrongPass!42');
  const cred = { salt, hash, createdAt: new Date().toISOString() };
  assert.equal(verifyPassword('MyStrongPass!42', cred), true);
  assert.equal(verifyPassword('wrong-pass', cred), false);
});

test('HMAC session tokens validate type, expiry, and reject tampering', () => {
  const secret = 'unit-test-secret-value';
  const token = signSessionToken({ typ: 'script', sub: 'key_1', hwid: 'hw-1', tier: 'Premium' }, secret, 60, 1000);

  const ok = verifySessionToken(token, secret, 'script', 1020);
  assert.equal(ok.valid, true);
  if (ok.valid) {
    assert.equal(ok.payload.sub, 'key_1');
    assert.equal(ok.payload.tier, 'Premium');
  }

  assert.equal(verifySessionToken(token, secret, 'admin', 1020).valid, false);
  assert.equal(verifySessionToken(token, secret, 'script', 1061).valid, false);
  assert.equal(verifySessionToken(token + 'x', secret, 'script', 1020).valid, false);
  assert.equal(verifySessionToken(token, 'other-secret', 'script', 1020).valid, false);
});

test('NonceCache rejects duplicate nonces inside TTL window', () => {
  const cache = new NonceCache(10_000, 10);
  assert.equal(cache.consume('nonce-123456', 1000), true);
  assert.equal(cache.consume('nonce-123456', 2000), false);
  assert.equal(cache.consume('nonce-123456', 12_000), true);
});

test('resolveProtectedFile blocks path traversal attempts', () => {
  assert.ok(resolveProtectedFile('/app/private', 'ZyroHub.lua'));
  assert.equal(resolveProtectedFile('/app/private', '../package.json'), null);
  assert.equal(resolveProtectedFile('/app/private', '../../etc/passwd'), null);
});

test('CryptoBot webhook signature verifier enforces authentic HMAC-SHA256', () => {
  const token = '12345:AAABBBCCC';
  const raw = JSON.stringify({
    update_type: 'invoice_paid',
    payload: { invoice_id: 99, status: 'paid', payload: 'ZYR-TEST01' },
  });
  const sig = computeCryptoBotSignature(raw, token);

  const ok = verifyCryptoBotWebhook(raw, sig, token);
  assert.equal(ok.verified, true);
  assert.equal(ok.paid, true);
  assert.equal(ok.orderId, 'ZYR-TEST01');

  assert.equal(verifyCryptoBotWebhook(raw, 'bad-sig', token).verified, false);
  assert.equal(verifyCryptoBotWebhook(raw, sig, '').verified, false);
});

test('Cryptomus webhook signature verifier validates MD5(base64+key)', () => {
  const key = 'cryptomus-test-key';
  const payload = { uuid: 'u-1', order_id: 'ZYR-CM01', status: 'paid' };
  const sign = computeCryptomusSignature(payload, key);

  const ok = verifyCryptomusWebhook({ ...payload, sign }, key);
  assert.equal(ok.verified, true);
  assert.equal(ok.paid, true);
  assert.equal(ok.orderId, 'ZYR-CM01');

  assert.equal(verifyCryptomusWebhook({ ...payload, sign: 'wrong' }, key).verified, false);
  assert.equal(verifyCryptomusWebhook({ ...payload, sign }, undefined).verified, false);
});

test('AAIO webhook signature verifier validates SHA256(merchant:amount:currency:secret2:order)', () => {
  const merchant = 'm-123';
  const secret2 = 'sec2-abc';
  const sign = computeAaioSignature(merchant, '919', 'RUB', secret2, 'ZYR-AA01');
  const ok = verifyAaioWebhook(
    { merchant_id: merchant, amount: '919', currency: 'RUB', order_id: 'ZYR-AA01', status: 'success', sign },
    merchant,
    secret2
  );
  assert.equal(ok.verified, true);
  assert.equal(ok.paid, true);
  assert.equal(ok.orderId, 'ZYR-AA01');

  assert.equal(
    verifyAaioWebhook(
      { merchant_id: merchant, amount: '999', currency: 'RUB', order_id: 'ZYR-AA01', status: 'success', sign },
      merchant,
      secret2
    ).verified,
    false
  );
});

test('Platega webhook verifier enforces X-MerchantId and X-Secret headers', () => {
  const ok = verifyPlategaWebhook(
    { id: 'tx-1', status: 'CONFIRMED', payload: 'ZYR-PL01' },
    'merch-1',
    'secret-1',
    'merch-1',
    'secret-1'
  );
  assert.equal(ok.verified, true);
  assert.equal(ok.paid, true);
  assert.equal(ok.orderId, 'ZYR-PL01');

  assert.equal(
    verifyPlategaWebhook({ id: 'tx-1', status: 'CONFIRMED' }, 'merch-1', 'bad', 'merch-1', 'secret-1').verified,
    false
  );
});

test('getPaymentGatewaysStatus exposes availability without leaking secret values', () => {
  const list = getPaymentGatewaysStatus({
    CRYPTOBOT_API_TOKEN: 'super-secret-value',
  });
  const bot = list.find((g) => g.id === 'cryptobot');
  const aaio = list.find((g) => g.id === 'aaio');
  assert.equal(bot?.configured, true);
  assert.equal(aaio?.configured, false);
  assert.equal(JSON.stringify(list).includes('super-secret-value'), false);
});
