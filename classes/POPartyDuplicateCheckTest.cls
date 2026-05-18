@istest(seealldata = false)
public class POPartyDuplicateCheckTest {
    
    @testSetup  static void CreatesetupData() {
        Country__c usa = new Country__C(name = 'United States', active__c = true);
        insert usa;
        Account a = New Account(Name='Test Account', Street__c='56 Sai Arcade', City__c='Aliso', Zip_Postal_Code__c='123456');
        insert a;
        Contact c = New Contact(AccountId=a.id, FirstName='My', LastName='Contact', Email='mycontact@contact.com');
        insert c;

        purchase_order__c po = new purchase_order__c();
        po.PO_Date__c = date.today();
        po.PO_Number__c = '12345abcde';
        po.Estimated_Ship_Date__c = date.today();
        po.Shipping_Method__c = 'bicycle courier';
        po.Comments__c = 'something here';
        po.CurrencyIsoCode = 'USD';
        po.Status__c = 'Under Review';
        po.sub_status__c = 'In Progress';
        po.Transaction_Id__c = '12345';
		po.Partner__c = 'Arrow';
		po.Partner_Account__c = null;
        po.Reseller_Account__c = null;
        po.Price_Book__c = test.getStandardPricebookId();
		insert po;  
                
    }
    private static testmethod void test_PO()
    {
        
        test.startTest();
        Purchase_Order_Party__c PO= new Purchase_Order_Party__c(Account_Name__c='Test Account',
                                                                Address_Line_1__c='56 Sai Arcade', City__c='Aliso', Zip_Postal_Code__c='123456', 
                                                                Contact_First_Name__c='My', Contact_Last_Name__c='Contact', Contact_Email__c='mycontact@contact.com'
                                                               );
        List<Purchase_Order_Party__c> Party=new List<Purchase_Order_Party__c>{PO};
            List<List<sObject>> ret = POPartyDuplicateCheck.POPartyDuplicateCheck(Party);
        system.debug('csethi: return = ' + ret + ret.size());
        
        test.stopTest();
        
        system.assert(ret != null && ret.size() == 1, 'Should have returned 2 match');
    }
    
    private static testmethod void test_PO_partyexists()
    {
        
        test.startTest();
        
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde' limit 1];
        
        Purchase_Order_Party__c poParty = new Purchase_Order_Party__c(Account_Name__c='Test Account',
                                                                Address_Line_1__c='56 Sai Arcade', City__c='Aliso', Zip_Postal_Code__c='123456', 
                                                                Contact_First_Name__c='My', Contact_Last_Name__c='Contact', Contact_Email__c='mycontact@contact.com',
                                                                      purchase_order__c = po.id
                                                               );
        insert poParty ;
        List<Purchase_Order_Party__c> Party=new List<Purchase_Order_Party__c>{poParty};
            
            Account a = [select id from account where name = 'Test Account' limit 1];
        Contact c = [select id from contact where name = 'My Contact' limit 1];
        
        database.insert(new PO_Matched_Parties_Account__c(Matched_Account__c= a.id,
                                                          Match_Percent__c= 100,
                                                          Parent_PO_Party__c= poParty.id,
                                                          PO_Party__c=   poParty.id, purchase_order__c = po.id));
        database.insert(new PO_Matched_Parties_Contact__c(Matched_Contact__c= c.id,
                                                          Match_Percent__c= 100,
                                                          Parent_PO_Party__c= poParty.id,
                                                          Purchase_Order_Party__c=poParty.id, PurchaseOrder__c = po.id));
        
        List<List<sObject>> ret = POPartyDuplicateCheck.POPartyDuplicateCheck(Party);
        system.debug('csethi: return = ' + ret + ret.size());
        
        test.stopTest();
        
        system.assert(ret != null && ret.size() == 1, 'Should have returned 2 match');
    }
    
}