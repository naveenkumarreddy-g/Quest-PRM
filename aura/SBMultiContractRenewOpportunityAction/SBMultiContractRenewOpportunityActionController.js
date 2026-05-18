/**
 * Created by hmudunuri on 6/30/20.
 */

({
    doInit: function (cmp, event, helper) {
        //helper.getAccessInfo(cmp);
    },
    onCancel : function(cmp, event, helper) {
        // Close the action panel
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },
    onsimpleRecordAttrChange: function(cmp, event, helper) {
        var endCustomerAccount = cmp.get("v.oppRecord.AccountId");
        cmp.set("v.oppAccountId",endCustomerAccount);
        console.log('endCustomerAccount'+endCustomerAccount);
        var ultimateParentAccount = cmp.get("v.oppRecord.Account.InSituCah__Ultimate_Parent__r.InSituCah__Account__c");
        console.log('ultimateParentAccount'+ultimateParentAccount);
        // if InSituCah parent doesnt exist take end customer as the current parent
        if(ultimateParentAccount && ultimateParentAccount !== null && ultimateParentAccount !== undefined ){
            cmp.set("v.accountId",ultimateParentAccount);
        }else{
            cmp.set("v.accountId",endCustomerAccount);
        }

        helper.getAccessInfo(cmp, event, helper);
    }
});