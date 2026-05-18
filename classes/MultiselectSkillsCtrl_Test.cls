@isTest
public class MultiselectSkillsCtrl_Test {
    
    static testmethod void fetchLookUpValues(){
        Account ac = new Account();
        ac.Name = 'test';
        //ac.Account_Group__c = accGrpId;
        ac.BillingCountry = 'US';
        ac.BillingPostalCode = '1111';
        ac.Zip_Postal_Code__c = '111';
        ac.BillingState = 'CA';
        ac.Assignment_Area_Code__c = '1';
        insert ac;
        Contact con1 = new Contact(LastName='test lastName',FirstName='test firstName',AccountId = ac.id,Email='abhitest@abhitest.com',SSO_ID__c = 'testId',LeadSource='Other');
        insert con1;
        Contact con2= new Contact(LastName='test lastName1',FirstName='test firstName',AccountId = ac.id,Email='abhitest@abhitest.com',SSO_ID__c = 'testId',LeadSource='Other');
        insert con2;
        List<Sobject> lsobj = new List<Sobject>();
        lsobj.add(con2);
        MultiselectSkillsCtrl.fetchLookUpValues('test lastName','Contact',lsobj);
    }
}