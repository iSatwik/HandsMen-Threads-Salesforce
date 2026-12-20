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

    /** Flat row returned to the LWC (keeps field names simple for the datatable). */
    public class OrderRow {
        @AuraEnabled public Id id;
        @AuraEnabled public String orderNumber;
        @AuraEnabled public String product;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public Decimal totalAmount;
        @AuraEnabled public String status;
    }

    @AuraEnabled(cacheable=true)
    public static List<OrderRow> getOrders(Id customerId) {
        List<OrderRow> rows = new List<OrderRow>();
        for (HandsMen_Order__c o : [SELECT Id, Name, Status__c, Quantity__c, Total_Amount__c,
                                           HandsMen_Product__r.Name, CreatedDate
                                    FROM HandsMen_Order__c
                                    WHERE HandsMen_Customer__c = :customerId
                                    WITH SECURITY_ENFORCED
                                    ORDER BY CreatedDate DESC]) {
            OrderRow r = new OrderRow();
            r.id = o.Id;
            r.orderNumber = o.Name;
            r.product = o.HandsMen_Product__r.Name;
            r.quantity = o.Quantity__c;
            r.totalAmount = o.Total_Amount__c;
            r.status = o.Status__c;
            rows.add(r);
        }
        return rows;
    }

    /** Customer header for the LWC. */
    public class CustomerInfo {
        @AuraEnabled public String name;
        @AuraEnabled public String loyalty;
        @AuraEnabled public Decimal totalPurchases;
    }

    @AuraEnabled(cacheable=true)
    public static CustomerInfo getCustomerInfo(Id customerId) {
        HandsMen_Customer__c c = [SELECT Name, Loyalty_Status__c, Total_Purchases__c
                                  FROM HandsMen_Customer__c WHERE Id = :customerId WITH SECURITY_ENFORCED];
        CustomerInfo info = new CustomerInfo();
        info.name = c.Name;
        info.loyalty = c.Loyalty_Status__c;
        info.totalPurchases = c.Total_Purchases__c;
        return info;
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
