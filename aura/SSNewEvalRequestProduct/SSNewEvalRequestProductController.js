({
    onOpenChange: function(component, event, helper) { 
        if(component.get("v.isOpen") == true){
           /*
           component.set("v.productsList", [{
                "label": "OGM-QOD-SAAS-TRIAL",
                "value": "OGM-QOD-SAAS-TRIAL"
            }])
            */
        }
    },
	closeModal: function(component, event, helper) { 
        component.set("v.isOpen", false);
    },
    handleProductChange: function(component, event, helper){
        
    },
    handleSaveClick: function(component, event, helper){
        component.set("v.savedProduct", {
            "sku": component.get("v.selectedProduct"),
            "quantity": component.get("v.quantity")
        });
        component.set("v.selectedProduct", "");
        component.set("v.quantity", undefined);
        component.set("v.isOpen", false);
    }
})