/**
 * HandsMen Threads - Loyalty Status Update (same rules as the Loyalty Status Update Flow)
 * Gold   : total purchases > 1000
 * Bronze : total purchases < 500
 * Silver : everything in between
 */
public with sharing class LoyaltyService {
    public static final Decimal GOLD_ABOVE = 1000;
    public static final Decimal BRONZE_BELOW = 500;

    public static String statusFor(Decimal totalPurchases) {
        Decimal t = totalPurchases == null ? 0 : totalPurchases;
        if (t > GOLD_ABOVE) return 'Gold';
        if (t < BRONZE_BELOW) return 'Bronze';
        return 'Silver';
    }

    // BEFORE INSERT / BEFORE UPDATE on HandsMen_Customer__c
    public static void updateLoyaltyStatus(List<HandsMen_Customer__c> customers) {
        for (HandsMen_Customer__c c : customers) {
            c.Loyalty_Status__c = statusFor(c.Total_Purchases__c);
        }
    }
}
