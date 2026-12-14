import { recordEntry, type LedgerEntry } from "./internal/ledger";

export async function chargeOrder(orderId: string, amountCents: number): Promise<LedgerEntry> {
  return Promise.resolve(recordEntry({ orderId, amountCents }));
}
