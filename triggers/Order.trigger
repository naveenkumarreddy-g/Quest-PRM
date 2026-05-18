trigger Order on Order (before insert, before update, after insert, after update) {

    if (MaintenanceMode.checkCPQ()) return;

    if (!OrderTriggerHandler.triggerEnabled) 
        return; 

    if (Trigger.IsUpdate && Trigger.isBefore) {

        if (OrderTriggerHandler.runBeforeUpdateOnce()) {
            OrderTriggerHandler.validateOracleOrderType(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.activateOrder(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.setByPassValidationFalse(Trigger.New);
            OrderTriggerHandler.ensureTypePopulated(Trigger.New);            
            OrderTriggerHandler.autoBookOnChange(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.OPOwnerChanged(Trigger.New, Trigger.OldMap);
            
            OrderTriggerHandler.tradeComplianceCheck(Trigger.New, Trigger.OldMap);
        }
        
        OrderTriggerHandler.checkCompliancePassed(Trigger.New, Trigger.OldMap);
        OrderTriggerHandler.orderStatusValidation(Trigger.New, Trigger.OldMap);

    } else if (Trigger.IsUpdate && Trigger.isAfter) {	
        if (OrderTriggerHandler.runAfterUpdateOnce()) {
            OrderTriggerHandler.setOpportunityToBooked(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.createEntitlementsOnUpdate(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.sendNoCreditCardReminders(Trigger.New, Trigger.OldMap); 
            OrderTriggerHandler.updateOrderContractAmendmentStartDate(Trigger.New); 
            SBPriceTierTriggerHandler.overrideUnitPriceOnPriceTiers(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.orderFullfilmentCompleteHandler(Trigger.New, Trigger.OldMap);
        }

        OrderTriggerHandler.cancellation(Trigger.New, Trigger.OldMap);    
        OrderTriggerHandler.sendOrderConfirmationEmailupdate(Trigger.New, Trigger.OldMap);
        

        if (OrderTriggerHandler.runPaymentCallOnce())
            OrderTriggerHandler.sendPaymentUpdateCal(Trigger.New, Trigger.OldMap);
        
        
    } else if (Trigger.IsInsert && Trigger.isBefore) {

        if (OrderTriggerHandler.runBeforeInsertOnce()) {
            OrderTriggerHandler.setByPassValidation(Trigger.New);
            OrderTriggerHandler.populateFieldsFromQuote(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.setOrderStatus(Trigger.New, Trigger.OldMap, true);
            OrderTriggerHandler.checkAndUpdateBillingPaymentMethodAndStatusIfPossible(Trigger.New);          
            OrderTriggerHandler.handleAutoBook(Trigger.new);
        }

    } else if (Trigger.IsInsert && Trigger.isAfter) {

        if (OrderTriggerHandler.runAfterInsertOnce()) {
            OrderTriggerHandler.orderType(Trigger.new);
            OrderTriggerHandler.setOpportunityToClosedWon(Trigger.New);
            OrderTriggerHandler.setOpportunityToBooked(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.updateWebQuoteStatus(Trigger.New);
            OrderTriggerHandler.setOrderStatusAfterInsert(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.updatechilditems(Trigger.New, Trigger.OldMap);
            OrderTriggerHandler.createEntitlements(Trigger.New, Trigger.newMap); 
            OrderTriggerHandler.updateELASubsumedAssets(Trigger.New); 
            OrderTriggerHandler.updateOrderOnProductSalesCred(Trigger.New); 
            OrderTriggerHandler.sendOrderConfirmationEmail(Trigger.New); 
            OrderTriggerHandler.sendNoCreditCardReminders(Trigger.New, Trigger.OldMap); 
            OrderTriggerHandler.tradeComplianceCheck(Trigger.New, Trigger.OldMap);
        }

    }
}