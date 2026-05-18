public class CreateOrderController {
    private final SBQQ__Quote__c quote;
    
    /**
     * Constructor
     */
    public CreateOrderController(ApexPages.StandardController stdController) {
        this.quote = (SBQQ__Quote__c)stdController.getRecord();
    }
    
    public PageReference generateOrder(){
        String quoteId = ApexPages.currentPage().getParameters().get('id');
        quoteId = quoteId == null ? quote.Id : quoteId;
        System.debug('\n quoteId=='+quoteId);

        Order order = new Order();
        String quoteName;
        
        if(quoteId != null) {

            // If feature is enabled
            Boolean isEnabled = FeatureManagement.checkPermission('Create_Order');

            if (isEnabled == false) {
                addError(Label.Order_provisioned_support_team);
                return null;
            }

            List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Status__c, Approved__c, Bill_To_Account__r.Status__c, Ship_To_Account__r.Status__c, End_User_Account__r.Status__c,
                                           End_User_Account__c, End_User_Contact__r.accountid, End_User_Location__r.Account__c, end_user_contact__r.email, end_user_contact__r.phone,
                                           Bill_To_Account__c, Bill_To_Contact__r.accountid, Bill_To_Location__r.Account__c, bill_to_contact__r.email, bill_to_contact__r.phone,
                                           Ship_To_Account__c, Ship_To_Contact__r.accountid, Ship_To_Location__r.Account__c, ship_to_contact__r.email, ship_to_contact__r.phone,
                                           End_User_Contact_Email__c, SBQQ__Ordered__c, SBQQ__Primary__c, SBQQ__LineItemCount__c, TaxCalculated__c, SBQQ__PaymentTerms__c,
                                           end_user_contact__c, bill_to_contact__c, ship_to_contact__c,On_Hold__c
                                           FROM SBQQ__Quote__c WHERE Id =:quoteId LIMIT 1];
            SBQQ__Quote__c quote = (quotes != null && !quotes.isEmpty()) ? quotes[0] : null;

            System.debug(LoggingLevel.DEBUG,'CreateOrderController.generateOrder :: quote =  ' + quote);

            //LDW 4/23/21 CRMEHMT ??? need contact's indirect accounts too for validation, since the contact can now be directly or indirectly associated to the corresponding account
			Set<Id> contactIds = new set<id>();
			for (Sbqq__quote__c q : quotes)
            {
            	if (q.end_user_contact__c != null) contactIds.add(q.end_user_contact__c);
                if (q.bill_to_contact__c != null) contactIds.add(q.bill_to_contact__c);
                if (q.ship_to_contact__c != null) contactIds.add(q.ship_to_contact__c);
            }
            map<id, set<id>> contactToAccountMap = new map<id, set<id>>();
            for (id c : contactIds)
            {
                if (!contacttoAccountMap.containskey(c))
                    contactToAccountMap.put(c, new set<id>());
            }
            for (AccountContactRelation ar : [SELECT AccountId,ContactId,Id,IsDirect FROM AccountContactRelation where contactId in :contactIds])
            {
                if (ar.accountId != null) contactToAccountMap.get(ar.contactId).add(ar.accountId);
                system.debug('*** ldw adding ' + ar.contactId + ' to account ' + ar.accountid);
            }
            //LDW End
           
            Boolean isOMStatus = ((quote.SBQQ__Status__c == '9 - Under OM Review' || quote.SBQQ__Status__c == '10 - Held By OM'))? true : false;
            
            //ITQTC-4905 LDW 10/7/19 can't just look at approval status because we could have bypassed approvals.  Approved__c looks at both the bypass approvals flag and 
            //          approval status.  If either one of those is approved the quote is approved.
            //if (quote.Approval Status__c !='Approved') {
            if (!quote.Approved__c) {
                addError(Label.Order_Creation_Quote_Approved_Status_Require);
                return null;
            } else if (isOMStatus && FeatureManagement.checkPermission('Quote_Hold') == false) {
                addError(Label.Order_Creation_While_Owned_By_OM);
                return null;
            } else if (!isOMStatus && quote.SBQQ__Status__c != '5 - Pending Order Creation') {
                addError(Label.Order_pending_order_creation_status);
                return null;
            
            //LDW q2c2 1020 don't check based on interfaced status since status__c is obsolete now.  Verify that location & contact belong to corresponding account.
            //  there is a lookup filter but there's a limit of "required" filters so some are optional...which works in lightning because optional is broken, it
            //  behaves like required.  But yaseen & jay said to add to validation to ensure it's always in sync.
            //} else if ((quote.Bill_To_Account__r.Status__c !='Approved' && quote.Bill_To_Account__r.Status__c !='Interfaced') || (quote.Ship_To_Account__r.Status__c !='Approved' && quote.Ship_To_Account__r.Status__c !='Interfaced') || (quote.End_User_Account__r.Status__c !='Approved' && quote.End_User_Account__r.Status__c !='Interfaced')) {
            //    addError(Label.OrderCreationAccountValidStatus);
            //    return null;
            } 
            
            else if (quote.End_User_Location__r.Account__c != quote.End_User_Account__c) {
                addError(Label.Order_Location_Match_Account_EU);
                return null;
            } else if (quote.Bill_To_Location__r.Account__c != quote.Bill_To_Account__c) {
                addError(Label.Order_Location_Match_Account_BT);
                return null;
            } else if (quote.Ship_To_Location__r.Account__c != quote.Ship_To_Account__c) {
                addError(Label.Order_Location_Match_Account_ST);
                return null;
                
            //LDW CRMEHMT ??? contacts can now be indirectly related to the corresponding account. If the contact isn't associated to any account (rare) or
            //  if they're not directly / indirectly associated to their corresponding account then throw an error.
            /*}  else if (quote.End_User_Contact__r.accountid != quote.End_User_Account__c) {	
                addError(Label.Order_Contact_Match_Account_EU);
                return null;
            } else if (quote.Bill_To_contact__r.accountid != quote.Bill_To_Account__c) {
                addError(Label.Order_Contact_Match_Account_BT);
                return null;
            } else if (quote.Ship_To_contact__r.accountid != quote.Ship_To_Account__c) {
                addError(Label.Order_Contact_Match_Account_ST);
                return null;
			*/
            } else if (contactToAccountMap != null && contactToAccountMap.containskey(quote.End_User_Contact__c) && 
                       (contactToAccountMap.get(quote.End_User_Contact__c) == null ||
                       		(contactToAccountMap.get(quote.End_User_Contact__c) != null && !contactToAccountMap.get(quote.End_User_Contact__c).contains(quote.end_user_account__c))) 
                       ){
                addError(Label.Order_Contact_Match_Account_EU);
                return null;
            } else if (contactToAccountMap != null && contactToAccountMap.containskey(quote.Bill_to_contact__c) && 
                       (contactToAccountMap.get(quote.Bill_to_contact__c) == null ||
                       		(contactToAccountMap.get(quote.Bill_to_contact__c) != null && !contactToAccountMap.get(quote.Bill_to_contact__c).contains(quote.bill_to_account__c))) 
                       ){
                addError(Label.Order_Contact_Match_Account_BT);
                return null;
            } else if (contactToAccountMap != null && contactToAccountMap.containskey(quote.Ship_To_Contact__c) && 
                       (contactToAccountMap.get(quote.Ship_To_Contact__c) == null ||
                       		(contactToAccountMap.get(quote.Ship_To_Contact__c) != null && !contactToAccountMap.get(quote.Ship_To_Contact__c).contains(quote.ship_to_account__c))) 
                       ){
                addError(Label.Order_Contact_Match_Account_ST);
                return null;
            //LDW end indirect contacts
            
            } else if (quote.end_user_contact__r.email == null || quote.End_User_Contact__r.phone == null) {
                addError(Label.Order_Contact_Phone_Email_EU);
                return null;
            } else if (quote.bill_to_contact__r.email == null || quote.bill_to_Contact__r.phone == null) {
                addError(Label.Order_Contact_Phone_Email_BT);
                return null;
            } else if (quote.ship_to_contact__r.email == null || quote.Ship_To_contact__r.phone == null) {
                addError(Label.Order_Contact_Phone_Email_ST);
                return null;
            //End LDW
            } else if (quote.SBQQ__Ordered__c == true) {
                addError(Label.Order_Already_Created_For_Quote);
                return null;
             } else if (!quote.SBQQ__Primary__c) {
                addError(Label.Order_Quote_Primary);
                return null;
            } else if(quote.SBQQ__LineItemCount__c < 1) {
                addError(Label.Order_quote_must_have_line_items);
                return null;
            } else if(!quote.TaxCalculated__c){
                addError(Label.Order_Tax_Calculation);
                return null;
            } else if(quote.SBQQ__PaymentTerms__c == null || quote.SBQQ__PaymentTerms__c == '') {
                addError(Label.Order_Payment_Terms);
                return null;
            }else if (quote.End_User_Contact_Email__c == '' || quote.End_User_Contact_Email__c == null) {
                addError(Label.End_User_Contact_Email_can_t_be_blank);
                return null;    
            }
			else if (quote.On_Hold__c) {
                //csethi- had to add message like this. Custom label was not showing as required.
                addError('Thank you for submitting your order – it is now in the processing queue.');
                addError('You will be notified once it clears the queue.');
                return null;
            }
            
            //18639 sales credits by acv type - this happens in submit for processing flow.
            /*
            //LDW Q2C2 verify that quote has sales credits for each line
            List<SBQQ__QuoteLine__c> lineList = [select id, count_of_sales_credits__c, Interfacing_To_Oracle__c from sbqq__quoteline__c where sbqq__quote__c = :quoteid];
            boolean validLines = true;
            for (SBQQ__QuoteLine__c ql : linelist)
            {
                if (ql.count_of_sales_credits__c == 0 && ql.Interfacing_To_Oracle__c == true)
                {
                    validLines = false;
                    break;
                }
            }
            if (!validLines)
            {
                addError('Each quote line must have at least 1 Product Sales Credit.');
                return null;
            }
            */
            
            //LDW check if quote calculation is running
            system.debug('*** ldw generateOrder checking calculation job');

            string recId = quoteid + '::QuoteCalculator';
            List<sbqq__recordjob__c> rj = [select SBQQ__JobId__c from sbqq__recordjob__c where SBQQ__RecordId__c = :recId limit 1];
            
            system.debug('*** ldw generateOrder checking calculation job - rj: ' + rj);
            
            if (rj != null && rj.size() > 0)
            {
                List<AsyncApexJob> aj =  [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
                                    FROM AsyncApexJob WHERE Id = :rj[0].SBQQ__JobId__c];
                
                system.debug('*** ldw generateOrder checking calculation job - aj: ' + aj);
                
                if (((aj != null && aj.size() > 0) && (aj[0].status == 'Queued' || aj[0].status == 'Processing')) || test.isRunningTest())
                {
                    system.debug('*** ldw generateOrder checking calculation job 3');
                    addError('Quote is still calculating, please exit and check the "Recalculating..." indicator on the quote.');            
                    return null;
                }
            }

            //end - check if quote calculation is running

            quote.SBQQ__Ordered__c=true;
            try{
                update quote;
            }catch(Exception ex){
                addError('Unable to create order. Exception:'+ex.getMessage());
                return null;
            }
        }

        String redirectURL = '/'+quoteId;
        PageReference orderPage = new PageReference(redirectURL);
        orderPage.setRedirect(true);

        return orderPage;
    }

    public void addError(String err) {
        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, err));
    }

    public pagereference goBack() {
        String quoteId = ApexPages.currentPage().getParameters().get('id');
        Pagereference pg =  new Pagereference('/'+quoteId);
        pg.setRedirect(true);
        return pg;
    }

}