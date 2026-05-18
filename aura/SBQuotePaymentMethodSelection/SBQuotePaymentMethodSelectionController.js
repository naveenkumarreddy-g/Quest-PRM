({
    doInit :  function(component, event, helper) {
        try{
            var myPageRef = component.get("v.pageReference");
            var quoteId = myPageRef.state.c__quoteId;
            component.set('v.quoteId', quoteId);
        }catch(e){}
        helper.getAllCCPaymentMethodsOnFile(component, event, helper);
    },
	cancelButtonClicked : function(component, event, helper) {
        helper.goBack(component, event, helper);
    },
    onConfirmClicked : function(component, event, helper) {
        helper.onPaymentMethodSelected(component, event, helper);
    },
    onCardSelected : function(component, event, helper) {
        var paymentMethodId = event.currentTarget.dataset.id;
        var paymentmethods = component.get("v.paymentMethods");
        var selectedId = component.get("v.selectedId");
        if(selectedId == paymentMethodId){
            component.set("v.selectedId", '');
        }else if(paymentmethods){
            for(var i=0; i<paymentmethods.length; i++){
                if(paymentmethods[i].id == paymentMethodId && paymentmethods[i].active){
                    component.set("v.selectedId", paymentMethodId);
                    break;
                }
            }
        }
    }
})