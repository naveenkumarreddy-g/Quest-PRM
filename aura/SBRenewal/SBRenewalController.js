({
    doInit: function(component,event, helper) {
        var contractId = component.get("v.recordId");

        if (contractId != null && contractId !== undefined) {
            console.log('contractId not null');
            helper.fetchQuote(component);
        }
    }
   
});