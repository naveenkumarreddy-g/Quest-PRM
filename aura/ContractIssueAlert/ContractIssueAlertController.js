({
    handleRecordUpdated: function(component, event, helper) {
        var eventParams = event.getParams();
        if(eventParams.changeType === "ERROR") {
            // there’s an error while loading, saving, or deleting the record
            console.log('error: ' + component.get('v.recordError'));
        }
    }

})