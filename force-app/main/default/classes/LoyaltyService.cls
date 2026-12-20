/**
 * HandsMen Threads - Loyalty Status Update.
 * Uses the loyalty tier classes (Gold > 1000, Bronze < 500, otherwise Silver;
 * thresholds come from HandsMen_Setting__mdt).
 */
public with sharing class LoyaltyService {

    private static List<ILoyaltyTier> tiers;

    private static List<ILoyaltyTier> getTiers() {
        if (tiers == null) {
            tiers = new List<ILoyaltyTier>{ new GoldTier(), new BronzeTier(), new SilverTier() };
        }
        return tiers;
    }

    public static String statusFor(Decimal totalPurchases) {
        for (ILoyaltyTier tier : getTiers()) {
            if (tier.qualifies(totalPurchases)) return tier.getName();
        }
        return 'Silver';
    }

    // BEFORE INSERT / BEFORE UPDATE on HandsMen_Customer__c
    public static void updateLoyaltyStatus(List<HandsMen_Customer__c> customers) {
        for (HandsMen_Customer__c c : customers) {
            c.Loyalty_Status__c = statusFor(c.Total_Purchases__c);
        }
    }
}
