({
    init : function(component, event, helper) {
        let recordId = component.get("v.recordId");
        helper.getCloudAttachmentsUrl(component, recordId);
    }
})