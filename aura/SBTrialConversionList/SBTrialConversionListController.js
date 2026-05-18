({
    doInit: function (component, event, helper) {
        helper.fetchWrapperDetails(component,helper);
    },
    handleEvalConversionDestroyEvent: function(component, event, helper){
        component.set('v.showEvalConversion', false);
    },
    handleEvalConversionNetNewQuoteEvent: function(component, event, helper){
        //var action = component.get('c.handleEvalConversionDestroyEvent');
        //$A.enqueueAction(action);
        var eventParamMessageData = event.getParam("selectedEntitlements");
        component.set("v.selectedEntitlements",eventParamMessageData);
        //helper.navigateToNext(component);

        helper.getProductList(component, event, helper);
    },
    takeAction: function (component, event, helper) {
        helper.takeAction(component, event);
    },
    onNewQuote: function (component, event, helper) {
        var type = "New";
        component.set("v.actionType", type);
        helper.checkForEvals(component);
    },
    handleEvalConversionSearchEvent: function(component, event, helper){
        debugger;
        var searchTerm = event.getParam("searchTerm");
        var wrapObj = component.get("v.btnWrapper");
        wrapObj.searchTerm = searchTerm;
        component.set("v.btnWrapper", wrapObj);
        helper.checkForEvals(component);
    },
    onAddProductDialogChange: function(component, event, helper){
        debugger;
        if(!component.get("v.isOpen") && component.get("v.savedProduct")){
            /*var savedProd = component.get("v.savedProduct");
            var addedProds = component.get("v.addedProducts");
            addedProds.push(savedProd);
            */
            helper.navigateToNext(component);
        }
    }, 
})