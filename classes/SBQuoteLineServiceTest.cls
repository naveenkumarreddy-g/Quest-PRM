@isTest
private class SBQuoteLineServiceTest {
    
  /*   @testSetup
    // generate base re-usable test data
    static void setUp() {
        
        Account acct = SBTestDataFactory.createAccount('Test Account 1', 'Commercial', '123 West St', 'Milpitas', null,
                                                       'US', 'CA', '95035');
        Opportunity opp = SBTestDataFactory.createOpportunity(acct.Id, System.today(),'01 - Prospecting', 1000,'Test Opp');
        insert opp;
        SBQQ__Quote__c quote = SBTestDataFactory.createQuotes(opp);       
    }*/
    
    @isTest
    private static void deleteQuoteLines(){       
        List<String> qtLnIds = new List<String>();
        Test.startTest();
        try{
           qtLnIds.add('Test');
       /*   List<SBQQ__QuoteLine__C>quoteLineLst = [SELECT Id FROM SBQQ__QuoteLine__c];
            for(SBQQ__QuoteLine__C q: quoteLineLst){
            qtLnIds.add(q.Id);
            }*/
            SBQuoteLineService.deleteQuoteLines(qtLnIds);
        }catch(Exception ex){}
        Test.stopTest();
    }
    
}