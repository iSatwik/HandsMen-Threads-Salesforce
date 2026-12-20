trigger OrderTrigger on HandsMen_Order__c (before insert, before update) {
    if (!HandsMenSettings.triggersEnabled()) return;   // on/off switch (HandsMen_Setting__mdt)
    if (Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)) {
        OrderTriggerHandler.validateOrderQuantity(Trigger.new);
    }
}
