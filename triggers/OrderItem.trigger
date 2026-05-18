trigger OrderItem on OrderItem (before insert, before update, after insert, after update) {

    if (!OrderItemTriggerHandler.triggerEnabled) 
        return; 

    if (Trigger.isBefore && Trigger.IsInsert) {

        if (OrderItemTriggerHandler.runBeforeInsertOnce()) {
            OrderItemTriggerHandler.assignValuesFromQuoteLine(Trigger.New, Trigger.OldMap);
        }
        SBOrderItemTriggerHandler.resetSegmentDetailsOnOrderItemsBeforeInsert(Trigger.New);
    }
    if (Trigger.isBefore && Trigger.IsUpdate) {

        if (OrderItemTriggerHandler.runBeforeUpdateOnce()) {
            OrderItemTriggerHandler.assignValuesFromQuoteLine(Trigger.New, Trigger.OldMap);
            SBOrderItemTriggerHandler.resetSegmentDetailsOnOrderItems(Trigger.New, Trigger.OldMap);
        }
    }
    if (Trigger.isAfter && Trigger.IsInsert) {
        if (OrderItemTriggerHandler.runAfterInsertOnce()) {
            OrderItemTriggerHandler.setLegalEntity(Trigger.New, Trigger.OldMap);
        }

        OrderItemTriggerHandler.assignOrderType(Trigger.new);
        SBQuoteTriggerHandler.updateSBQQOptionTypeAfterOrderItemCreationForFedGov(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.IsUpdate) {
        if (OrderItemTriggerHandler.runAfterUpdateOnce()) {
            OrderItemTriggerHandler.updateOrderStatusForHardware(Trigger.New, Trigger.OldMap);
        }
    }
}