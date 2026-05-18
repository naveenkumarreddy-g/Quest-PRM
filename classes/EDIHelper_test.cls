@isTest(seeAllData=false)
public class EDIHelper_test {
    @testsetup
    private static void setup()
    {
        List<Trigger_Switch__c> switches = new List<Trigger_Switch__c>();
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandler', true));             // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Product Sales Credit', true));           // if false then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpportunityHandlerLineItem', true)); // if true then exit
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Oppty Forecast Product', true));         // if false then exist
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('Contact_Role_Validation', false));       // Skip contact role validation
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('CPQQuoteTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('QuoteLineTrigger', true));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('TransferSRCResponseTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingLocationTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('UserMappingProductTrigger', false));
        switches.add(TestGenerateData_Q2C.createTriggerSwitch('OpptyPartner', false));
        upsert switches;
        
        Account p = new account(recordTypeid = Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId(),
                            name = 'Test Distributor', billingStreet = '123 main street', billingCity = 'anytown', 
                           phone = '405-555-1212', billingCountry = 'United States',
                           billingState = 'Oklahoma', billingpostalcode = '12345');
        insert p;
        
        Account p2 = new account(recordTypeid = Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId(),
                            name = 'Test Reseller', billingStreet = '123 main street', billingCity = 'anytown', 
                           phone = '405-555-1212', billingCountry = 'United States',
                           billingState = 'Oklahoma', billingpostalcode = '12345');
        insert p2;
        
        Account pCom = new account(recordTypeid = Sobjecttype.Account.getRecordTypeInfosByName().get('Default Account Record Type').getRecordTypeId(),
                            name = 'Test Partner', billingStreet = '123 main street', billingCity = 'anytown', 
                           phone = '405-555-1212', billingCountry = 'United States',
                           billingState = 'Oklahoma', billingpostalcode = '12345');
        insert pCom;
        
        Pricebook2 pb = new Pricebook2(name = 'USD PRICE LIST', CurrencyIsoCode = 'USD', isActive=True, hidden__c = false);
        insert pb;
        
        D40_PH_Mapping__c d = new D40_PH_Mapping__c();
        d.Solution_Name__c = 'test';
        insert d;
        
        Product_Group__c pg = new Product_Group__c();
        pg.name = 'test';
        pg.name__c = 'test';    // <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
        insert pg;
        
        Product_Hierarchy__c ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d.Id;
        ph.Business_Unit__c = 'Information Management'; //Filters solution area
        ph.Solution_Area__c = 'Database Management';  //Filters product family
        ph.Level2__c = 'Toad Oracle';           //Product Family, filters product interest
        ph.Level3__c = 'Toad for Oracle';       //Product Interest
        ph.Product_Group__c = pg.name;
        ph.Assignment_sales_team__c = pg.id;
        ph.Segment__c = 'test';
        insert ph;
        
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        Product2 prdA = new Product2();
        prdA.Name = 'MY-PRODUCT';
        prdA.ProductCode = 'MY-PRODUCT';
        prdA.isActive = true;
        prdA.Product_Class__c = 'A';
        prdA.Product_Hierarchy__c = ph.id;
        insert prdA;
        
        PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe;
        PricebookEntry pE1 = new PricebookEntry(PriceBook2id = pb.id, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
        insert pe1;
        
        purchase_order__c po = new purchase_order__c();
        po.PO_Date__c = date.today();
        po.PO_Number__c = '12345abcde';
        po.Estimated_Ship_Date__c = date.today();
        po.Shipping_Method__c = 'bicycle courier';
        po.Comments__c = 'something here';
        po.CurrencyIsoCode = 'USD';
        po.Status__c = 'Under Review';
        po.sub_status__c = 'In Progress';
        po.Transaction_Id__c = '12345';
        po.Partner__c = 'Arrow';
        po.Partner_Account__c = p.id;
        po.Reseller_Account__c = p2.id;
        po.Price_Book__c = test.getStandardPricebookId();
        insert po;  
        
        purchase_order_party__c bt = addPOParty(po.id, 'Bill To', 'New', p.name, p.billingstreet, p.billingCity, p.billingstate, p.BillingPostalCode, p.billingcountry,
                                               'New', 'Emma', 'Wright', 'Emma Wright', '405-555-1212', 'linnaekw@gmail.com');
        insert bt;
        
        purchase_order_party__c st = addPOParty(po.id, 'Ship To', 'New', 'Test Ship To Account', '456 main street', 'anytown', 'OK', '12345', 'US',
                                               'New', 'Lauren', 'Wright', 'Lauren Wright', '405-555-1212', 'linnaekw@gmail.com');
        insert st;

        purchase_order_party__c eu = addPOParty(po.id, 'End User', 'New', 'Test End User Account', '789 main street', 'anytown', 'OK', '12345', 'US',
                                               'New', 'LinnaeEU', 'WrightEU', 'LinnaeEU WrightEU', '405-555-1212', 'linnaekw@gmail.com');
        insert eu;
        
        purchase_order_party__c bp = addPOParty(po.id, 'Buying Party', 'New', p.name, p.billingstreet, p.billingCity, p.billingstate, p.BillingPostalCode, p.billingcountry,
                                               'New', 'Allen', 'Wright', 'Allen Wright', '405-555-1212', 'linnaekw@gmail.com');
        insert bp;      
        
        purchase_order_line__c l = new purchase_order_line__c();
        l.line_number__c = 1;
        l.Part_Number__c = 'MY-PRODUCT';
        l.Description__c = 'Some product';
        l.Quantity__c = 100;
        l.Unit_Price__c = 123.00;
        l.CurrencyIsoCode = 'USD';
        l.Purchase_Order__c = po.id;
        l.Delivery_Method__c = 'Physical';
        l.Unit_of_Measure__c = 'EA';
        l.PO_Product__c = prdA.id;
        insert l;

    }
    
    private static purchase_order_party__c addPOParty(id poId, string poType, string acctStatus, string acctName, string addr,
                                                     string city, string state, string zip, string country, string conStatus,
                                                     string fName, string lName, string conName, string phone, string email)
    {
        return new purchase_order_party__c(
            Purchase_Order__c = poId,
            PO_Party_Type__c = poType,
            Account_Status__c = acctStatus,
            Account_Name__c = acctName,
            Address_Line_1__c = addr,
            City__c = city,
            state__c = state,
            Zip_Postal_Code__c = zip,
            country__c = country,
            Contact_Status__c = conStatus,
            Contact_Name__c = conName,
            Contact_Phone__c = phone,
            Contact_Email__c = email
        );
    }
    
    private static testmethod void test_parties()
    {
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde'];
        
        test.startTest();
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);
        test.stopTest();
        
        system.assert(ret.success == true, 'should have been successful');
    }
    
    private static testmethod void test_partiesError()
    {
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde'];
        purchase_order_party__c pop = [select id, account_name__c, contact_last_name__c from purchase_order_party__c where purchase_order__c = :po.id limit 1];
        pop.account_name__c = '';
        update pop;
        
        test.startTest();
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);
        test.stopTest();
        
        system.assert(ret.success == false, 'should have failed for no account name');
    }
    
    private static testmethod void test_partiesError2()
    {
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde'];
        purchase_order_party__c pop = [select id, account_name__c, contact_last_name__c from purchase_order_party__c where purchase_order__c = :po.id limit 1];
        pop.contact_last_name__c = '';
        update pop;
        
        test.startTest();
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);
        test.stopTest();
        
        system.assert(ret.success == false, 'should have failed for no account name');
    }
    
    private static testmethod void test_parties_newcontact()
    {
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde'];
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);
        
        test.starttest();
        
        List<purchase_order_party__c> poList = [select id, contact_status__c, created_contact__c, matched_contact__c, created_account__c, matched_account__c
                                                from purchase_order_party__c where purchase_order__c = :po.id];
        for (purchase_order_party__c pop : poList)
        {
            pop.contact_status__c = 'New';
            pop.Created_Contact__c = null;
            pop.Matched_Contact__c = null;
            pop.Matched_Account__c = pop.Created_Account__c;
        }
        update poList;
        ret = EDIHelper.ProcessPOParties(po.id);
        
        test.stopTest();
        
        system.assert(ret.success == true, 'should have been successful');
    }
    
    private static testmethod void test_parties_accounterror()
    {
        purchase_order_party__c pop = [select id, account_name__c, contact_phone__c, Purchase_order__c 
                                       from purchase_order_party__c where purchase_order__r.PO_Number__c = '12345abcde' limit 1];
        
        pop.Account_Name__c = '';
        update pop;
        
        test.startTest();
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(pop.purchase_order__c);
        test.stoptest();
        
        system.assert(ret.success == false, 'should have gracefully failed due to missing required field');
        
    }
    
    private static testmethod void test_parties_contacterror()
    {
        purchase_order_party__c pop = [select id, account_name__c, contact_last_name__c, Purchase_order__c 
                                       from purchase_order_party__c where purchase_order__r.PO_Number__c = '12345abcde' limit 1];
        
        pop.contact_last_name__c = '';
        update pop;
        
        test.startTest();
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(pop.purchase_order__c);
        test.stoptest();
        
        system.assert(ret.success == false, 'should have gracefully failed due to missing required field');
        
    }    
    
    private static testmethod void test_oppty()
    {
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde'];
        
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);

        test.startTest();
        ret = EDIHelper.ProcessPOOpportunity(po.id);
        ret = EDIHelper.ProcessPOQuote(po.id);
        ret = EDIHelper.PRocessPOQuoteLines(po.id);
        ret = EDIHelper.ProcessPOQuotePSO(po.id);
        ret = EDIHelper.ProcessPOQuoteSalesCredits(po.id);
        ret = EDIHelper.ProcessPOStatus(po.id);
        test.stopTest();
        
        system.assert(ret.success == true, 'should have been successful');
    }
   
    private static testmethod void test_cleverbridge_webuser()
    {
        purchase_order__c po = [select id from purchase_order__c where PO_Number__c = '12345abcde'];
        po.Partner__c = 'Cleverbridge';
        update po;
        
        test.startTest();
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);

        ret = EDIHelper.ProcessPOOpportunity(po.id);

        test.stopTest();

        system.assert(ret.success == true, 'should have been successful');
        
        po = [select id, opportunity__r.owner.name from purchase_order__c where id = :po.id];
        system.assert(po != null && po.opportunity__r.owner.name == 'Web Rep', 'Cleverbridge PO oppty owner should be web rep');
        
        ret = EDIHelper.ProcessPOQuote(po.id);
    }
    
    private static testmethod void test_existingoppty()
    {
        purchase_order__c po = [select id, po_number__c from purchase_order__c where PO_Number__c = '12345abcde'];
        
        country__c c = new country__c(name = 'United States', active__c = true);
        insert c;
        state__c s = new state__c(name = 'Oklahoma', val__c = 'OK', country__c = c.id);
        insert s;
        
        Account a = testgeneratedata.createAccount(c, s);
        opportunity o = testGenerateData.createOpportunity(a.id);
        
        po.Opportunity__c = o.id;
        update po;
        
        EDIHelper.Response ret = EDIHelper.ProcessPOParties(po.id);

        test.startTest();
        ret = EDIHelper.ProcessPOOpportunity(po.id);
        test.stopTest();
        
        system.assert(ret.success == true, 'should have been successful');
        o = [select id, purchase_order__c, purchase_order_id__c from opportunity where id = :o.id limit 1];
        system.assert(o.Purchase_Order__c == po.PO_Number__c, 'PO Number should be on oppty');
        system.assert(o.Purchase_Order_Id__c == po.id, 'PO ID should be on oppty');
        
    }

}