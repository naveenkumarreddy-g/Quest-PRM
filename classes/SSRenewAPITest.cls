@isTest
public class SSRenewAPITest {
    @isTest
    static void testmodel(){
         List<Trigger_Switch__c> triggerSwitch = new List<Trigger_Switch__c>{
            
                new Trigger_Switch__c (Name = 'Contract', Trigger_Function__c = false)
               
        };
        insert triggerSwitch;
         Account acc = new Account(Name = 'Test', City__c = 'Aliso Viejo', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4');
        insert acc; 
        Contract contract = SBTestDataFactory.createContract(null,acc.Id,null,'Draft',12,System.today(),
                    System.today().addMonths(12),null,Test.getStandardPricebookId());
         
         
            insert contract;
        SSRenewAPIModels.RequestModel request = new SSRenewAPIModels.RequestModel();
        
        request.contractId = contract.id;        
        
         Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/api/v1/renew';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(request));
        RestContext.request = req;
        RestContext.response = res;
        
        
        try{
           SSRenewAPI.renew();
        }
        catch(Exception ex){}
        Test.stopTest();
    }

}