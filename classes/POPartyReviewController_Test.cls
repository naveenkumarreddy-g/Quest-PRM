@isTest(seealldata = false)
public class POPartyReviewController_Test {
    
    private static testmethod void test_POParty(){
        Purchase_Order__c POHead= new Purchase_Order__c();
        POHead.PO_Number__c= '12345';
        POHead.Transaction_Id__c='234';
        POHead.Partner__c= 'Arrow';
        POHead.Status__c='Pending Review';
        POHead.PO_Date__c= system.today();
        Insert POHead; 
        Purchase_Order_Party__c Party= new Purchase_Order_Party__c();
        PO_Matched_Parties_Account__c MatchedAccnt = new PO_Matched_Parties_Account__c();
        PO_Matched_Parties_Contact__c MatchedCont= new PO_Matched_Parties_Contact__c();
        Country__c c1 = new Country__c(Name = 'United States', Global_Geographic_Region__c = 'NAM', Active__c = true, Default_User_Organization__c = '84 - United States');
            insert c1;
        Account Acc = new Account(Name = 'TestAccount', Street__c = 'test street', City__c = 'Plano', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4', Country__c = c1.id, User_Organization__c='84 - United States', Status__c='Approved');
            insert Acc;
        Contact aContact = new Contact();
            aContact.firstName = 'test';
            aContact.lastName = 'test';
            aContact.Email='testtest@test.com';
            aContact.accountId = Acc.Id;
        	insert aContact;
        Party.PO_Party_Type__c='Bill To';
            Party.Account_Name__c='TestAccount';
            Party.Account_Status__c= 'New';
            Party.Address_Line_1__c = 'test Street';
            Party.Zip_Postal_Code__c= '75043';
            Party.City__c = 'Plano';
            Party.Country__c = 'US';
            Party.Contact_First_Name__c = 'test';
            Party.Contact_Last_Name__c = 'test';
            Party.Contact_Email__c = 'testtest@test.com';
            Party.Contact_Status__c = 'New';
            Party.Purchase_Order__c = POHead.Id;
        insert Party;
            MatchedAccnt.Matched_Party_Type__c='Bill To';
            MatchedAccnt.Matched_Account__c= Acc.id;
            MatchedAccnt.Parent_PO_Party__c=Party.Id;
        	MatchedAccnt.PO_Party__c =Party.Id;
            MatchedAccnt.Purchase_Order__c =POHead.Id;
            MatchedAccnt.Select__c= true;
        Insert MatchedAccnt;
            MatchedCont.Matched_Party_Type__c='Bill To';
            MatchedCont.Matched_Contact__c= aContact.Id;
            MatchedCont.Purchase_Order_Party__c = Party.Id;
            MatchedCont.PurchaseOrder__c = POHead.Id;
            MatchedCont.Select__c = true;
        insert MatchedCont;
        test.startTest(); 
       	//Call the page 
        Test.setCurrentPageReference(new PageReference('Page.POPartyReview'));
        ApexPages.currentpage().getParameters().put('id',POHead.Id); 
		Apexpages.StandardController sc = new Apexpages.StandardController(POHead);
       	POPartyReviewController LineCont = new POPartyReviewController(sc);
        LineCont.POPartyId= Party.Id;
        LineCont.MatchedAccntId= Acc.Id;
        LineCont.MatchedContId= aContact.Id;
        LineCont.MatchedAccRec=MatchedAccnt.Id;
        LineCont.MatchedConRec = MatchedCont.Id;
        LineCont.GetMatchedParty();
        LineCont.UpdateRecs();
        LineCont.saveAndReturn();
        LineCont.Cancel();
        LineCont.Previous();

        LineCont.saveSelection();

       test.stopTest();
    }

}