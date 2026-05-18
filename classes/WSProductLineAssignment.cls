global class WSProductLineAssignment {
    WebService static String AssignLineItems(String LeadId) {
        String message = 'SUCCESS';
        
        List<Deal_Reg_Line_Items__c> ProductLineItems = [Select Id, Run_Assignment__c from Deal_Reg_Line_Items__c Where Lead_Product_group__c =: LeadId];
        
        try{
            //  Iterate product lineitems associated with lead and set territory assignment check field to true
            for(Deal_Reg_Line_Items__c lineitem : ProductLineItems){
                lineitem.Run_Assignment__c= true;
              lineitem.Sales_Owner__c = null;
            }

            //  Update product lin
            update ProductLineItems;
        }catch (Exception ex){
                message = ex?.getMessage();  
        }
        
        return message;
    }
}