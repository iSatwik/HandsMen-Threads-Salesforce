trigger OrderTotalTrigger on HandsMen_Order__c (before insert, before update) {
    if (!HandsMenSettings.triggersEnabled()) return;   // on/off switch (HandsMen_Setting__mdt)
    // Update Order Total: Total_Amount__c = Quantity__c x product Price__c (also copies customer email)
    OrderTriggerHandler.setTotalsAndEmail(Trigger.new);
}
