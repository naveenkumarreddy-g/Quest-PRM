@isTest(SeeAllData=true)
public class AddressLookup_Controller_Test{
    static testMethod void testaddresslookup(){
      
     Country__C c1=new Country__c(Name='India',Active__c=true);
    insert c1;
     Account a=new Account(Name='Dell Software Inc',City__c='Plano',street__c='bobcat',Dell_Affinity_Id__c='1939181592',Phone='235-345-4564',Zip_Postal_Code__c='750 434',Country__c=c1.id);
     insert a;
    Lead lead = new Lead();
        lead.FirstName = 'Test FName';
        lead.LastName = 'Test LName';
        lead.company='test company';
        lead.street__c='';
         lead.City__c='';
         lead.Country__c='a0k30000001Ga7nAAC';
         lead.State__c='a0y30000000qeyWAAQ';
         lead.Zip_Postal_Code__c='75878-4577';
        lead.street='Polaris';
        lead.state='CA';
        lead.city='Aliso Viejo';
        lead.country='USA';
        lead.postalcode='34356';
     insert lead;
  
    PageReference pageRef = Page.CustomerAddressLookup;
    Test.setCurrentPage(pageRef);
        Test.StartTest();
                
                ApexPages.currentPage().getParameters().put('affid',a.Dell_Affinity_Id__c);
                ApexPages.currentPage().getParameters().put('id',lead.id);
                AddressLookup_Controller controller=new AddressLookup_Controller();
                controller.forAddId=a.id;
                controller.dis=true;
                 ApexPages.currentPage().getParameters().put('id',lead.id);
                controller.getAddressResults();  
               ApexPages.currentPage().getParameters().put('Affitype','customer');
                controller.UpdateAddress();
                 ApexPages.currentPage().getParameters().put('Affitype','partner');
                controller.UpdateAddress();
         Test.StopTest();
  }
          
    }