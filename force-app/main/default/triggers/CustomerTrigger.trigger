trigger CustomerTrigger on HandsMen_Customer__c (before insert, before update) {
    if (!HandsMenSettings.triggersEnabled()) return;   // on/off switch (HandsMen_Setting__mdt)
    LoyaltyService.updateLoyaltyStatus(Trigger.new);   // Loyalty Status Update
}
