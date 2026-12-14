import { chargeOrder } from "../billing/index";
import { calculateTotalCents } from "./internal/pricing";

export async function placeOrder(orderId: string, unitCents: number, quantity: number): Promise<number> {
  const totalCents = calculateTotalCents(unitCents, quantity);
  await chargeOrder(orderId, totalCents);
  return totalCents;
}
