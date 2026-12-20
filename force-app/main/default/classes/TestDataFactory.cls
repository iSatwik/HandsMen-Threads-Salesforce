/**
 * Test data factory for HandsMen Threads tests.
 */
@isTest
public class TestDataFactory {

    public static HandsMen_Product__c createProduct(Decimal price, Decimal stock) {
        HandsMen_Product__c p = new HandsMen_Product__c(Name = 'Cotton Formal Shirt', SKU__c = 'HMT-SHRT-01',
                                                        Price__c = price, Stock_Quantity__c = stock);
        insert p;
        insert new Inventory__c(HandsMen_Product__c = p.Id, Stock_Quantity__c = stock, Warehouse__c = 'Hyderabad');
        return p;
    }

    public static List<HandsMen_Customer__c> createCustomers(Integer count) {
        List<HandsMen_Customer__c> customers = new List<HandsMen_Customer__c>();
        for (Integer i = 0; i < count; i++) {
            customers.add(new HandsMen_Customer__c(Name = 'Customer ' + i, FirstName__c = 'Test', LastName__c = 'Customer' + i,
                                                   Email__c = 'customer' + i + '@gmail.com', Total_Purchases__c = 0));
        }
        insert customers;
        return customers;
    }

    public static List<HandsMen_Order__c> buildOrders(Id customerId, Id productId, Integer count, Decimal qty, String status) {
        List<HandsMen_Order__c> orders = new List<HandsMen_Order__c>();
        for (Integer i = 0; i < count; i++) {
            orders.add(new HandsMen_Order__c(HandsMen_Customer__c = customerId, HandsMen_Product__c = productId,
                                             Quantity__c = qty, Status__c = status));
        }
        return orders;
    }

    public static Schema.User createPlatformUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Platform 1' LIMIT 1];
        String unique = String.valueOf(Crypto.getRandomInteger()).replace('-', '');
        Schema.User u = new Schema.User(FirstName = 'Test', LastName = 'Platform',
                          Email = 'tplat@gmail.com', Username = 'tplat' + unique + '@handsmen-test.com',
                          ProfileId = p.Id, TimeZoneSidKey = 'Asia/Kolkata', LocaleSidKey = 'en_IN',
                          EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US');
        u.put('Alias', 'tplat');
        insert u;
        return u;
    }
}
