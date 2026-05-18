/***************************************************************************************************************
Name : UpdateChildHierarchyStatus_Test 
Created By : CSETHI
Created Date : 19 th January, 2018
Description : Test class for UpdateChildHierarchyStatus which is called from trigger on hierarchy status update.
Coverage: 86%
***************************************************************************************************************/
@isTest(seealldata = true)
private class UpdateChildHierarchyStatus_Test {
    @isTest Static void UpadteHierarchyChildStatus()
    {
        
        List<Id> Acc=createAccounts();
        RecursiveTriggerHandler.isFirstTime = false;
        UpdateChildHierarchyStatus.UpdateAccountHierarchyStatus( Acc);
        if(Acc!= null)
        {
           // Acc.Hierarchy_Status__c='Approved';
           // update(Acc);
            for(Account child : ([Select id, hierarchy_status__C, Parent.hierarchy_status__c, (select id, parentid, Name from childaccounts) from account where ParentId in :Acc]))
            {
                system.assertEquals(child.Hierarchy_Status__c, child.Parent.Hierarchy_Status__c);
            }
        }
    }
    @isTest(seealldata = true)
    private static List<Id> createAccounts(){
        list<Id> ReturnAccounts= new list<Id>();
    RecordType rTypePartner = [Select id, Name from RecordType Where Name='Default Account Record Type'];
    Country__c sCountry = [Select id, Name From country__c Where Name = 'India' Limit 1];
    Account ac = new Account();
    ac.Name = 'Test For Hierarchy_Approved';
    ac.Phone = '5555555555';
    ac.CurrencyIsoCode = 'USD';
    ac.Street__c = '56 Sai Arcade';
    ac.City__c = 'Bangalore';
    ac.Country__c = sCountry.Id;//'a0k30000001Ga9M';//sCountry.Id;
    ac.Zip_Postal_Code__c = '560103';
    ac.RecordTypeId = rTypePartner.Id;
    ac.Hierarchy_Status__c ='Approved';
    insert ac;
    ReturnAccounts.add(ac.Id);
    list<Account> ChildAccounts= new list<Account>{
        New Account (Name = 'Test For Hierarchy child_Approved1', Phone = '5555555555',CurrencyIsoCode = 'USD',Street__c = '56 Sai Arcade3', City__c = 'Bangalore', Country__c = sCountry.Id, Zip_Postal_Code__c = '560103', RecordTypeId = rTypePartner.Id, ParentId=ac.Id, Hierarchy_Status__c='Needs Approval')
        };
     insert(ChildAccounts);
     Account ChildAccounts1=New Account (Name = 'Test For Hierarchy child_Approved2', Phone = '5555555555',CurrencyIsoCode = 'USD',Street__c = '56 Sai Arcade2', City__c = 'Bangalore', Country__c = sCountry.Id, Zip_Postal_Code__c = '560103', RecordTypeId = rTypePartner.Id, ParentId=ac.Id, Hierarchy_Status__c='Needs Approval');
     insert(ChildAccounts1);           
     Account ChildAccounts2= new Account(Name = 'Test For Hierarchy Grand child_Approved3', Phone = '5555555555',CurrencyIsoCode = 'USD',Street__c = '56 Sai Arcade2', City__c = 'Bangalore', Country__c = sCountry.Id, Zip_Postal_Code__c = '560103', RecordTypeId = rTypePartner.Id, ParentId=ChildAccounts1.Id, Hierarchy_Status__c='Needs Approval');   
     insert(ChildAccounts2)	;
    Account ac2 = new Account();
    ac2.Name = 'Test For Hierarchy-N Approval';
    ac2.Phone = '5555555555';
    ac2.CurrencyIsoCode = 'USD';
    ac2.Street__c = '56 Sai Arcade';
    ac2.City__c = 'Bangalore';
    ac2.Country__c = sCountry.Id;//'a0k30000001Ga9M';//sCountry.Id;
    ac2.Zip_Postal_Code__c = '560103';
    ac2.RecordTypeId = rTypePartner.Id;
    ac2.Hierarchy_Status__c ='Needs Approval';
    insert ac2;
    ReturnAccounts.add(ac2.Id);
        Account Child1 = new Account(Name = 'Test For Hierarchy child_N Approval1', Phone = '5555555555',CurrencyIsoCode = 'USD',Street__c = '56 Sai Arcade2', City__c = 'Bangalore', Country__c = sCountry.Id, Zip_Postal_Code__c = '560103', RecordTypeId = rTypePartner.Id, ParentId=ac2.Id, Hierarchy_Status__c='Approved');
        insert(Child1);
        Account Child2 = new Account(Name = 'Test For Hierarchy G child_N Approval2', Phone = '5555555555',CurrencyIsoCode = 'USD',Street__c = '56 Sai Arcade2', City__c = 'Bangalore', Country__c = sCountry.Id, Zip_Postal_Code__c = '560103', RecordTypeId = rTypePartner.Id, ParentId=Child1.Id, Hierarchy_Status__c='Approved');
     	insert(Child2);
        return ReturnAccounts; 
    
    }
}