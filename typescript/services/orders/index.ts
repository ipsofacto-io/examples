import { chargeOrder } from "../billing/index";
import { recordCharge } from "../billing/internal/ledger";
import { calculateTotalCents } from "./internal/pricing";

export function placeOrder(orderId: string, unitCents: number, quantity: number, formula: string): number {
  const totalCents = calculateTotalCents(unitCents, quantity);
  // Intentional violations for example/typescript-fail:
  // 0001 cross-service internal import (recordCharge),
  // 0002 eval(),
  // 0003 unawaited Promise (chargeOrder).
  const adjusted = Number(eval(formula)) + totalCents;
  recordCharge(orderId, adjusted);
  chargeOrder(orderId, adjusted);
  return adjusted;
}
