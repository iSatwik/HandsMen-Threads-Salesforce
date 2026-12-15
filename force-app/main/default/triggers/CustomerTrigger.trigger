trigger CustomerTrigger on HandsMen_Customer__c (before insert, before update) {
    LoyaltyService.updateLoyaltyStatus(Trigger.new);   // Loyalty Status Update
}
