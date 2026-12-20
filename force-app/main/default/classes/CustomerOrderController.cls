/**
 * Apex controller for the customerOrderSummary Lightning Web Component.
 * Model: HandsMen_Order__c / HandsMen_Customer__c records.
 */
public with sharing class CustomerOrderController {

    @AuraEnabled(cacheable=true)
    public static List<HandsMen_Customer__c> getCustomers() {
        return [SELECT Id, Name, Loyalty_Status__c, Total_Purchases__c
                FROM HandsMen_Customer__c
                WITH SECURITY_ENFORCED
                ORDER BY Name LIMIT 200];
    }

    @AuraEnabled(cacheable=true)
    public static List<HandsMen_Order__c> getOrders(Id customerId) {
        return [SELECT Id, Name, Status__c, Quantity__c, Total_Amount__c,
                       HandsMen_Product__r.Name, CreatedDate
                FROM HandsMen_Order__c
                WHERE HandsMen_Customer__c = :customerId
                WITH SECURITY_ENFORCED
                ORDER BY CreatedDate DESC];
    }

    @AuraEnabled
    public static void confirmOrder(Id orderId) {
        HandsMen_Order__c o = [SELECT Id, Status__c FROM HandsMen_Order__c WHERE Id = :orderId WITH SECURITY_ENFORCED];
        if (o.Status__c == 'Confirmed') {
            throw new AuraHandledException('This order is already confirmed.');
        }
        o.Status__c = 'Confirmed';
        try {
            update o;
        } catch (DmlException e) {
            throw new AuraHandledException(e.getDmlMessage(0));
        }
    }
}
