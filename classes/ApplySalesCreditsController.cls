public class ApplySalesCreditsController {
    
    public List<Product_Sales_Credit__c> salesCredits { get; set; }
    public List<QuoteLine> quoteLines { get; set; }
    public SBQQ__QuoteLine__c sourceLine { get; set; }
    public ID quoteLineId = null;
    public id quoteID = null;
    
    public ApplySalesCreditsController()
    {
        //Get the current id
        quoteLineId = System.currentPageReference().getParameters().get('Id');
        if (quoteLineId == null) 
        {
            //error?
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Quote Line ID is missing, cannot continue.'));
            return;
        }        
        
        system.debug('*** ldw quoteLineid ' + quoteLineId);
        
        //Get the quote line details
        try{
            sourceLine = [select id, sbqq__quote__c, Product_Business_Unit__c,
                          (select id, Sales_Comp_Type__c, Sales_Credit_Split__c, acv_type__c,
                           sales_credit_team__c, sales_credit_user__c, sales_credit_user__r.full_name__c, currencyisocode
                           from Product_Sales_Credits__r order by acv_type__c) 
                          from sbqq__quoteLine__c where id = :quoteLineId limit 1];
        } catch (Exception e) { }
        
        system.debug('*** ldw sourceLine = ' + sourceLine);
        
        if (sourceLine == null) 
        {
            //error?
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Cannot find quote line with the specified Quote Line ID, cannot continue.'));
            return;
        }        
        if (sourceLine.product_sales_credits__r == null && sourceLine.Product_Sales_Credits__r.size() == 0)
        {
            //error?		<-- This shouldn't ever happen since there's validation to require at least 1 core rep per quote line and the process builder automatically creates one.
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Cannot find Sales Credit Assignments for the quote line with the specified Quote Line ID, cannot continue.'));
            return;
        }        
        
        
        //Get the other lines for this quote matching business unit (excluding current line)
        quoteID = sourceLine.SBQQ__Quote__c;
        string sBU = sourceLine.Product_Business_Unit__c;
        quoteLines = new List<QuoteLine>();
        for (sbqq__quoteline__c ql : [Select id, SBQQ__Number__c, name, sbqq__productcode__c, Product_Business_Unit__c, sbqq__quantity__c, sbqq__nettotal__c,
                                       ACV_New__c, ACV_Upsell__c, ACV_Cross_Sell__c, ACV_Price_Increase__c, ACV_Renewal__c, currencyisocode,
                                      (select id, Name, sales_comp_type__c, Sales_Credit_Split__c, acv_type__c,
                                       sales_credit_team__c, sales_credit_user__c, sales_credit_user__r.full_name__c, currencyisocode
                                       from Product_Sales_Credits__r order by acv_type__c)
                                      from sbqq__quoteLine__c 
                                      where sbqq__quote__c = :quoteId 
                                      and Product_Business_Unit__c = :sBU 
                                      and id != :quoteLineId])
        {
            quoteLines.add(new QuoteLine(ql));
        }
        
        system.debug('*** ldw quoteID ' + quoteID);
        system.debug('*** ldw BU ' + sBU);
        system.debug('*** ldw quoteLines ' + quoteLines.size());
        
        salesCredits = sourceLine.product_sales_Credits__r;
        
    }
    
    public PageReference doSave()
    {
        if (salesCredits == null) 
        {
            //error?
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'No sales credits, cannot continue.'));
            return null;
        }  
        
        system.debug('*** ldw doSave, sales credits = ' + salesCredits.size());
        system.debug('*** ldw doSave, quote lines = ' + quoteLines.size());
        system.debug('*** ldw quoteID ' + quoteID);
        system.debug('*** ldw quoteLineid ' + quoteLineId);
        
        //Get the current id
        id quoteLineId = System.currentPageReference().getParameters().get('Id');
        
        //Copy source sales credits to the other lines
        if (quoteLines == null || quoteLines.size() == 0) return null;
        
        //Turn off trigger processing
        ProductSalesCreditTriggerHelper.bStopSingleProcessing = true;
        
        system.debug('*** ldw deleting existing sales credits');
        
        //First, delete all existing sales credits
        List<Product_Sales_Credit__c> salesCredits = new List<Product_Sales_Credit__c>();
        for (QuoteLine ql : quoteLines)
        {
            if (ql.credits != null)
            {
                for (SalesCredit sc : ql.credits)
                {
                    salesCredits.add(new Product_Sales_Credit__c(id = sc.scid));
                }
            }
        }
        
        if (salesCredits != null && salesCredits.size() > 0)
            delete salesCredits;
        
        salesCredits.clear();
        
        system.debug('*** ldw copying sales credits');
        
        //Add source sales credits to these lines -- probably could have cloned?
        for (QuoteLine ql : quoteLines)
        {
            for (Product_Sales_Credit__c sc : sourceLine.product_sales_credits__r)
            {
                salesCredits.add(new Product_Sales_Credit__c(quote_line__c = ql.qlId, 
                                                             quote__c = quoteId, 
                                                             Assignment_Method__c = 'Manual',
                                                             Sales_Comp_Type__c = sc.Sales_Comp_Type__c,
                                                             Sales_Credit_Split__c = sc.Sales_Credit_Split__c,
                                                             Sales_Credit_Team__c = sc.Sales_Credit_Team__c,
                                                             Sales_Credit_USer__c = sc.Sales_Credit_User__c,
                                                             acv_type__c = sc.acv_type__c,
                                                             CurrencyIsoCode = sc.CurrencyIsoCode
                                                            ));
            }
        }
        
        system.debug('*** ldw adding ' + salesCredits.size() + ' credits');
        
        if (salesCredits != null && salesCredits.size() > 0)
            insert salesCredits;
        
        //Now manually call the trigger processing to apply these in bulk to the opportunity.
        ProductSalesCreditTriggerHelper.bDoBulkProcessing = true;
        List<Id> quoteList = new List<Id>();
        quotelist.add(quoteId);
        ProductSalesCreditTriggerHelper.processSalesCredits(quoteList);
        
        system.debug('*** ldw saved, returning to quote line');
        
        //Return
    //    PageReference retPage = new PageReference('/'+apexPages.CurrentPage().getParameters().get('id')); 
        PageReference retPage = new PageReference('/apex/AddSalesCredits');
        retPage.setRedirect(true);
        retPage.getParameters().put('Id',quoteID);
        return retPage;
        
    }
    
    public PageReference DoCancel()
    {
        PageReference retPage = new PageReference('/apex/AddSalesCredits');	//new PageReference('/'+apexPages.CurrentPage().getParameters().get('id')); 
        retPage.setRedirect(true);
        retPage.getParameters().put('Id',quoteID);
        return retPage;
    }

    public class QuoteLine {
        public id qlId {get; set;}
        public decimal num {get; set;}
        public string name {get; set;}
        public string prodCode {get; set;}
        public string prodBU {get; set;}
        public decimal qty {get; set;}
        public decimal netTotal {get; set;}
        public string curr {get; set;}
        public list<acvType> acvDollars {get; set;}
        public List<SalesCredit> credits {get; set;}
        
        public QuoteLine(sbqq__quoteline__c ql) {
            qlId = ql.Id;
            num = ql.SBQQ__Number__c;
            name = ql.name;
            prodCode = ql.sbqq__productcode__c;
            prodBU = ql.Product_Business_Unit__c;
            qty = ql.sbqq__quantity__c;
            netTotal = ql.sbqq__nettotal__c;
            curr = ql.CurrencyIsoCode;
            credits = new List<SalesCredit>();
            acvDollars = new List<acvType>();
            if (isNotZero(ql.ACV_New__c)) acvDollars.add(new acvType('New', curr, ql.ACV_New__c));
            if (isNotZero(ql.ACV_Upsell__c)) acvDollars.add(new acvType('Upsell', curr, ql.acv_upsell__c));
            if (isNotZero(ql.ACV_Cross_Sell__c)) acvDollars.add(new acvType('Cross Sell', curr, ql.ACV_Cross_Sell__c));
            if (isNotZero(ql.ACV_Price_Increase__c)) acvDollars.add(new acvType('Price Inc.', curr, ql.ACV_Price_Increase__c));
            if (isNotZero(ql.ACV_Renewal__c)) acvDollars.add(new acvType('Renewal', curr, ql.ACV_Renewal__c));
            for (product_sales_credit__c sc : ql.product_sales_credits__r)
            {
                credits.add(new SalesCredit(sc));
            }
        }
        
        private boolean isNotZero(decimal d)
        {
            if (d == null || d == 0) return false;
            return true;
        }
    }
    
    public class SalesCredit{
        public id scId {get; set;}
        public string name {get; set;}
        public string compType {get; set;}
        public decimal split {get; set;}
        public string acv {get; set;}
        public string team {get; set;}
        public id user {get; set;}
        public string userName {get; set;}
        public string curr {get; set;}
        
        public SalesCredit(Product_Sales_Credit__c sc)
        {
            scId = sc.id;
            name = sc.Name;
            compType = sc.sales_comp_type__c;
            split = sc.Sales_Credit_Split__c;
            acv = sc.acv_type__c;
            team = sc.sales_credit_team__c;
            user = sc.sales_credit_user__c;
            userName = sc.sales_credit_user__r.full_name__c;
            curr = sc.currencyisocode;
        }
    }
    
    public class acvType{
        public string type {get; set;}
        public string amt {get; set;}
        public acvType(string t, string c, decimal a)
        {
            type = t;
            amt = c + ' ' + a;
        }
    }
}