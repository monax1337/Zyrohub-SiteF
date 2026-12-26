import test from 'node:test';
import assert from 'node:assert/strict';
import {
  DEFAULT_GATEWAYS,
  PRODUCTS,
  buildLoadstring,
  calculateCartTotals,
  formatPrice,
  getGatewaysForCurrency,
  validateContact,
  validatePromoCode,
} from './store';

test('formatPrice formats USD and RUB cleanly', () => {
  assert.equal(formatPrice(4.99, 'USD'), '$4.99');
  assert.equal(formatPrice(19.99, 'USD'), '$19.99');
  assert.equal(formatPrice(-5, 'USD'), '$0.00');
  assert.equal(formatPrice(459, 'RUB'), '459 ₽');
  assert.equal(formatPrice(1839.4, 'RUB'), '1\u00a0839 ₽');
});

test('validatePromoCode accepts valid codes case-insensitively and rejects invalid ones', () => {
  const ok = validatePromoCode(' zyro10 ');
  assert.equal(ok.valid, true);
  assert.equal(ok.promo?.discountPercent, 10);

  const start = validatePromoCode('START15');
  assert.equal(start.valid, true);
  assert.equal(start.promo?.discountPercent, 15);

  assert.equal(validatePromoCode('  ').valid, false);
  assert.equal(validatePromoCode('NOPE').valid, false);
});

test('calculateCartTotals computes USD and RUB totals with promo discount', () => {
  const items = [
    { productId: 'premium-7d', quantity: 1 },
    { productId: 'premium-30d', quantity: 1 },
  ];
  const promo = validatePromoCode('ZYRO10').promo;

  const usd = calculateCartTotals(items, 'USD', promo);
  assert.equal(usd.itemCount, 2);
  assert.equal(usd.subtotal, 14.98);
  assert.equal(usd.discount, 1.5);
  assert.equal(usd.total, 13.48);

  const rub = calculateCartTotals(items, 'RUB', promo);
  assert.equal(rub.subtotal, 1378);
  assert.equal(rub.discount, 138);
  assert.equal(rub.total, 1240);
});

test('catalog contains 7 Days ($4.99), 30 Days ($9.99), and Lifetime ($19.99)', () => {
  assert.equal(PRODUCTS.length, 3);
  assert.equal(PRODUCTS[0].priceUsd, 4.99);
  assert.equal(PRODUCTS[1].priceUsd, 9.99);
  assert.equal(PRODUCTS[2].priceUsd, 19.99);
});

test('getGatewaysForCurrency filters RUB and USD payment gateways properly', () => {
  const rub = getGatewaysForCurrency('RUB', DEFAULT_GATEWAYS);
  const usd = getGatewaysForCurrency('USD', DEFAULT_GATEWAYS);
  assert.ok(rub.some((g) => g.id === 'aaio'));
  assert.ok(rub.some((g) => g.id === 'platega'));
  assert.ok(rub.some((g) => g.id === 'cryptobot'));
  assert.ok(usd.some((g) => g.id === 'cryptobot'));
  assert.ok(usd.some((g) => g.id === 'cryptomus'));
  assert.equal(usd.some((g) => g.id === 'platega'), false);
});

test('validateContact accepts email, @telegram, and Discord usernames', () => {
  assert.equal(validateContact('buyer@example.com').valid, true);
  assert.equal(validateContact('@zyro_buyer').valid, true);
  assert.equal(validateContact('zyro.user').valid, true);
  assert.equal(validateContact('').valid, false);
  assert.equal(validateContact('a!').valid, false);
});

test('buildLoadstring formats clean Roblox HttpGet loader', () => {
  assert.equal(
    buildLoadstring('https://example.com/Exec'),
    'loadstring(game:HttpGet("https://example.com/Exec"))()'
  );
});
