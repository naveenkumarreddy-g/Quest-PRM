global class RevisionSBQController {
    
    global static boolean taskActiveflag;
    
    webservice static String Revise (String quoteId){
        taskActiveflag=false;
        System.Debug('QuoteId: ' + quoteId);
        SBQQ__QuoteLine__c newQl,ChildQL;
        List<SBQQ__Quote__c> forUpdate=new List<SBQQ__Quote__c>();
        SBQQ__Quote__c oldQuote= [
            SELECT    SBQQ__DeliveryMethod__c, Bill_To_VAT_Status__c, CPQ_Quote__c, Electronic_Delivery_Flag__c, Language__c,
            End_User_Account__c, End_User_Contact__c, SBQQ__Account__c, Bill_To_Account__c, Bill_To_Contact__c,Payment_Terms_Picklist__c, 
            CurrencyIsoCode, Delivery_Flag__c, SBQQ__ExpirationDate__c, Effective_Through_End_Date__c, SBQQ__StartDate__c,  SBQQ__EndDate__c, 
            Freight_Terms_Flag__c, Late_Charge__c, Legal__c, License_Def_Flag__c, Net_Total_Text__c, SBQQ__Notes__c, SBQQ__Opportunity2__c, 
            Oracle_Customer_Number__c, Oracle_VAT_Status__c, PO_Number__c, SBQQ__Partner__c, SBQQ__PartnerDiscount__c, SBQQ__PaymentTerms__c, 
            SBQQ__PricebookId__c,SBQQ__PriceBook__c,SBQQ__Primary__c, SBQQ__PrimaryContact__c, Quote_Comments__c,

            Quote_Name__c, Quote_Source__c, Revision__c, SBQQ__SalesRep__c, Ship_To_Account__c, 
            Ship_To_Contact__c, Shipping_Instructions__c, Show_Pricelist__c,  SBQQ__Source__c, 

            SBQQ__CustomerDiscount__c, SBQQ__Status__c, SBQQ__Type__c, VAT_Registration_Number__c,Quote_Number__c, Audit__c, Tax_Flag__c, 
            Prepaid_Installation_Flag__c, Service_Offering_Flag__c, Payment_Terms_Flag__c, Affiliate_PO_Flag__c, Payment_Terms__c, Active__c
            FROM      SBQQ__Quote__c
            WHERE     Id = :quoteId
        ];
        
        String quoteNumber = oldQuote.Quote_Number__c;
        string lang=oldQuote.Language__c;
        List<AggregateResult> aggResults = [SELECT MAX(Revision__c)revNum FROM SBQQ__Quote__c WHERE Quote_Number__c = :quoteNumber GROUP BY Quote_Number__c];
        Integer revNum = Integer.valueOf(aggResults[0].get('revNum'));
        if (revNum == null) revNum = 0;
        
        SBQQ__Quote__c quoteClone = oldQuote.clone(false, true, false, false);
        quoteClone.Revision__c = revNum + 1;
        quoteClone.Active__c = true;
        quoteClone.Status_Siebel__c='Draft';
        
        //ITQTC-4955 LDW 10/1/19 If we're cloning a quote the source cannot be web
        if (oldQuote.SBQQ__Opportunity2__c != null && oldQuote.quote_source__c == 'Web')
        {
            Opportunity o = [select id, (select id from opportunity_partners__r where partners__c != null) from opportunity where id = :oldQuote.SBQQ__Opportunity2__c limit 1];
            if (o != null)
            {
                if (o.opportunity_partners__r != null && o.opportunity_partners__r.size() > 0)
                    quoteClone.Quote_Source__c = 'Channel';
                else
                    quoteClone.Quote_Source__c = 'Direct';            
            }
        }
        
        //quoteClone.Price_Book_Lookup__c=oldQuote.SBQQ__PricebookId__c;
        insert quoteClone;
        
        quoteClone.Language__c=oldQuote.Language__c;
        forUpdate.add(quoteClone);
        oldQuote.Active__c = false;
        forUpdate.add(oldQuote);
        
        if(forUpdate.size()>0)update forUpdate;
        
        //    update oldQuote;
        
        String revisedQuoteId = quoteClone.Id;
        Map<String,String>insertParentid=new Map<String,String>();
        Map<String,String>oldqlmap1=new Map<String,String>();
        List<SBQQ__QuoteLine__c>insertList=new List<SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c>updateList=new List<SBQQ__QuoteLine__c>();
        List<CPQ_Asset__c> assetList=new List<CPQ_Asset__c>();
        List<CPQ_Asset__c>CloneassetList=new List<CPQ_Asset__c>();
        String p='parent';
        integer i=0;
        Integer j=0;
        for(SBQQ__QuoteLine__c oldql: [SELECT id, SBQQ__Quote__c, SBQQ__ProductOption__c, SBQQ__DynamicOptionId__c,CPQ_Bundle_Only__c,SBQQ__Hidden__c,
                                       Add_Merge_License__c, CurrencyIsoCode, Kace_Support_Options__c, CPQ_Quote_Line__c,  SBQQ__PricingMethod__c, 
                                       SBQQ__OptionType__c, Line_Types__c, SBQQ__ListPrice__c, Maintenance_Duration__c, SBQQ__RequiredBy__c, Maintenance_End_Date_text__c, Maintenance_Start_Date__c, SBQQ__Quantity__c, SBQQ__EffectiveQuantity__c, 
                                       SBQQ__Discount__c, SBQQ__AdditionalDiscountAmount__c, SBQQ__AdditionalQuantity__c, SBQQ__ProratedPrice__c,
                                       DL_Hardware_Warranty__c, DL_Support_Options__c, DL1300_MemoryCapacity_Options__c, DL4300_Hardware_Configurations__c,
                                       Hardware_Warranty_Level_c__c,  New_Or_Add_On__c, Support_Level__c, Support_Level_c__c, SBQQ__Number__c, SBQQ__OptionLevel__c, SBQQ__ProrateMultiplier__c,
                                       SBQQ__ProratedListPrice__c, SBQQ__ComponentTotal__c, SBQQ__ComponentListTotal__c, Product_Type2__c, SBQQ__ComponentCost__c, SBQQ__PartnerTotal__c,
                                       SBQQ__RegularPrice__c, SBQQ__RegularTotal__c, SBQQ__ProductName__c, Duration__c, SBQQ__ProductCode__c, SBQQ__CustomerPrice__c, SBQQ__ProductFamily__c, 
                                       SBQQ__PackageTotal__c, SBQQ__Product__c, SBQQ__CustomerTotal__c, SBQQ__UpliftAmount__c, SBQQ__NetPrice__c, Net_Total_Output__c, SBQQ__NetTotal__c, 
                                       SBQQ__Description__c, Delivery_Method2__c,Default_Delivery_Method2__c, Extended_Total_Output__c, SBQQ__BundledQuantity__c, SBQQ__OriginalPrice__c, Account_Type__c, SBQQ__SpecialPrice__c,
                                       (select QuoteLine__c,name,Quest_Product_Group__c,Product_Part_Number__c, Product_Type__c,Status__c,Quantity__c,Service_Tag__c,Maint_Start_Date__c,Maint_End_Date__c  from CPQ_Assets__r)
                                       FROM SBQQ__QuoteLine__c where SBQQ__Quote__c=:quoteId]){
                                           
                                           oldqlmap1.put(p+i++,oldql.id);
                                           if(oldql.CPQ_Assets__r.size()>0)
                                               assetList.addAll(oldql.CPQ_Assets__r);
                                           newQl=oldql.clone(false,false);
                                           newQl.SBQQ__Quote__c=revisedQuoteId;
                                           newQl.SBQQ__Hidden__c=oldql.SBQQ__Hidden__c;
                                           newQl.CPQ_Bundle_Only__c=oldql.CPQ_Bundle_Only__c;
                                           insertList.add(newQl);
                                       }
        if(insertList.size()>0)
        {
            system.debug('oldMap--'+oldqlmap1);
            taskActiveflag=true;
            insert insertList;
            taskActiveflag=false;
            for(SBQQ__QuoteLine__c nql:insertList){
                insertParentid.put(oldqlmap1.get(p+j++),nql.id);
            }
            system.debug('result--'+insertParentid);
            for(SBQQ__QuoteLine__c nql:insertList){
                If(nql.SBQQ__RequiredBy__c!=null)
                    nql.SBQQ__RequiredBy__c=insertParentid.get(nql.SBQQ__RequiredBy__c);
                updateList.add(nql);    
            }
            system.debug('insert parent--'+updateList);
            taskActiveflag=true;
            if(updateList.size()>0)update updateList;
            taskActiveflag=false;
        } 
        
        for(CPQ_Asset__c asst:assetList){
            
            CPQ_Asset__c classt=asst.clone(false,false);
            classt.QuoteLine__c=insertParentid.get(asst.QuoteLine__c);
            CloneassetList.add(classt);
        }
        if(CloneassetList.size()>0) insert CloneassetList; 
        return revisedQuoteId;
    }
    
}

/*smg 5/15/20 - modified to comment out Product_Type__c in order to change the field from text to picklist, then undid. no other changes made */