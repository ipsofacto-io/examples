export interface LedgerEntry {
  orderId: string;
  amountCents: number;
}

const entries: LedgerEntry[] = [];

export function recordEntry(entry: LedgerEntry): LedgerEntry {
  entries.push(entry);
  return entry;
}
