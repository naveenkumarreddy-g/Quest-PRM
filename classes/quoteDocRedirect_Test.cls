@isTest(SEEALLDATA=False)
public class quoteDocRedirect_Test {
       static testMethod void testRedirect(){

          SBQQ__QuoteDocument__c quoteDoc = new SBQQ__QuoteDocument__c();
          pageReference refpage= Page.cpq_SendToAdobeSignRedirect;

          ApexPages.StandardController controller = new ApexPages.StandardController(quoteDoc);
          quoteDocRedirect controller1 = new quoteDocRedirect(controller);
          controller.getRecord();    
          controller1.pageReferenceMethod(); 

    }
 
}