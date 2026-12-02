trigger GastoTrigger on Gasto__c (before insert,before update) {
    GastoHandler.validarLimites(Trigger.new);
}