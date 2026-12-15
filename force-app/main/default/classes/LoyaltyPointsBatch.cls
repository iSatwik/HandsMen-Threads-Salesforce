/**
 * HandsMen Threads - Loyalty Points Calculation
 * Runs weekly (every Sunday 12 AM): recalculates each customer's Total_Purchases__c
 * from their Confirmed orders and refreshes the loyalty status.
 *
 * Schedule:  System.schedule('HandsMen Loyalty Points Weekly', '0 0 0 ? * SUN', new LoyaltyPointsBatch());
 */
public with sharing class LoyaltyPointsBatch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id, Total_Purchases__c FROM HandsMen_Customer__c');
    }

    public void execute(Database.BatchableContext bc, List<HandsMen_Customer__c> scope) {
        Map<Id, Decimal> totals = new Map<Id, Decimal>();
        for (AggregateResult ar : [SELECT HandsMen_Customer__c cid, SUM(Total_Amount__c) total
                                   FROM HandsMen_Order__c
                                   WHERE Status__c = 'Confirmed' AND HandsMen_Customer__c IN :scope
                                   GROUP BY HandsMen_Customer__c]) {
            totals.put((Id) ar.get('cid'), (Decimal) ar.get('total'));
        }
        for (HandsMen_Customer__c c : scope) {
            c.Total_Purchases__c = totals.containsKey(c.Id) ? totals.get(c.Id) : 0;
            c.Loyalty_Status__c = LoyaltyService.statusFor(c.Total_Purchases__c);
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('HandsMen loyalty points batch finished: ' + bc.getJobId());
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new LoyaltyPointsBatch(), 200);
    }
}
