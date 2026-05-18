({
    init : function (component) {
        var recordId = component.get("v.recordId");
        var self = this;
        if(recordId!=undefined){
            var flow = component.find("flowId");
            var inputVariables = [
                {
                    name : "recordId",
                    type : "String",
                    value :recordId
                }
            ];
            flow.startFlow("Location_Edit_Override", inputVariables);
        }  
    },
    
handleStatusChange : function (component, event) {
   if(event.getParam("status") === "FINISHED") {
      var outputVariables = event.getParam("outputVariables");
      var outputVar;
      for(var i = 0; i < outputVariables.length; i++) {
         outputVar = outputVariables[i];
         if(outputVar.name === "recordId") {
            var urlEvent = $A.get("e.force:navigateToSObject");
            urlEvent.setParams({
               "recordId": outputVar.value,
               "isredirect": "true"
            });
            urlEvent.fire();
             
$A.get('e.force:refreshView').fire();
             
         }
      }
   }
}
})