@isTest
private class HandsMenThreadsTest {

    @testSetup
    static void setup() {
        TestDataFactory.createProduct(2, 1000);
        TestDataFactory.createCustomers(1);
    }

    private static HandsMen_Product__c product() { return [SELECT Id FROM HandsMen_Product__c LIMIT 1]; }
    private static HandsMen_Customer__c customer() { return [SELECT Id FROM HandsMen_Customer__c LIMIT 1]; }

    // Positive: total calculated, stock deducted, purchases + loyalty updated
    @isTest
    static void confirmedOrderUpdatesTotalsStockAndLoyalty() {
        HandsMen_Order__c o = TestDataFactory.buildOrders(customer().Id, product().Id, 1, 600, 'Pending')[0];
        insert o;
        o = [SELECT Total_Amount__c, Customer_Email__c FROM HandsMen_Order__c WHERE Id = :o.Id];
        System.assertEquals(1200, o.Total_Amount__c, 'Total = 600 x 2');
        System.assertEquals('customer0@gmail.com', o.Customer_Email__c);

        Test.startTest();
        o.Status__c = 'Confirmed';
        update o;
        Test.stopTest();

        System.assertEquals(400, [SELECT Stock_Quantity__c FROM Inventory__c LIMIT 1].Stock_Quantity__c, 'Stock reduced by 600');
        HandsMen_Customer__c c = [SELECT Total_Purchases__c, Loyalty_Status__c FROM HandsMen_Customer__c LIMIT 1];
        System.assertEquals(1200, c.Total_Purchases__c);
        System.assertEquals('Gold', c.Loyalty_Status__c);
    }

    // Negative: quantity rules per status
    @isTest
    static void quantityRulesPerStatus() {
        List<HandsMen_Order__c> orders = new List<HandsMen_Order__c>();
        orders.addAll(TestDataFactory.buildOrders(customer().Id, product().Id, 1, 100, 'Confirmed'));
        orders.addAll(TestDataFactory.buildOrders(customer().Id, product().Id, 1, 50, 'Pending'));
        List<Database.SaveResult> res = Database.insert(orders, false);
        System.assert(!res[0].isSuccess(), 'Confirmed orders need more than 500 units');
        System.assert(res[0].getErrors()[0].getMessage().contains('more than 500'));
        System.assert(!res[1].isSuccess(), 'Pending orders need more than 200 units');
        OrderTriggerHandler.validateOrderQuantity(new List<HandsMen_Order__c>{
            new HandsMen_Order__c(Status__c = 'Rejection', Quantity__c = 0) });
    }

    // Negative: validation rules
    @isTest
    static void validationRulesBlockBadData() {
        Database.SaveResult r = Database.insert(new HandsMen_Customer__c(Name = 'Bad', FirstName__c = 'Bad', LastName__c = 'Email',
                                                                         Email__c = 'bad@yahoo.com'), false);
        System.assert(!r.isSuccess(), 'Only Gmail addresses are allowed');
        Inventory__c inv = [SELECT Id FROM Inventory__c LIMIT 1];
        inv.Stock_Quantity__c = 0;
        System.assert(!Database.update(inv, false).isSuccess(), 'Stock can never be zero or less');
    }

    // Bulk: 200 orders confirmed in one DML statement
    @isTest
    static void bulk200ConfirmedOrders() {
        HandsMen_Product__c p = product();
        Inventory__c inv = [SELECT Id FROM Inventory__c LIMIT 1];
        inv.Stock_Quantity__c = 200000;
        update inv;
        List<HandsMen_Order__c> orders = TestDataFactory.buildOrders(customer().Id, p.Id, 200, 501, 'Confirmed');
        Test.startTest();
        insert orders;
        Test.stopTest();
        System.assertEquals(200, [SELECT COUNT() FROM HandsMen_Order__c WHERE Status__c = 'Confirmed']);
        System.assertEquals(200000 - 200 * 501, [SELECT Stock_Quantity__c FROM Inventory__c LIMIT 1].Stock_Quantity__c);
        System.assertEquals(200 * 501 * 2, [SELECT Total_Purchases__c FROM HandsMen_Customer__c LIMIT 1].Total_Purchases__c);
    }

    // Security: a Platform 1 user (read-only on Customer, no Order access) cannot create orders
    @isTest
    static void platformUserCannotCreateOrders() {
        Schema.User u = (Schema.User) TestDataFactory.getPlatformUser();
        System.runAs(u) {
            System.assertEquals(false, Schema.sObjectType.HandsMen_Order__c.isCreateable(),
                                'Platform 1 profile has no create access on orders');
            System.assertEquals(true, Schema.sObjectType.HandsMen_Customer__c.isAccessible(),
                                'Platform 1 profile can read customers');
        }
    }

    @isTest
    static void loyaltyTiers() {
        System.assertEquals('Bronze', LoyaltyService.statusFor(null));
        System.assertEquals('Silver', LoyaltyService.statusFor(700));
        System.assertEquals('Gold', LoyaltyService.statusFor(1500));
        ILoyaltyTier gold = new GoldTier();
        System.assertEquals('Gold', gold.getName());
        System.assertEquals('Silver', new SilverTier().getName());
        System.assertEquals('Bronze', new BronzeTier().getName());
    }

    @isTest
    static void triggerSwitchOff() {
        HandsMenSettings.forceTriggersOff = true;
        HandsMen_Order__c o = TestDataFactory.buildOrders(customer().Id, product().Id, 1, 10, 'Confirmed')[0];
        o.Total_Amount__c = 20;
        insert o;   // quantity rule skipped because triggers are switched off
        System.assertEquals(1000, [SELECT Stock_Quantity__c FROM Inventory__c LIMIT 1].Stock_Quantity__c);
    }

    @isTest
    static void controllerForLwc() {
        HandsMen_Order__c o = TestDataFactory.buildOrders(customer().Id, product().Id, 1, 600, 'Pending')[0];
        insert o;
        System.assertEquals(1, CustomerOrderController.getCustomers().size());
        System.assertEquals(1, CustomerOrderController.getOrders(customer().Id).size());
        System.assertNotEquals(null, CustomerOrderController.getCustomerInfo(customer().Id).loyalty);
        CustomerOrderController.confirmOrder(o.Id);
        System.assertEquals('Confirmed', [SELECT Status__c FROM HandsMen_Order__c WHERE Id = :o.Id].Status__c);
        try {
            CustomerOrderController.confirmOrder(o.Id);
            System.assert(false, 'Expected an error');
        } catch (AuraHandledException e) {
            System.assert(true);
        }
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
