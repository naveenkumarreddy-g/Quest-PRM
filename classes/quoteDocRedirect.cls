public class quoteDocRedirect {
    private final SBQQ__QuoteDocument__c quoteDoc;
    public quoteDocRedirect (ApexPages.StandardController controller)
    {
        this.quoteDoc = (SBQQ__QuoteDocument__c ) controller.getRecord();
    }
    
    public PageReference pageReferenceMethod()
    {
        try{
            String aid = [select SBES__Agreement__c from SBQQ__QuoteDocument__c where id =: quoteDoc.id].SBES__Agreement__c;
            return new PageReference('/' + aid);
            }
        catch(Exception e) {
            string aid = null;
            return new PageReference('/' + aid);
        }
    }

}