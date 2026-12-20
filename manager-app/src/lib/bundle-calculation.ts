export function rentalCoefficient(days: number) {
  if (days <= 1) return 1;
  if (days === 2) return 1.6;
  if (days === 3) return 2.1;
  return (21 + (days - 3) * 4) / 10;
}

export function bundleQuantity(
  item: {
    baseQuantity: number;
    quantityMode: string;
    stepSize: number | null;
    quantityPerStep: number | null;
    minQuantity: number | null;
    maxQuantity: number | null;
  },
  guests?: number,
) {
  const guestSteps =
    item.quantityMode === "per_guests" && guests !== undefined && item.stepSize
      ? Math.ceil(guests / item.stepSize) * (item.quantityPerStep ?? 0)
      : 0;
  const quantity = Math.min(
    item.maxQuantity ?? Infinity,
    Math.max(item.minQuantity ?? 0, item.baseQuantity + guestSteps),
  );
  return {
    quantity,
    needsReview:
      item.quantityMode !== "fixed" &&
      !(
        item.quantityMode === "per_guests" &&
        guests !== undefined &&
        item.stepSize &&
        item.quantityPerStep !== null
      ),
  };
}
