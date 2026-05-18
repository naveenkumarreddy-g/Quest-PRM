({
    onOpenChange: function(component, event, helper) { 
        if(component.get("v.isOpen") == true){
        }
    },
	closeModal: function(component, event, helper) { 
        component.set("v.isOpen", false);
        $A.get("e.force:closeQuickAction").fire();
    },
    handleProductChange: function(component, event, helper){
        
    },
    handleSaveClick: function(component, event, helper){
        component.set("v.savedProduct", {
            "id": component.get("v.selectedProduct")
        });
        component.set("v.isOpen", false);
    }
})