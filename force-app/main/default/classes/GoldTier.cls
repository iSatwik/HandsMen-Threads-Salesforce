public class GoldTier extends LoyaltyTier {
    public override String getName() { return 'Gold'; }
    public override Boolean qualifies(Decimal totalPurchases) {
        return safe(totalPurchases) > goldAbove;
    }
}
