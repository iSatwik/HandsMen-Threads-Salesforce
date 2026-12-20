public class SilverTier extends LoyaltyTier {
    public override String getName() { return 'Silver'; }
    public override Boolean qualifies(Decimal totalPurchases) {
        Decimal t = safe(totalPurchases);
        return t >= bronzeBelow && t <= goldAbove;
    }
}
