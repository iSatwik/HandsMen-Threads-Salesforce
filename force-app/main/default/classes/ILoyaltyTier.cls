/**
 * Contract for a loyalty tier (Strategy pattern).
 * Each tier decides whether a customer's total purchases qualify for it.
 */
public interface ILoyaltyTier {
    String getName();
    Boolean qualifies(Decimal totalPurchases);
}
