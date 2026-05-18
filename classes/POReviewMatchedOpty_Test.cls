@isTest(seealldata = false)
public class POReviewMatchedOpty_Test {

    private static testmethod void test_POOpptyMatch(){
    	List <Purchase_Order_Line__c> POLine1 = new List <Purchase_Order_Line__c>(); 
        Purchase_Order__c POHead= new Purchase_Order__c();
        POHead.PO_Number__c= '12345';
        POHead.Transaction_Id__c='234';
        POHead.Partner__c= 'Arrow';
        POHead.Status__c='Pending Review';
        POHead.PO_Date__c= system.today();
        Insert POHead; 
        Country__c c1 = new Country__c(Name = 'United States', Global_Geographic_Region__c = 'NAM', Active__c = true, Default_User_Organization__c = '84 - United States');
            insert c1;
        Account Acc = new Account(Name = 'TestAccount', Street__c = 'test street', City__c = 'Plano', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4', Country__c = c1.id, User_Organization__c='84 - United States', Status__c='Approved');
            insert Acc;
        Opportunity Opty = new Opportunity(Name = 'TestOpp', Competitor_Status__c='No Competition',StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = Acc.id);
        insert Opty;
        PO_Matched_Oppotunities__c POOpty=  new PO_Matched_Oppotunities__c();
        POOpty.Purchase_Order__c= POHead.Id;
        POOpty.Matched_Opportunity__c=Opty.Id;
        POOpty.Select__c= true;
        insert POOpty;
        test.startTest(); 
       	//Call the page 
        Test.setCurrentPageReference(new PageReference('Page.POOpptyMatch'));
        ApexPages.currentpage().getParameters().put('id',POHead.Id); 
		Apexpages.StandardController sc = new Apexpages.StandardController(POHead);
       	POReviewMatchedOpty Oppty = new POReviewMatchedOpty(sc);
        Oppty.OptyId= Opty.Id;
        Oppty.MatchId= POOpty.id;
        Oppty.saveAndContinueOpty();
        Oppty.Previous();
        Oppty.Cancel();
 }
}