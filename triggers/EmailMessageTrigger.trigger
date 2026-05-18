trigger EmailMessageTrigger on EmailMessage (before insert) {

    // BKFX-5502 ensure that the e2cp case thread id is present on the email subject so that subsequent replies via
    // the email side pane on the case detail or reply / reply all / forward buttons on the email record pick up
    // the thread id and link correctly to the case, not opening up an additional case. I didn't do this as a flow
    // because I couldn't debug it - you cannot select an email message because it has no "name" field.  Needs to be in
    // before insert.  tried after insert but the email sent doesn't include the thread id.  This cannot ever fail.

    // check to see if trigger should run
    Trigger_Switch__c triggerSwitch = SCP_Utilities.getTriggerSwitchByName('EmailMessage');
    // if we have a trigger switch and it is false, exit
    if(triggerSwitch != null && triggerSwitch.Trigger_Function__c == false) {
        System.debug('EmailMessage Trigger switch: ' + triggerSwitch);
        return;
    }
    
    if (trigger.isbefore & trigger.isinsert)
    {
        EmailMessageTriggerHelper.onBeforeInsert(trigger.new);
    }
}