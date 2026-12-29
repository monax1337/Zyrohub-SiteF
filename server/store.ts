import fs from 'node:fs';
import path from 'node:path';
import {
  AdminCredential,
  KeyTier,
  LicenseKeyRecord,
  OrderRecordServer,
  PlanDuration,
  computeExpiryIso,
  generateLicenseKey,
  normalizeKey,
} from './core';

export interface StoreSchema {
  version: number;
  adminCredential: AdminCredential | null;
  keys: LicenseKeyRecord[];
  orders: OrderRecordServer[];
}

const DEFAULT_STATE: StoreSchema = {
  version: 1,
  adminCredential: null,
  keys: [],
  orders: [],
};

export class JsonStore {
  private readonly filePath: string;
  private state: StoreSchema;
  private writeChain: Promise<void> = Promise.resolve();

  constructor(dataDir?: string) {
    const dir = path.resolve(dataDir || process.env.DATA_DIR || path.join(process.cwd(), '.data'));
    this.filePath = path.join(dir, 'zyro_store.json');
    this.state = this.loadSync();
  }

  private loadSync(): StoreSchema {
    try {
      if (!fs.existsSync(this.filePath)) {
        return structuredClone(DEFAULT_STATE);
      }
      const raw = fs.readFileSync(this.filePath, 'utf8');
      const parsed = JSON.parse(raw) as Partial<StoreSchema>;
      return {
        version: 1,
        adminCredential: parsed.adminCredential ?? null,
        keys: Array.isArray(parsed.keys) ? parsed.keys : [],
        orders: Array.isArray(parsed.orders) ? parsed.orders : [],
      };
    } catch {
      return structuredClone(DEFAULT_STATE);
    }
  }

  private persist(): Promise<void> {
    const snapshot = JSON.stringify(this.state, null, 2);
    this.writeChain = this.writeChain
      .then(async () => {
        const dir = path.dirname(this.filePath);
        await fs.promises.mkdir(dir, { recursive: true });
        const tmp = `${this.filePath}.tmp.${process.pid}.${Date.now()}`;
        await fs.promises.writeFile(tmp, snapshot, { encoding: 'utf8', mode: 0o600 });
        await fs.promises.rename(tmp, this.filePath);
      })
      .catch((err) => {
        console.error('[store] failed to persist state:', err);
      });
    return this.writeChain;
  }

  // Admin credential -------------------------------------------------------
  getAdminCredential(): AdminCredential | null {
    return this.state.adminCredential;
  }

  async setAdminCredential(cred: AdminCredential): Promise<void> {
    this.state.adminCredential = cred;
    await this.persist();
  }

  // Keys -------------------------------------------------------------------
  listKeys(): LicenseKeyRecord[] {
    return [...this.state.keys].sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  }

  findKeyByValue(rawKey: string): LicenseKeyRecord | undefined {
    const target = normalizeKey(rawKey);
    return this.state.keys.find((k) => normalizeKey(k.key) === target);
  }

  findKeyById(id: string): LicenseKeyRecord | undefined {
    return this.state.keys.find((k) => k.id === id);
  }

  async createKeys(params: {
    tier: KeyTier;
    duration: PlanDuration;
    count: number;
    note?: string | null;
    orderId?: string | null;
    source?: 'admin' | 'order' | 'free';
    prefix?: string;
  }): Promise<LicenseKeyRecord[]> {
    const created: LicenseKeyRecord[] = [];
    const now = Date.now();
    const { expiresAt, durationLabel } = computeExpiryIso(params.duration, now);
    const derivedSource: 'admin' | 'order' | 'free' =
      params.source ?? (params.orderId ? 'order' : params.tier === 'Free' ? 'free' : 'admin');

    for (let i = 0; i < params.count; i += 1) {
      let keyVal = generateLicenseKey();
      while (this.state.keys.some((k) => k.key === keyVal) || created.some((k) => k.key === keyVal)) {
        keyVal = generateLicenseKey();
      }
      const record: LicenseKeyRecord = {
        id: `key_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 8)}`,
        key: keyVal,
        tier: params.tier,
        durationLabel,
        createdAt: new Date(now).toISOString(),
        expiresAt,
        hwid: null,
        hwidBoundAt: null,
        banned: false,
        banReason: null,
        orderId: params.orderId ?? null,
        note: params.note?.trim() || null,
        source: derivedSource,
        lastUsedAt: null,
        activations: 0,
      };
      this.state.keys.unshift(record);
      created.push(record);
    }

    await this.persist();
    return created;
  }

