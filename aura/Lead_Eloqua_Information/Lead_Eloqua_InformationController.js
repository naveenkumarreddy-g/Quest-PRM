({
    handleClick: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Eloqua_Matched_Contact__r.Account.D_B_Domestic_Ultimate_Account2__c")
        });
        navEvt.fire();
    },
    handleClickGlobal: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Eloqua_Matched_Contact__r.Account.D_B_Global_Ultimate_Account2__c")
        });
        navEvt.fire();
    },
    handleClickContact: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Eloqua_Matched_Contact__c")
        });
        navEvt.fire();
    },
    handleClickAccount: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Eloqua_Matched_Contact__r.AccountId")
        });
        navEvt.fire();
    },
    handleClickDomain: function (component, event, helper) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.simpleRecord.Domain_Assignment_Match__c")
        });
        navEvt.fire();
    }
})