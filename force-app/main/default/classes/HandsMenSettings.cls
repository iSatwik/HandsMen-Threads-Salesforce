/**
 * Reads business settings from the HandsMen_Setting__mdt custom metadata type
 * (record "Default") so nothing is hard-coded: loyalty thresholds, restock
 * quantity and the trigger on/off switch.
 */
public with sharing class HandsMenSettings {
    public Decimal goldAbove = 1000;
    public Decimal bronzeBelow = 500;
    public Integer restockQuantity = 50;
    public Boolean triggersEnabled = true;

    private static HandsMenSettings cached;
    @TestVisible private static Boolean forceTriggersOff = false;

    public static HandsMenSettings get() {
        if (cached == null) {
            cached = new HandsMenSettings();
            HandsMen_Setting__mdt rec = HandsMen_Setting__mdt.getInstance('Default');
            if (rec != null) {
                if (rec.Gold_Above__c != null) cached.goldAbove = rec.Gold_Above__c;
                if (rec.Bronze_Below__c != null) cached.bronzeBelow = rec.Bronze_Below__c;
                if (rec.Restock_Quantity__c != null) cached.restockQuantity = rec.Restock_Quantity__c.intValue();
                cached.triggersEnabled = rec.Triggers_Enabled__c;
            }
        }
        return cached;
    }

    public static Boolean triggersEnabled() {
        return !forceTriggersOff && get().triggersEnabled;
    }
}
