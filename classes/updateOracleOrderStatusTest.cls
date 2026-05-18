@isTest public class updateOracleOrderStatusTest {
    
    private static id quoteLineId = null;
    private static id quoteId = null;
    
    @testSetup static void setup() {
        Q2CTestDataHelper.testSetup();
    }

    private static testmethod void test_orderCreation() {
        
        SBQQ__Quote__c quote= Q2CTestDataHelper.getTestQuotes()[0];
        quoteId = quote.Id;
        SBQQ__QuoteLine__c ql = [SELECT Id FROM SBQQ__QuoteLine__c LIMIT 1];
        quoteLineId = ql.Id;

        System.debug('*** ldw quote id ' + quoteId);
        System.debug('*** ldw quote line id ' + quoteLineId);
    
        List<User> users = [select id, full_name__c from user where profile.name = 'Quest Sales Rep' and isactive = true limit 5];
        System.assert(users.size() == 5, 'We didnt get 5 sales reps');
    
        //Call the page 
        Test.setCurrentPageReference(new PageReference('Page.AddProductSalesCredits'));
        ApexPages.currentpage().getParameters().put('id',quoteLineId);        
     	AddProductSalesCreditsController cont = new AddProductSalesCreditsController();   
        
		cont.doAdd();
        System.assert(cont.objectlist != null && cont.objectlist.size() == 2, 'object list doesnt have 2 rows');
            
        cont.objectlist[1].obj.Sales_Credit_User__c = users[0].id;
        cont.objectlist[1].obj.Sales_Credit_Team__c = 'Core';	//GK
        cont.objectlist[1].obj.Sales_Credit_Split__c = 100.0;
        cont.objectlist[1].obj.Rep_Type__C = 'Account Manager';
        
        cont.doSave();
        
		//Check for errors        
        List<Apexpages.Message> msgs = ApexPages.getMessages();
        System.debug('*** ldw page messages = ' + msgs);
   
        
        //Requery for the sales credits and verify save
        List<Product_Sales_Credit__c> credits = [Select Quote__c, Quote_Line__c, Sales_Credit_User__c, Sales_Credit_Team__c, Sales_Credit_Split__c, Rep_Type__c 
            									From Product_Sales_Credit__c
                                                where quote_line__c = :quotelineId];
        System.debug('-GK- credits: '+credits);
        
        SBQQ__Quote__c qtetoupdate;
        qtetoupdate = [SELECT SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id =: quoteId LIMIT 1];
		qtetoupdate.ApprovalStatus__c = 'Approved';
    
        
        update qtetoupdate;
        qtetoupdate.SBQQ__Ordered__c=true;
        update qtetoupdate;
        
        Test.startTest();
        System.debug('-GK-updated quote: '+ qtetoupdate);

		List<Database.SaveResult> results = EventBus.publish(insertPlatformEvent(qtetoupdate.Id));
        system.debug('GK-inserted platform events'+ results);
        Test.stopTest();
    }    
    
    public static List<Order__e> insertPlatformEvent(Id qteId){
        
        Order ordRec = [Select Id,Status,Siebel_Row_Id__c,Oracle_Order_Number__c from Order where SBQQ__Quote__c =: qteId limit 1];
        ordRec.Status='Open';
        ordRec.Siebel_Row_Id__c='1-11111';
        update ordRec;

        System.debug('GK: updated order record with test siebel ID: '+ordRec);

        List<Order__e> inkEvents = new List<Order__e>();
        DateTime dT = System.now();
		//Date myDate = date.newinstance(dT.year(), dT.month(), dT.day());
		inkEvents.add(new Order__e(SiebelRowId__c='1-11111', Oracle_Order_Number__c='12345678300', 
        Status__c='9-Shipped',Oracle_Invoice_Number__c='12345678300',Ship_Date__c=dT,Oracle_Tracking_Number__c='12345678300'));
        
        return inkEvents;
    }
    
}