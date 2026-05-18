@isTest public class QuoteLineTest {
//Test class for QuoteLineTriggerHandler
     public static product2 createProduct2(id pricebookId, string prodName, string prodFamily, string prodClass, string prodException)
    {
        Product2 p2 = new Product2();
        p2.name = prodName;
        p2.Family = prodFamily;
        p2.Description = 'REMOTE INSTALLATION';
        p2.Include_on_Price_List__c = true;
        p2.Product_Class__c = prodClass;
        p2.Special_Discount_Exception__c = prodException;
        insert p2;

        PricebookEntry pbeUSD = createPricebookEntry2(pricebookId, p2.id, true);        
        
        return p2;
    }
    
    public static PricebookEntry createPricebookEntry2(Id pricebookId, Id productId, boolean addToStd) 
    {
        if (addToStd)
        {
            //LDW 12/14/18 Need to also add to the standard pricebook - I think this may be a recent change since this code has always worked.
            PricebookEntry pbestd = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productId, Isactive=true, UnitPrice=100);
            insert pbestd;
        }
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.pricebook2Id = pricebookId;
        pbe.Product2Id = productId;
        pbe.IsActive = true;
        pbe.CurrencyIsoCode = 'USD';
        pbe.UnitPrice = 100;
        insert pbe;
        return pbe;
    }
    private static testmethod void testing_Testpackpricing()
    {
        

        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7, bUtil8};

        Country__c c1 = new Country__c(Name='United States',Active__c=true);
        insert c1;
        
        Account a =new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        insert a;

        Contact con = new Contact(FirstName='test', LastName='test', AccountId = a.Id);
        insert con;  

        Opportunity opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id, currencyIsoCode = 'GBP');
        insert opp;


        
        Pricebook2 pbUSD = new Pricebook2(name='USD Retail List', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pbUSD;
        
        Product2 packHeader = createProduct2(pbUSD.id, 'prod D - header', 'License', 'D', 'LICENSE');
        Product2 packComponent1 = createProduct2(pbUSD.id, 'prod D - part 1', 'License', 'D', 'LICENSE');
        Product2 packComponent2 = createProduct2(pbUSD.id, 'prod D - part 2', 'License', 'D', 'LICENSE');
        Product2 plainProduct = createProduct2(pbUSD.id, 'prod A', 'License', 'A', 'LICENSE');
        
        packHeader.Include_on_Price_List__c = true;
        packHeader.IsActive = true;
        update packHeader;
        
        packComponent1.Include_on_Price_List__c = false;
        packComponent2.include_on_price_list__c = false;
        update packComponent1;
        update packComponent2;
        
        sbqq__ProductOption__c op = new sbqq__ProductOption__c(sbqq__configuredSKU__c = packHeader.ID, sbqq__optionalSKU__c = packComponent1.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 4, sbqq__number__c = 1,SBQQ__Type__c='Component');
		insert op;
        sbqq__ProductOption__c op2 = new sbqq__ProductOption__c(sbqq__configuredSKU__c = packHeader.ID, sbqq__optionalSKU__c = packComponent2.id, sbqq__selected__c = true, sbqq__required__c = true, sbqq__quantity__c = 2, sbqq__number__c = 2,SBQQ__Type__c='Component');
		insert op2;
        
        SBQQ__Quote__c q = new SBQQ__Quote__c (
            SBQQ__PricebookId__c = pbUSD.id,
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='3000-Test',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            Bill_To_Account__c=a.id,
            Ship_To_Account__c=a.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__StartDate__c=Date.today(),
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__Status__c = 'Draft',
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = a.id,
            End_User_Contact__c = con.id
        );
        insert q;
        Test.startTest();
          system.debug('-GK: Quote: '+ q);     
		SBQQ__QuoteLine__c ql = new SBQQ__QuoteLine__c();
        ql.sbqq__quote__c = q.Id;
        ql.SBQQ__Product__c = packHeader.id;
        ql.SBQQ__Quantity__c = 4;
        ql.SBQQ__ListPrice__c=100;
		insert ql;
        system.debug('GK: QL1: '+ql);  
        system.debug('GK: QL1 SBQQ__RequiredBy__c: '+ql.SBQQ__RequiredBy__c); 
        system.debug('GK: QL1: SBQQ__ProductOption__c '+ql.SBQQ__ProductOption__c); 
        system.debug('GK: QL1: SBQQ__OptionType__c '+ql.SBQQ__OptionType__c); 
        system.debug('GK: QL1: SBQQ__NetTotal__c '+ql.SBQQ__NetTotal__c); 
     /*   
        SBQQ__QuoteLine__c ql2 = new SBQQ__QuoteLine__c();
        ql2.sbqq__quote__c = q.Id;
        ql2.SBQQ__Product__c = plainProduct.id;
        ql2.SBQQ__Quantity__c = 1;
   //     ql2.SBQQ__RequiredBy__c=ql.Id;
   //     ql2.SBQQ__ProductOption__c=popt1.Id;
		insert ql2;              
        system.debug('GK: QL2.0: '+ql2);   
        
        SBQQ__QuoteLine__c ql3 = new SBQQ__QuoteLine__c();
        ql3.sbqq__quote__c = q.Id;
        ql3.SBQQ__Product__c = packComponent1.id;
        ql3.SBQQ__Quantity__c = 1;
        ql3.SBQQ__RequiredBy__c=ql.Id;
        ql3.SBQQ__ProductOption__c=op.Id;
        ql3.SBQQ__ListPrice__c=100;
       // ql3.SBQQ__OptionType__c='Component';
		insert ql3;
	*/
                SBQQ__QuoteLine__c ql4 = new SBQQ__QuoteLine__c();
        ql4.sbqq__quote__c = q.Id;
        ql4.SBQQ__Product__c = packComponent2.id;
        ql4.SBQQ__Quantity__c = 1;
        ql4.SBQQ__RequiredBy__c=ql.Id;
        ql4.SBQQ__ProductOption__c=op2.Id;
        ql4.SBQQ__ListPrice__c=100;
      //  ql4.SBQQ__OptionType__c='Component';
		insert ql4;
        ql4.SBQQ__Quantity__c=7;
        ql4.SBQQ__OptionType__c='Component';
        update ql4;
        delete ql4;
        List<SBQQ__QuoteLine__c> qls = [select id,SBQQ__RequiredBy__c,SBQQ__ProductOption__c,SBQQ__OptionType__c,SBQQ__NetTotal__c,SBQQ__ListPrice__c from SBQQ__QuoteLine__c where  sbqq__quote__c =: q.Id];
        for (SBQQ__QuoteLine__c nql : qls){
            system.debug('GK: inside for: Quote Line item: '+ nql);
            system.debug('GK: inside for: Quote Line item SBQQ__OptionType__c: '+ nql.SBQQ__OptionType__c);
        }
        Test.stopTest();
    }    
}