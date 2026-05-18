({
    handleClick: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Contact__r.Account.D_B_Domestic_Ultimate_Account__c")
        });
        navEvt.fire();
    },
    handleClickGlobal: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Contact__r.Account.D_B_Global_Ultimate_Account__c")
        });
        navEvt.fire();
    }
})