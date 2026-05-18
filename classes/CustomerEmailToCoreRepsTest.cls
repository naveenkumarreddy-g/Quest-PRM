@isTest public class CustomerEmailToCoreRepsTest {
//Gokulnath K
//For Use Case ID : Q4.1.73 System will send an email notification to all sales reps mentioned on quote line items. Once a quote is converted to an order."
//Additional notification  to all "core" reps upon receiving e-signature from customer
    @isTest static void testgetCoreRepEmailIDs(){

        List<Id> quoteId = new List<Id>();
       // quoteId.add('a4mg00000005MTQ');
		SBQQ__Quote__c qte = createQuote();
        
        quoteId.add(qte.Id);
        quoteId.add(createQuote().Id);
        system.debug('test quote is : '+qte + ' Quote Ids:- '+ quoteId);
        CustomerEmailToCoreReps.getCoreRepEmailIDs(quoteId);
        EmailToCoreReps.getCoreRepEmailIDs(quoteId);
    }
    public static SBQQ__Quote__c createQuote(){
        SBQQ__Quote__c qc = new SBQQ__Quote__c();
        qc.SBQQ__StartDate__c = system.today();
        qc.SBQQ__PriceBook__c = '01s14000000B6uG';
        insert qc;
        return qc;
    }
}