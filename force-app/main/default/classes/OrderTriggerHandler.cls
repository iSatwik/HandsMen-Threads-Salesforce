/**
 * HandsMen Threads - Order trigger logic
 *  - Update Order Total : Total_Amount__c = Quantity__c * product Price__c
 *  - Copies the customer's email onto the order (used by the confirmation email alert)
 *  - Stock Deduction    : when an order becomes Confirmed, reduce Inventory__c / product stock
 *  - Adds confirmed order amounts to the customer's Total_Purchases__c
 */
public with sharing class OrderTriggerHandler {

    // Recursion guard: confirmed orders already processed in this transaction
    @TestVisible private static Set<Id> processedConfirmed = new Set<Id>();

    // SkillWallet "Create Apex Class": quantity rules per order status (called from OrderTrigger)
    public static void validateOrderQuantity(List<HandsMen_Order__c> orderList) {
        for (HandsMen_Order__c order : orderList) {
            if (order.Status__c == 'Confirmed') {
                if (order.Quantity__c == null || order.Quantity__c <= 500) {
                    order.Quantity__c.addError('For Status "Confirmed", Quantity must be more than 500.');
                }
            } else if (order.Status__c == 'Pending') {
                if (order.Quantity__c == null || order.Quantity__c <= 200) {
                    order.Quantity__c.addError('For Status "Pending", Quantity must be more than 200.');
                }
            } else if (order.Status__c == 'Rejection') {
                if (order.Quantity__c == null || order.Quantity__c != 0) {
                    order.Quantity__c.addError('For Status "Rejection", Quantity must be 0.');
                }
            }
        }
        System.debug('All records validated successfully.');
    }

    // BEFORE INSERT / BEFORE UPDATE
    public static void setTotalsAndEmail(List<HandsMen_Order__c> orders) {
        Set<Id> productIds = new Set<Id>();
        Set<Id> customerIds = new Set<Id>();
        for (HandsMen_Order__c o : orders) {
            if (o.HandsMen_Product__c != null) productIds.add(o.HandsMen_Product__c);
            if (o.HandsMen_Customer__c != null) customerIds.add(o.HandsMen_Customer__c);
        }
        Map<Id, HandsMen_Product__c> products = new Map<Id, HandsMen_Product__c>(
            [SELECT Id, Price__c FROM HandsMen_Product__c WHERE Id IN :productIds]);
        Map<Id, HandsMen_Customer__c> customers = new Map<Id, HandsMen_Customer__c>(
            [SELECT Id, Email__c FROM HandsMen_Customer__c WHERE Id IN :customerIds]);

        for (HandsMen_Order__c o : orders) {
            HandsMen_Product__c p = products.get(o.HandsMen_Product__c);
            if (p != null && p.Price__c != null && o.Quantity__c != null) {
                o.Total_Amount__c = o.Quantity__c * p.Price__c;
            }
            HandsMen_Customer__c c = customers.get(o.HandsMen_Customer__c);
            if (c != null) {
                o.Customer_Email__c = c.Email__c;
            }
        }
    }

    // AFTER INSERT / AFTER UPDATE
    public static void handleConfirmedOrders(List<HandsMen_Order__c> orders, Map<Id, HandsMen_Order__c> oldMap) {
        List<HandsMen_Order__c> newlyConfirmed = new List<HandsMen_Order__c>();
        for (HandsMen_Order__c o : orders) {
            Boolean wasConfirmed = oldMap != null && oldMap.get(o.Id).Status__c == 'Confirmed';
            if (o.Status__c == 'Confirmed' && !wasConfirmed && !processedConfirmed.contains(o.Id)) {
                newlyConfirmed.add(o);
                processedConfirmed.add(o.Id);
            }
        }
        if (newlyConfirmed.isEmpty()) return;
        deductStock(newlyConfirmed);
        addToCustomerPurchases(newlyConfirmed);
    }

    private static void deductStock(List<HandsMen_Order__c> orders) {
        Map<Id, Decimal> qtyByProduct = new Map<Id, Decimal>();
        for (HandsMen_Order__c o : orders) {
            if (o.HandsMen_Product__c == null || o.Quantity__c == null) continue;
            Decimal q = qtyByProduct.containsKey(o.HandsMen_Product__c) ? qtyByProduct.get(o.HandsMen_Product__c) : 0;
            qtyByProduct.put(o.HandsMen_Product__c, q + o.Quantity__c);
        }
        if (qtyByProduct.isEmpty()) return;

        // Inventory records: take stock from the fullest warehouse first
        List<Inventory__c> invs = [SELECT Id, HandsMen_Product__c, Stock_Quantity__c FROM Inventory__c
                                   WHERE HandsMen_Product__c IN :qtyByProduct.keySet()
                                   ORDER BY Stock_Quantity__c DESC];
        Map<Id, Decimal> remaining = qtyByProduct.clone();
        List<Inventory__c> invToUpdate = new List<Inventory__c>();
        for (Inventory__c inv : invs) {
            Decimal need = remaining.get(inv.HandsMen_Product__c);
            if (need == null || need <= 0) continue;
            Decimal stock = inv.Stock_Quantity__c == null ? 0 : inv.Stock_Quantity__c;
            Decimal take = Math.min(stock, need);
            inv.Stock_Quantity__c = stock - take;
            remaining.put(inv.HandsMen_Product__c, need - take);
            invToUpdate.add(inv);
        }
        if (!invToUpdate.isEmpty()) update invToUpdate;

        // Keep the product's stock figure in step
        List<HandsMen_Product__c> prods = [SELECT Id, Stock_Quantity__c FROM HandsMen_Product__c
                                           WHERE Id IN :qtyByProduct.keySet()];
        for (HandsMen_Product__c p : prods) {
            Decimal stock = p.Stock_Quantity__c == null ? 0 : p.Stock_Quantity__c;
            p.Stock_Quantity__c = Math.max(0, stock - qtyByProduct.get(p.Id));
        }
        if (!prods.isEmpty()) update prods;
    }

    private static void addToCustomerPurchases(List<HandsMen_Order__c> orders) {
        Map<Id, Decimal> amountByCustomer = new Map<Id, Decimal>();
        for (HandsMen_Order__c o : orders) {
            if (o.HandsMen_Customer__c == null || o.Total_Amount__c == null) continue;
            Decimal a = amountByCustomer.containsKey(o.HandsMen_Customer__c) ? amountByCustomer.get(o.HandsMen_Customer__c) : 0;
            amountByCustomer.put(o.HandsMen_Customer__c, a + o.Total_Amount__c);
        }
        if (amountByCustomer.isEmpty()) return;
        List<HandsMen_Customer__c> custs = [SELECT Id, Total_Purchases__c FROM HandsMen_Customer__c
                                            WHERE Id IN :amountByCustomer.keySet()];
        for (HandsMen_Customer__c c : custs) {
            Decimal t = c.Total_Purchases__c == null ? 0 : c.Total_Purchases__c;
            c.Total_Purchases__c = t + amountByCustomer.get(c.Id);
        }
        update custs; // CustomerTrigger then recalculates the loyalty status
    }
}
