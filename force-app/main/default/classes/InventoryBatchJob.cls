/**
 * HandsMen Threads - Inventory Sync / Scheduled Bulk Order Update
 * Runs every night (scheduled at 12 AM):
 *  1. Restocks inventory that has fallen below 5 units (simulated sync with the external warehouse)
 *  2. Re-syncs each product's Stock_Quantity__c with the total of its Inventory__c records
 *
 * Schedule:  System.schedule('HandsMen Inventory Sync', '0 0 0 * * ?', new InventoryBatchJob());
 */
public with sharing class InventoryBatchJob implements Database.Batchable<SObject>, Schedulable {
    public static final Integer LOW_STOCK = 5;
    public static final Integer RESTOCK_QTY = HandsMenSettings.get().restockQuantity; // from HandsMen_Setting__mdt

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT Id, HandsMen_Product__c, Stock_Quantity__c FROM Inventory__c');
    }

    public void execute(Database.BatchableContext bc, List<Inventory__c> scope) {
        Set<Id> productIds = new Set<Id>();
        for (Inventory__c inv : scope) {
            if (inv.Stock_Quantity__c == null || inv.Stock_Quantity__c < LOW_STOCK) {
                inv.Stock_Quantity__c = (inv.Stock_Quantity__c == null ? 0 : inv.Stock_Quantity__c) + RESTOCK_QTY;
            }
            if (inv.HandsMen_Product__c != null) productIds.add(inv.HandsMen_Product__c);
        }
        update scope;

        if (productIds.isEmpty()) return;
        List<HandsMen_Product__c> prods = new List<HandsMen_Product__c>();
        for (AggregateResult ar : [SELECT HandsMen_Product__c pid, SUM(Stock_Quantity__c) total
                                   FROM Inventory__c WHERE HandsMen_Product__c IN :productIds
                                   GROUP BY HandsMen_Product__c]) {
            prods.add(new HandsMen_Product__c(Id = (Id) ar.get('pid'),
                                              Stock_Quantity__c = (Decimal) ar.get('total')));
        }
        update prods;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('HandsMen inventory sync finished: ' + bc.getJobId());
    }

    // Schedulable entry point
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new InventoryBatchJob(), 200);
    }
}