  async recordKeyActivation(keyId: string, bindHwid?: string): Promise<LicenseKeyRecord | undefined> {
    const rec = this.state.keys.find((k) => k.id === keyId);
    if (!rec) return undefined;
    const nowIso = new Date().toISOString();
    if (bindHwid && !rec.hwid) {
      rec.hwid = bindHwid;
      rec.hwidBoundAt = nowIso;
    }
    rec.lastUsedAt = nowIso;
    rec.activations += 1;
    await this.persist();
    return rec;
  }

  async resetKeyHwid(keyId: string): Promise<LicenseKeyRecord | undefined> {
    const rec = this.state.keys.find((k) => k.id === keyId);
    if (!rec) return undefined;
    rec.hwid = null;
    rec.hwidBoundAt = null;
    await this.persist();
    return rec;
  }

  async setKeyBanned(keyId: string, banned: boolean, reason?: string | null): Promise<LicenseKeyRecord | undefined> {
    const rec = this.state.keys.find((k) => k.id === keyId);
    if (!rec) return undefined;
    rec.banned = banned;
    rec.banReason = banned ? (reason?.trim() || 'Revoked by admin') : null;
    await this.persist();
    return rec;
  }

  async deleteKey(keyId: string): Promise<boolean> {
    const before = this.state.keys.length;
    this.state.keys = this.state.keys.filter((k) => k.id !== keyId);
    if (this.state.keys.length === before) return false;
    await this.persist();
    return true;
  }

  // Orders -----------------------------------------------------------------
  listOrders(): OrderRecordServer[] {
    return [...this.state.orders].sort((a, b) => b.createdAt.localeCompare(a.createdAt));
  }

  findOrderById(id: string): OrderRecordServer | undefined {
    const clean = id.trim().toUpperCase();
    return this.state.orders.find((o) => o.id.toUpperCase() === clean);
  }

  async saveOrder(order: OrderRecordServer): Promise<void> {
    const idx = this.state.orders.findIndex((o) => o.id === order.id);
    if (idx >= 0) {
      this.state.orders[idx] = order;
    } else {
      this.state.orders.unshift(order);
    }
    await this.persist();
  }

  async markOrderPaidAndIssueKeys(orderId: string, externalInvoiceId?: string | null): Promise<{
    alreadyPaid: boolean;
    order: OrderRecordServer | null;
    keys: LicenseKeyRecord[];
  }> {
    const order = this.findOrderById(orderId);
    if (!order) {
      return { alreadyPaid: false, order: null, keys: [] };
    }
    if (order.status === 'paid' && order.issuedKeys.length > 0) {
      return { alreadyPaid: true, order, keys: [] };
    }

    const issuedRecords: LicenseKeyRecord[] = [];
    for (const item of order.items) {
      const created = await this.createKeys({
        tier: item.tier,
        duration: item.duration,
        count: item.quantity,
        orderId: order.id,
        source: 'order',
        note: `Order ${order.id} · ${order.contact}`,
      });
      issuedRecords.push(...created);
    }

    const nowIso = new Date().toISOString();
    order.status = 'paid';
    order.paidAt = nowIso;
    order.updatedAt = nowIso;
    if (externalInvoiceId) order.externalInvoiceId = externalInvoiceId;
    order.issuedKeys = issuedRecords.map((k) => k.key);
    await this.persist();

    return { alreadyPaid: false, order, keys: issuedRecords };
  }
}
