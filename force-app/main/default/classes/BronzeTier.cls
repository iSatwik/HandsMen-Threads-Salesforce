public class BronzeTier extends LoyaltyTier {
    public override String getName() { return 'Bronze'; }
    public override Boolean qualifies(Decimal totalPurchases) {
        return safe(totalPurchases) < bronzeBelow;
    }
}
