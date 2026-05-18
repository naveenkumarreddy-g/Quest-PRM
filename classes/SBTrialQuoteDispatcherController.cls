public without sharing class SBTrialQuoteDispatcherController {

    private final ApexPages.StandardController controller;
    public Id oppId{get; set;}
    public String selectedEntitlements {get;set;}
    public static String selectedEntitlementProduct {get;set;}

    public SBTrialQuoteDispatcherController(ApexPages.StandardController controller) {
        this.controller = controller;
        oppId =  ApexPages.currentPage().getParameters().get('id');
        selectedEntitlements = ApexPages.currentPage().getParameters().get('selectedEntitlements');
        SBTrialQuoteDispatcherController.selectedEntitlementProduct =  ApexPages.currentPage().getParameters().get('selectProducts');
        System.debug('selectedEntitlements: '+selectedEntitlements);
        //System.debug('selectedEntitlementProduct: '+selectedEntitlementProduct);
    }

    /**
    * @description Public static method to redirect to the quote line editor after quote creation
    * @param none
    * @returns   qle which retuns pagereference to redirect to the quote line editor after quote creation
    **/
    public PageReference redirectToNewQuote() {

        PageReference qle = Page.SBQQ__SB;
        final String addProductsCustomActionId = '';
        Integer quoteCount = 0;
        Opportunity opp;
        List<Entitlement> entitlements = new List<Entitlement>();
        SBQQ__Quote__c quote = new SBQQ__Quote__c();
        try{
            if(String.isNotBlank(oppId) ){
                quoteCount =[select count() from SBQQ__Quote__c where SBQQ__Opportunity2__c =:oppId ];
                // Query to get the existing opp relevant values for quote pre-population
                opp = queryOpportunity(oppId);
                CreateQuote.newQuote(oppId);
                quote = new SBQQ__Quote__c(
                	Id = CreateQuote.quoteId
                );
                //PriceBookWrapper pbWrapper = getPriceBookInfo(opp.Pricebook2Id);
                PriceBookWrapper pbWrapper = new PriceBookWrapper();
                pbWrapper.pBook = new Pricebook2(
                	Id = quote.SBQQ__PriceBook__c
                );
                setOpportunityFields(opp,pbWrapper.pBook,quoteCount);
                update opp;
                if(!String.isBlank(selectedEntitlements)){
                    entitlements = updateTrialEntitlements();
                }
                setQuoteValues(quote, opp, pbWrapper.pBook, quoteCount, entitlements);
                setQuoteShippingAddress(quote, opp);
                update quote;
                String redirectToAddProducts = '#/product/lookup?qId=' + quote.Id + '&aId=' + addProductsCustomActionId ;
                system.debug('entitlements.size():'+entitlements.size());
                if(entitlements.size()>0){
                    createQuoteLinesFromEntitlements(entitlements, quote, pbWrapper.pBook);
                    redirectToAddProducts = '' ;
                }
                qle = new Pagereference('/apex/sbqq__sb?scontrolCaching=1&id=' + quote.Id + redirectToAddProducts);
                system.debug('inserted quote:'+quote);
                //maintain the view state
                qle.setRedirect(true);
                system.debug('qle url:'+qle);
            }
        } catch(Exception e) {
            System.debug('Stack trace:'+e.getStackTraceString());
            System.debug('Stack trace:'+e.getMessage());
            ApexPages.Message myMsg = new  ApexPages.Message(ApexPages.Severity.ERROR,e.getMessage());
            ApexPages.addMessage(myMsg);
            return null;
        }
        return qle;
    }

    public static void createQuoteLinesFromEntitlements(List<Entitlement> entitlements,SBQQ__Quote__c quote,PriceBook2 pBook){
        System.debug('pBook Id: '+pBook.Id);
        List<SBQQ__QuoteLine__c> quoteLines = new List<SBQQ__QuoteLine__c>();
        List<Id> productIds = new List<Id>();
        Map<Id,Id> productPriceEntryIdsMap = new Map<Id,Id>();
        Boolean isRedLockProduct = false;
        Integer Counter = 1;

        List<String> trailProductSkus = new List<String>();
        for(Entitlement ent : entitlements){
            trailProductSkus.add(ent.Product__r.ProductCode);
        }
        Map<String,Product2> buyableSkusIdObjMap = new Map<String,Product2>();
        for(Product2 productObj : [Select Id, ProductCode,Eval_Product_Code__c From Product2 
            Where Eval_Product_Code__c IN: trailProductSkus AND IsActive = true
            //AND Is_Trial_SKU__c = false 
            ]){
            buyableSkusIdObjMap.put(productObj.Eval_Product_Code__c, productObj);
        }
        
        for(Entitlement ent : entitlements){
            System.debug('ent Product__c: '+ent.Product__c);
            SBQQ__QuoteLine__c quoteLine = new SBQQ__QuoteLine__c();
            quoteLine.SBQQ__Quote__c = quote.Id;

            if(String.isNotBlank(SBTrialQuoteDispatcherController.selectedEntitlementProduct)){
                quoteLine.SBQQ__Product__c = SBTrialQuoteDispatcherController.selectedEntitlementProduct;
            }else if(buyableSkusIdObjMap.containsKey(ent.Product__r.ProductCode)){
                quoteLine.SBQQ__Product__c = buyableSkusIdObjMap.get(ent.Product__r.ProductCode).Id;    
            }else{
                quoteLine.SBQQ__Product__c = ent.Product__c;
            }
            quoteLine.SBQQ__StartDate__c = System.today();
            quoteLine.SBQQ__SubscriptionTerm__c = 12;
            quoteLine.SBQQ__EndDate__c = (quoteLine.SBQQ__StartDate__c).addMonths(Integer.valueOf(quoteLine.SBQQ__SubscriptionTerm__c)).addDays(-1);
            quoteLine.SBQQ__Quantity__c = ent.Quantity__c;
            quoteLine.SBQQ__Number__c = Counter;
            quoteLine.Billing_Frequency2__c = ent.Product__r.Billing_Frequency2__c;  
        	quoteLine.Product_Billing_Type__c = ent.Product__r.Product_Billing_Type__c;       
            quoteLines.add(quoteLine); 
            productIds.add(quoteLine.SBQQ__Product__c);
            Counter++;
        }

        List<PriceBookEntry> pbEntryList = queryPricebookEntries(pBook.Id, productIds);
        System.debug('pbEntryList: '+ pbEntryList);
        for(PriceBookEntry entry : pbEntryList){
            System.debug('ent Product__c: '+ entry.Product2Id);
            productPriceEntryIdsMap.put(entry.Product2Id,entry.Id);
        }
        for(SBQQ__QuoteLine__c quoteLine : quoteLines){
            System.debug('quoteLine SBQQ__Product__c: '+ quoteLine.SBQQ__Product__c);
            quoteLine.SBQQ__PricebookEntryId__c = productPriceEntryIdsMap.get(quoteLine.SBQQ__Product__c);
        }
        if(quoteLines.size()>0){
            insert quoteLines;
        }
        Set<String> qlIds = new Set<String>();
        for(SBQQ__QuoteLine__c quoteLine: quoteLines){
            qlIds.add(quoteLine.Id);
        }
        List<SBQQ__QuoteLine__c> qls = [SELECT Id, Line_Adjustment__c, Adjusted_From__c, Adjusted_To__c, Product_Type2__c, 
                                        SBQQ__RequiredBy__c, SBQQ__RequiredBy__r.Quote_Line_Type__c, SBQQ__Quote__r.SBQQ__Type__c, 
                                        SBQQ__RenewedSubscription__c, SBQQ__Quote__r.Co_Termed__c, SBQQ__EndDate__c, SBQQ__StartDate__c, 
                                        Renewal_Base_Price__c, SBQQ__ProductOption__r.IsPPM__c, SBQQ__ProductOption__r.Is_Back_Maintainance__c, 
                                        SBQQ__ProductCode__c FROM SBQQ__QuoteLine__c WHERE Id IN :qlIds];
        for(SBQQ__QuoteLine__c ql: qls){
            ql.Quote_Line_Type__c = getQuoteLineType(ql);
        }
        update qls;
        System.debug('quoteLines.size(): '+ quoteLines.size());
    }
    
    public static String getQuoteLineType(SBQQ__QuoteLine__c ql){
        if(ql.Line_Adjustment__c == 'Upgrade' && (ql.Adjusted_From__c != NULL || ql.Adjusted_To__c != NULL)){
            return 'Upgrade License/Maint.';
        }else if(ql.Line_Adjustment__c == 'Swap' && (ql.Adjusted_From__c != NULL || ql.Adjusted_To__c != NULL)){
            return 'Swap License/Maint.';
        }else if(ql.Product_Type2__c == 'LICENSE/MAINTENANCE' && String.isNotBlank(ql.SBQQ__RequiredBy__c) && 
               (ql.SBQQ__RequiredBy__r.Quote_Line_Type__c == 'Upgrade License/Maint.' || ql.SBQQ__RequiredBy__r.Quote_Line_Type__c == 'Swap License/Maint.')){
            return ql.SBQQ__RequiredBy__r.Quote_Line_Type__c;
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__Quote__r.SBQQ__Type__c == 'Renewal' && 
                      String.isNotBlank(ql.SBQQ__RenewedSubscription__c)){
            return 'Renewal Maintenance';
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__Quote__r.Co_Termed__c &&  ql.SBQQ__EndDate__c.daysBetween(ql.SBQQ__StartDate__c)>366  
                             && ql.Renewal_Base_Price__c != null && ql.SBQQ__Quote__r.SBQQ__Type__c == 'Renewal'){
            return 'Co-Term Forward Maint.';
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__Quote__r.Co_Termed__c && ql.Renewal_Base_Price__c != null && 
                 ql.SBQQ__Quote__r.SBQQ__Type__c == 'Renewal'){
            return 'Co-Term Renewal Maint.';
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__ProductOption__r.IsPPM__c == TRUE){
            return 'Forward Maintenance';
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__ProductOption__r.Is_Back_Maintainance__c == TRUE){
            return 'Back Maintenance';
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__ProductOption__r.IsPPM__c == FALSE){
            return 'Maintenance';
        }else if(ql.Product_Type2__c == 'MAINTENANCE RENEWAL' && ql.SBQQ__ProductOption__r.Is_Back_Maintainance__c == FALSE){
            return 'Maintenance';
        }else if(ql.Product_Type2__c == 'LICENSE/MAINTENANCE'){
            return 'Perpetual License/Maint.';
        }else if(ql.Product_Type2__c == 'LICENSE/PPM'){
            return 'Perpetual License/Fwd Maint.';
        }else if(ql.SBQQ__ProductCode__c.contains('-TL')){
            return 'Term License';
        }else if(ql.Product_Type2__c == 'LICENSE ONLY'){
            return 'Perpetual License';
        }else if(ql.Product_Type2__c == 'MAINTENANCE ONLY'){
            return '1st Yr Maintenance';
        }else if(ql.Product_Type2__c == 'HARDWARE'){
            return 'Hardware';
        }else if(ql.Product_Type2__c == 'SAAS'){
            return 'SAAS Software';
        }else if(ql.Product_Type2__c == 'LICENSE SUB'){
            return 'OnPremise Subscription';
        }else if(ql.SBQQ__ProductCode__c.contains('-TB') || ql.SBQQ__ProductCode__c.contains('-TK') || ql.SBQQ__ProductCode__c.contains('-SAAS')){
            return 'Term License/Maint.';
        }else if(ql.SBQQ__ProductCode__c.contains('-TS')){
            return 'Term Maintenance';
        }else if(!((ql.SBQQ__ProductCode__c.contains('-TS')) && !(ql.SBQQ__ProductCode__c.contains('-TL')) && !(ql.SBQQ__ProductCode__c.contains('-TK'))) && 
                 (ql.Product_Type2__c == 'CONSULTING' || ql.Product_Type2__c == 'PREPAID CONSULTING' || ql.Product_Type2__c == 'TRAINING' || 
                  ql.Product_Type2__c == 'PREPAID CONSULTING' || ql.Product_Type2__c == 'PREPAID TRAINING' || ql.Product_Type2__c == 'PROJECT MANAGEMENT' || 
                  ql.Product_Type2__c == 'PREPAID PROJECT MGMT' || ql.Product_Type2__c == 'PREPAID INSTALLATION' || ql.Product_Type2__c == 'DOCUMENTATION')){
            return 'Professional Services';
        }else if((ql.SBQQ__ProductCode__c.contains('-TS') || ql.SBQQ__ProductCode__c.contains('-TL') || ql.SBQQ__ProductCode__c.contains('-TK')) && 
                 (ql.Product_Type2__c == 'CONSULTING' || ql.Product_Type2__c == 'PREPAID CONSULTING' || ql.Product_Type2__c == 'TRAINING' || 
                  ql.Product_Type2__c == 'PREPAID CONSULTING' || ql.Product_Type2__c == 'PREPAID TRAINING' || ql.Product_Type2__c == 'PROJECT MANAGEMENT' || 
                  ql.Product_Type2__c == 'PREPAID PROJECT MGMT' || ql.Product_Type2__c == 'PREPAID INSTALLATION' || ql.Product_Type2__c == 'DOCUMENTATION')){
            return 'Training';
        }else if(ql.SBQQ__ProductCode__c == 'PPS-PRM-PS' || ql.SBQQ__ProductCode__c == 'IAM-PRM-PS' || ql.SBQQ__ProductCode__c == 'SIM-PRM-PS'){
            return '1st Yr Maintenance';
        }else if(ql.SBQQ__ProductCode__c == 'GENERIC-CONTRACT-SKU'){
            return 'Maintenance';
        }else if(ql.SBQQ__ProductCode__c.contains('-MN') || ql.SBQQ__ProductCode__c.contains('-MS') || ql.Product_Type2__c == 'OTHER'){
            return 'Other';
        }else{
            return 'Perpetual License/Maint.';
        }
    }

    public static List<PriceBookEntry> queryPricebookEntries(Id pBookId,List<Id> productIds){
        return  [SELECT Id,
                Product2Id,
                Pricebook2Id
        FROM PriceBookEntry
        WHERE Pricebook2Id =:pBookId AND Product2Id =:productIds AND IsActive = TRUE];
    }

    public List<Entitlement> updateTrialEntitlements(){
        List<String> selectedEntIds  =  new List<String>();
        List<Entitlement> entitlements = new List<Entitlement>();
        selectedEntIds = selectedEntitlements.split(',');
        if (!selectedEntIds.isEmpty()) {
            entitlements = Database.query(queryEntitlementsForTrail() + 'Id =: selectedEntIds');
        }
        return entitlements;
    }

    public static String queryEntitlementsForTrail() {
        String sQuery = 'SELECT Id, Name, Opportunity__c, Product__c, Product__r.ProductCode, Product__r.Product_Group__c, ' +
                'Serial_Number__c, Tenant_Id__c, Instance_Url__c, Entitlement_Group_Id__c, Product__r.Tenant_Group__c, ' +
                'Product__r.SBQQ__SubscriptionCategory__c, Product__r.SBQQ__SubscriptionPricing__c,Quantity__c, '+
                'Eval_Request__c, Product__r.Billing_Frequency2__c, Product__r.Product_Billing_Type__c '+
                'FROM Entitlement WHERE ';
        return sQuery;
    }
    public static Opportunity setOpportunityFields(Opportunity opp,PriceBook2 pBook,Integer quoteCount){
        opp.Pricebook2Id = pBook != null ? pBook.Id : opp.Pricebook2Id;
        return opp;
    }
    public static SBQQ__Quote__c setQuoteValues(SBQQ__Quote__c quote,Opportunity opp,PriceBook2 pBook,Integer quoteCount, List<Entitlement> entitlements) {
        
        //quote.SBQQ__Opportunity2__c = opp.Id;
        //quote.SBQQ__Status__c = 'Pending';
        quote.SBQQ__Primary__c = quoteCount == 0 ? true : false; // based on the current quote count
        //quote.SBQQ__PriceBook__c = pBook.Id;
        //quote.SBQQ__PricebookId__c = pBook.Id;
        quote.SBQQ__StartDate__c = System.today();

        List<Id> evalRequestIds = new List<String>();
        String tenantIdStr = '';
        String serialNoStr = '';
        String productCodeStr = '';
        String tenantGroupStr = '';
        String evalGroupStr = '';
        String entitilementIdStr = '';
        for(Entitlement ent : entitlements){
            evalRequestIds.add(ent.Eval_Request__c);
            tenantIdStr = String.isBlank(tenantIdStr) ? ent.Tenant_Id__c : tenantIdStr + ', ' + ent.Tenant_Id__c; 
            serialNoStr = String.isBlank(serialNoStr) ? ent.Serial_Number__c : serialNoStr + ', ' + ent.Serial_Number__c; 
            productCodeStr = String.isBlank(productCodeStr) ? ent.Product__r.ProductCode : productCodeStr + ', ' + ent.Product__r.ProductCode;     
            tenantGroupStr = String.isBlank(tenantGroupStr) ? ent.Product__r.Tenant_Group__c : tenantGroupStr + ', ' + ent.Product__r.Tenant_Group__c;     
            evalGroupStr = String.isBlank(evalGroupStr) ? ent.Entitlement_Group_Id__c : evalGroupStr + ', ' + ent.Entitlement_Group_Id__c;     
            entitilementIdStr  = String.isBlank(entitilementIdStr) ? ent.Id : entitilementIdStr + ', ' + ent.Id;     
        }
        
        /*
        List<Eval_Serial_Number__c> evalRequestSerialNoList = 
            [Select Id, License_Expiry_Date__c 
            From Eval_Serial_Number__c 
            Where Eval_Request__c IN: evalRequestIds];
        String evalSerialNoStr = '';
        for(Eval_Serial_Number__c evalRequestSerialNo : evalRequestSerialNoList){
            evalSerialNoStr = String.isBlank(evalSerialNoStr) ? evalRequestSerialNo.Id : evalSerialNoStr + ', ' + evalRequestSerialNo.Id;  
        }
        if(String.isNotBlank(evalSerialNoStr)){
            quote.Eval_Serial_Number__c = evalSerialNoStr;
        }
        */
        if(String.isNotBlank(tenantIdStr)){
            quote.Eval_Tenant_Id__c = tenantIdStr;
        }
        if(String.isNotBlank(serialNoStr)){
            quote.Eval_Serial_Number__c = serialNoStr;
        }
        if(String.isNotBlank(productCodeStr)){
            quote.Eval_Product_Code__c = productCodeStr;
        }
        if(String.isNotBlank(tenantGroupStr)){
            quote.Eval_Tenant_Group__c = tenantGroupStr;
        }
        if(String.isNotBlank(evalGroupStr)){
            quote.Eval_Entitlement_Group_Id__c = evalGroupStr;
        }
        if(String.isNotBlank(entitilementIdStr)){
            quote.Eval_Entitlement_Id__c = entitilementIdStr;
        }
        
        
        return quote;
    }
    public static SBQQ__Quote__c setQuoteBillingAddress(SBQQ__Quote__c quote,Opportunity opp) {
        quote.SBQQ__BillingName__c = opp.Account.Name ;
        return quote;
    }
    public static SBQQ__Quote__c setQuoteShippingAddress(SBQQ__Quote__c quote,Opportunity opp){
        quote.SBQQ__ShippingName__c = opp.Account.Name ;
        return quote;
    }
    public static Opportunity queryOpportunity(Id oppId){
        return [SELECT Id, Name,
                Pricebook2Id,
                AccountId,
                Account.Name
                FROM Opportunity WHERE Id =:oppId];
    }

    public class PriceBookWrapper {
		public PriceBook2 pBook {get; set;}
		public PriceBookWrapper() {
		}
		public PriceBookWrapper(PriceBook2 pb) {
			pBook = pb;
		}
    }
    public static PriceBookWrapper getPriceBookInfo(String priceBookId) { 
        System.debug('getPriceBookInfo priceBookId ' + priceBookId);
		PriceBook2 pBook = [Select Id From PriceBook2 Where Id=: priceBookId];
		System.debug('priceBook: '+ pBook);
		return new PriceBookWrapper(pBook);
    }
}