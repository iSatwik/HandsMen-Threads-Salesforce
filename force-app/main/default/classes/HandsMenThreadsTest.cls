@isTest
private class HandsMenThreadsTest {

    @testSetup
    static void setup() {
        HandsMen_Product__c p = new HandsMen_Product__c(Name = 'Cotton Formal Shirt', SKU__c = 'HMT-SHRT-01',
                                                        Price__c = 2, Stock_Quantity__c = 1000);
        insert p;
        insert new Inventory__c(HandsMen_Product__c = p.Id, Stock_Quantity__c = 1000, Warehouse__c = 'Hyderabad');
        insert new HandsMen_Customer__c(Name = 'Arjun Rao', FirstName__c = 'Arjun', LastName__c = 'Rao',
                                        Email__c = 'arjun.rao@gmail.com', Total_Purchases__c = 0);
    }

    @isTest
    static void confirmedOrderUpdatesTotalsStockAndLoyalty() {
        HandsMen_Product__c p = [SELECT Id FROM HandsMen_Product__c LIMIT 1];
        HandsMen_Customer__c c = [SELECT Id FROM HandsMen_Customer__c LIMIT 1];

        HandsMen_Order__c o = new HandsMen_Order__c(HandsMen_Product__c = p.Id, HandsMen_Customer__c = c.Id,
                                                    Quantity__c = 600, Status__c = 'Pending');
        insert o;
        o = [SELECT Total_Amount__c, Customer_Email__c FROM HandsMen_Order__c WHERE Id = :o.Id];
        System.assertEquals(1200, o.Total_Amount__c, 'Total = 600 x 2');
        System.assertEquals('arjun.rao@gmail.com', o.Customer_Email__c);

        Test.startTest();
        o.Status__c = 'Confirmed';
        update o;
        Test.stopTest();

        System.assertEquals(400, [SELECT Stock_Quantity__c FROM Inventory__c LIMIT 1].Stock_Quantity__c, 'Stock reduced by 600');
        c = [SELECT Total_Purchases__c, Loyalty_Status__c FROM HandsMen_Customer__c WHERE Id = :c.Id];
        System.assertEquals(1200, c.Total_Purchases__c);
        System.assertEquals('Gold', c.Loyalty_Status__c);
    }

    @isTest
    static void quantityRulesPerStatus() {
        HandsMen_Product__c p = [SELECT Id FROM HandsMen_Product__c LIMIT 1];
        HandsMen_Customer__c c = [SELECT Id FROM HandsMen_Customer__c LIMIT 1];
        HandsMen_Order__c confirmedTooSmall = new HandsMen_Order__c(HandsMen_Product__c = p.Id, HandsMen_Customer__c = c.Id,
                                                                    Quantity__c = 100, Status__c = 'Confirmed');
        HandsMen_Order__c pendingTooSmall = new HandsMen_Order__c(HandsMen_Product__c = p.Id, HandsMen_Customer__c = c.Id,
                                                                  Quantity__c = 50, Status__c = 'Pending');
        List<Database.SaveResult> res = Database.insert(new List<HandsMen_Order__c>{ confirmedTooSmall, pendingTooSmall }, false);
        System.assert(!res[0].isSuccess(), 'Confirmed orders need more than 500 units');
        System.assert(!res[1].isSuccess(), 'Pending orders need more than 200 units');
        OrderTriggerHandler.validateOrderQuantity(new List<HandsMen_Order__c>{
            new HandsMen_Order__c(Status__c = 'Rejection', Quantity__c = 0) });
    }

    @isTest
    static void loyaltyThresholds() {
        System.assertEquals('Bronze', LoyaltyService.statusFor(null));
        System.assertEquals('Silver', LoyaltyService.statusFor(700));
        System.assertEquals('Gold', LoyaltyService.statusFor(1500));
    }

    @isTest
    static void inventoryBatchRestocksLowStock() {
        Inventory__c inv = [SELECT Id FROM Inventory__c LIMIT 1];
        inv.Stock_Quantity__c = 3;
        update inv;
        Test.startTest();
        Database.executeBatch(new InventoryBatchJob());
        Test.stopTest();
        System.assertEquals(53, [SELECT Stock_Quantity__c FROM Inventory__c WHERE Id = :inv.Id].Stock_Quantity__c);
    }

    @isTest
    static void loyaltyBatchAndSchedulers() {
        Test.startTest();
        Database.executeBatch(new LoyaltyPointsBatch());
        System.schedule('Test Inventory Sync', '0 0 0 * * ?', new InventoryBatchJob());
        System.schedule('Test Loyalty Weekly', '0 0 0 ? * SUN', new LoyaltyPointsBatch());
        Test.stopTest();
        System.assertEquals('Bronze', [SELECT Loyalty_Status__c FROM HandsMen_Customer__c LIMIT 1].Loyalty_Status__c);
    }
}
