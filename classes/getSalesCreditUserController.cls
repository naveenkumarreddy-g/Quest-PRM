public class getSalesCreditUserController {
    /*
     * Gokulnath K , 08-01-2019
     * ITQTC-2506 Order Notification , O7.22 - Order Completion Notification
     * Test Class Name: getSalesCreditUserControllerTest
     * Referenced in : getSalesCreditUserPSO , getSalesCreditUser
     */
    public Id qLineItemID {get; set;}
    public string getsalesCreditUser(){
//                List<Product_Sales_Credit__c> quoteSRCredit = new List<   Product_Sales_Credit__c>([select Sales_Credit_Team__c,Sales_Credit_User__r.Full_Name__c from  Product_Sales_Credit__c where Quote_Line__c = :qLineItemID]);
        string scNames = '';
            system.debug('Quote Line id is:-  '+ qLineItemID);
            for(Product_Sales_Credit__c psc : [select Sales_Credit_User__r.Full_Name__c from  Product_Sales_Credit__c where Quote_Line__c = :qLineItemID])    
            {
                if(scNames != '')   scNames += ', ';
                if(psc.Sales_Credit_User__r != null && ! scNames.contains(psc.Sales_Credit_User__r.Full_Name__c))
                    scNames +=  psc.Sales_Credit_User__r.Full_Name__c;
            }           
        return scNames;
    }
     public string getcoreSalesCreditUser(){ 
         string scNames = '';
     for(Product_Sales_Credit__c psc : [select Sales_Credit_Team__c,Sales_Credit_User__r.Full_Name__c from  Product_Sales_Credit__c where Quote_Line__c = :qLineItemID AND Sales_Credit_Team__c='Core'])    
            {
                if(scNames != '')   scNames += ', ';
                if(psc.Sales_Credit_User__r != null && ! scNames.contains(psc.Sales_Credit_User__r.Full_Name__c))
                    scNames +=  psc.Sales_Credit_User__r.Full_Name__c;
            }    
            if(scNames != '')   scNames = 'Core : '+scNames;    
     return scNames;
     }
     public string getnonCoreSalesCreditUser(){ 
              string scNames = '';
     for(Product_Sales_Credit__c psc : [select Sales_Credit_Team__c,Sales_Credit_User__r.Full_Name__c from  Product_Sales_Credit__c where Quote_Line__c = :qLineItemID AND Sales_Credit_Team__c='Non-Core'])    
            {
                if(scNames != '')   scNames += ', ';
                if(psc.Sales_Credit_User__r != null && ! scNames.contains(psc.Sales_Credit_User__r.Full_Name__c))
                    scNames +=  psc.Sales_Credit_User__r.Full_Name__c;
            }    
            if(scNames != '')   scNames = 'Non-Core : '+scNames;    
     return scNames;     
     }
}