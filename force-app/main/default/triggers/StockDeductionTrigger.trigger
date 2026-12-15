trigger StockDeductionTrigger on HandsMen_Order__c (after insert, after update) {
    // Stock Deduction: when an order is Confirmed, reduce Inventory__c stock
    OrderTriggerHandler.handleConfirmedOrders(Trigger.new, Trigger.oldMap);
}
