public class CustomerEmailToCoreReps {
    
   //Test Claass Name: EmailToCoreRepsTest
    //Gokulnath - Q2C - Use Ca se ID : Q4.1.73
    
    public static Messaging.SingleEmailMessage message;
    @InvocableMethod(label='CustomerEmail for Core Reps')
    public static void getCoreRepEmailIDs(List<Id> quoteId){
        string emailid='';
        EmailTemplate  eMT = [select id from EmailTemplate where DeveloperName = 'e_Signature_Notification_to_Reps_Template'];               
    	        system.debug(quoteId);
        Map<Id,SBQQ__Quote__c> quoteSRCredit = new Map<Id,SBQQ__Quote__c>([select id ,OwnerId,SBQQ__PrimaryContact__c, (Select Sales_Credit_User__r.Email from Product_Sales_Credits__r where sales_credit_team__c = 'Core') from  SBQQ__Quote__c where id in :quoteId]);
        
        for(SBQQ__Quote__c q: quoteSRCredit.values()){
            
            for(Product_Sales_Credit__c psc : q.Product_Sales_Credits__r)    
            {
                if(psc.Sales_Credit_User__r != null && ! emailid.contains(psc.Sales_Credit_User__r.Email))
                emailid +=  psc.Sales_Credit_User__r.Email + ',';
            }
            system.debug('Core rep Email IDs are:-   '+emailid);

                 sendEmailnotifications(emailid,q.Id,eMT.Id,q.SBQQ__PrimaryContact__c);
        }
    }

    public static void sendEmailnotifications(String toId,string quoteId, Id templateId,Id contactId){
        system.debug('-GK-'+toId + ','+contactId);
        if(toId != null && toId != '' && contactId != null) {
                String[] toAdd = toId.split(',',0);
                
                Messaging.reserveSingleEmailCapacity(1);
                message = new Messaging.SingleEmailMessage();
                message.setTargetObjectId(contactId);			//Quote's primary contact id - not used (see next parameter)
                message.setTreatTargetObjectAsRecipient(false);	//Don't send to the target
                message.setTemplateId(templateId);				//Email template
                message.setWhatId(quoteId);						//The order ID for merge fields
                
                message.toaddresses = toAdd;
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message });  
        }   
    }
}