public class AddSalesCreditsControllerFromQuote{
    public String ParentRecId {get; set;}
    public list<SBQQ__QuoteLine__c> QlList {get; set;} 
    public String ActionRowNumber {get; set;}
    public string action {get; set;}
    public AddSalesCreditsControllerFromQuote() 
    {
         parentRecId = System.currentPageReference().getParameters().get('Id');
         QlList = new List<SBQQ__QuoteLine__c>();
         //QlList = [select id,Name,SBQQ__ProductCode__c,SBQQ__Quantity__c, sbqq__quote__c, sbqq__quote__r.currencyIsoCode, sbqq__product__r.sbqq__chargetype__c, SBQQ__HasConsumptionSchedule__c,Quote_Line_Type__c,Custom_Subscription_Term__c,SBQQ__ListPrice__c,SBQQ__NetPrice__c,SBQQ__Description__c
         //                        from sbqq__quoteline__c where sbqq__quote__c =: parentRecId];
        QlList = [Select id, SBQQ__Number__c, name, sbqq__productcode__c, Product_Business_Unit__c, sbqq__quantity__c, sbqq__nettotal__c,
                  ACV_New__c, ACV_Upsell__c, ACV_Cross_Sell__c, ACV_Price_Increase__c, ACV_Renewal__c, currencyisocode, ACV_Sales_Type__c, acv1__c,
                  	(select id, Name, sales_comp_type__c, Sales_Credit_Split__c, acv_type__c,
                   	sales_credit_team__c, sales_credit_user__c, sales_credit_user__r.full_name__c, currencyisocode, sales_credit_split_amount__c
                   	from Product_Sales_Credits__r order by acv_type__c)
                  from sbqq__quoteLine__c 
                  where sbqq__quote__c =: parentRecId];
    }
    public PageReference RedirectToQuoteLine() 
    {
        if (ActionRowNumber == null || ActionRowNumber.trim().length() == 0) 
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'ActionRowNumber required for redirecting to Quote Line.'));
            return null;
        }
        
        PageReference vfPage1 = new PageReference('/'+ActionRowNumber);
        vfPage1.setRedirect(true);
        return vfPage1;        
    }
    public PageReference RedirectJS() 
    {
        if (ActionRowNumber == null || ActionRowNumber.trim().length() == 0) 
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'ActionRowNumber required for redirecting to Product Sales Credits.'));
            return null;
        }
        
        PageReference vfPage1 = new PageReference('/apex/AddProductSalesCredits');
        vfPage1.setRedirect(true);
        vfPage1.getParameters().put('id',ActionRowNumber);
        vfPage1.getParameters().put('quoteId',parentRecId);
        vfPage1.getParameters().put('retURL',parentRecId);
        return vfPage1;
        
    }
    public PageReference RedirectToApplyCredits() 
    {
        if (ActionRowNumber == null || ActionRowNumber.trim().length() == 0) 
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'ActionRowNumber required for redirecting to Product Sales Credits.'));
            return null;
        }
        
        PageReference vfPage1 = new PageReference('/apex/ApplySalesCredits');
        vfPage1.setRedirect(true);
        vfPage1.getParameters().put('Id',ActionRowNumber);
        vfPage1.getParameters().put('quoteId',parentRecId);
        vfPage1.getParameters().put('retURL',parentRecId);
        return vfPage1;
        
    }
}