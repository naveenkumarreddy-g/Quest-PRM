public class EmailToCoreReps {
    //Test Claass Name: EmailToCoreRepsTest
    //Gokulnath - Q2C - Use Ca se ID : Q4.1.73
    
    public static Messaging.SingleEmailMessage message;
    
    @InvocableMethod(label='Email for Core Reps')
    public static void getCoreRepEmailIDs(List<Id> quoteId){
        string emailid='';
        Set<Id> SalesReps = new Set<Id>();
        EmailTemplate  eMT = [select id from EmailTemplate where DeveloperName = 'Order_Creation_VF_eMail_Notification'];  
        
     //   List<Product_Sales_Credit__c> lstSCU = [Select Sales_Credit_User__r.Email from Product_Sales_Credit__c where Quote__c  IN: quoteId AND sales_credit_team__c = 'Core'];
    	
        Map<Id,SBQQ__Quote__c> quoteSRCredit = new Map<Id,SBQQ__Quote__c>([select id , (Select Sales_Credit_User__c, Sales_Credit_User__r.Email from Product_Sales_Credits__r where sales_credit_team__c = 'Core') from  SBQQ__Quote__c where id in :quoteId]);
        
        for(SBQQ__Quote__c q: quoteSRCredit.values()){
            system.debug('-GK- quote :'+ q +' SC: '+ q.Product_Sales_Credits__r);
            for(Product_Sales_Credit__c psc : q.Product_Sales_Credits__r)    
            {
                if(psc.Sales_Credit_User__r != null && ! emailid.contains(psc.Sales_Credit_User__r.Email))
                	emailid +=  psc.Sales_Credit_User__r.Email + ',';
                SalesReps.add(psc.Sales_Credit_User__c);
            }
            system.debug('Core rep Email IDs are:-   '+emailid);

                 sendEmailnotifications(emailid,q.Id,eMT.Id,SalesReps);
        }
    }

    public static void sendEmailnotifications(String toId,string quoteId, Id templateId, Set<Id> SRep){
        
        
        List<Order> ord = [select id, SBQQ__Quote__r.SBQQ__PrimaryContact__c  from order where SBQQ__Quote__c  =: quoteId limit 1];
     //   system.debug('order object values are '+ord);
        if(ord.size() > 0){
                Id  orderId = ord[0].Id;   
             //   String[] toAdd = toId.split(',',0);
                
             //   Id contactId = ord[0].SBQQ__Quote__r.SBQQ__PrimaryContact__c;
           				//     Id orgEmId = Id.valueOf('00e30000001HX7V');
            for(Id sr : SRep)     {
                Messaging.reserveSingleEmailCapacity(1);
                message = new Messaging.SingleEmailMessage();
                message.setTargetObjectId(sr);			
             //   message.setTreatTargetObjectAsRecipient(false);	
                message.setTemplateId(templateId);				//Email template
                message.setWhatId(orderId);						//The order ID for merge fields
            			 //   message.setOrgWideEmailAddressId(orgEmId);		//The "from"
                message.saveAsActivity = false;
             		 //  message.toaddresses = toAdd;
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message });  
            //    system.debug('-GK-'+'Mail -'+message);
            }
        }   
    }
}