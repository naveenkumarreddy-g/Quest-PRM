({
    getCloudAttachmentsUrl : function(component, recordId) {
        var action = component.get("c.getProjectCloudAttachment");
        
        action.setParams({projectId : recordId});
        action.setCallback(this, function(result) {
            var url = result.getReturnValue();
            if (url != '') {
                window.open(url,'_blank','width=1000,height=700,resizable=yes,scrollbars=yes');
            }else{
                component.set('v.isQuoteExist', false);
            }
            
            $A.get("e.force:closeQuickAction").fire();
        });
        $A.enqueueAction(action);
    }
})