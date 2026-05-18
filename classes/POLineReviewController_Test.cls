@isTest(seealldata = false)
public class POLineReviewController_Test {
	
    private static string POID ;
    private static testmethod void test_POLine(){
        List <Purchase_Order_Line__c> POLine1 = new List <Purchase_Order_Line__c>(); 
        Purchase_Order__c POHead= new Purchase_Order__c();
        POHead.PO_Number__c= '12345';
        POHead.Transaction_Id__c='234';
        POHead.Partner__c= 'Arrow';
        POHead.Status__c='Pending Review';
        POHead.PO_Date__c= system.today();
        Insert POHead;
        POID=POHead.Id;   
        Purchase_Order_Line__c POLine= new Purchase_Order_Line__c();
        POLine.Part_Number__c= 'TOD-TOD-PB';
        POLine.Line_Number__c=1;
        POLine.Reject__c= false;
        POLine.Purchase_Order__c=POID;
        POLine1.add(POLine);
       // Insert POLine;
        Purchase_Order_Line__c POLine2= new Purchase_Order_Line__c();
        POLine2.Part_Number__c= 'TOD-TOD-PB';
        POLine2.Line_Number__c=2;
        POLine2.Reject__c= true;
        POLine2.Purchase_Order__c=POID;
        POLine1.add(POLine2);
        Insert POLine1;
       // POID=POHead.Id;  
       test.startTest(); 
       	//Call the page 
        Test.setCurrentPageReference(new PageReference('Page.POLineReview'));
        ApexPages.currentpage().getParameters().put('id',POID); 
        //ApexPages.currentPage().getParameters().put('id', POID);
        Apexpages.StandardController sc = new Apexpages.StandardController(POHead);
       	POLineReviewController LineCont = new POLineReviewController(sc);
        LineCont.saveAndReturn();
        LineCont.Cancel();
       test.stopTest();
         
    }  
    
}