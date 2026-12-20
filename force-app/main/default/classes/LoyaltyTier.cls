/**
 * Abstract base for loyalty tiers. Holds the shared threshold logic;
 * subclasses (GoldTier, SilverTier, BronzeTier) only describe their own rule.
 */
public abstract class LoyaltyTier implements ILoyaltyTier {
    protected Decimal goldAbove;
    protected Decimal bronzeBelow;

    public LoyaltyTier() {
        HandsMenSettings s = HandsMenSettings.get();
        this.goldAbove = s.goldAbove;
        this.bronzeBelow = s.bronzeBelow;
    }

    public abstract String getName();
    public abstract Boolean qualifies(Decimal totalPurchases);

    protected Decimal safe(Decimal value) {
        return value == null ? 0 : value;
    }
}
