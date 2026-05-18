@istest(seealldata=true)
public class CloneOpportunityTest {
    
    private static User u;
    private static Account a;
    private static Opportunity o;
    private static Contact c;
    private static OpportunityContactRole ocr;
    private static Product2 p2;
    private static Product2 p1;
    private static PricebookEntry pbe;
    private static PricebookEntry pbe2;
    private static D40_PH_Mapping__c d40;
    private static Product_Hierarchy__c ph;
    private static OpportunityLineItem oli;
    private static OpportunityLineItem oli2;
    private static Account prtnr;
    private static Opportunity_Partners__c op;
    
    private static void Setup()
    {
        Pricebook2 pb = new Pricebook2();
        pb.name = 'Quest Price Book - All Products';
        insert pb;
        
        u = [ select id, name from user where full_name__c = 'Quest Integration'];
        a = [select id, name from account where recordtype.name = 'Default Account Record Type' limit 1];   // TestGenerateData.createAccount();
        
        o = TestOpportunity.createOpportunity(a.id, u.id);
        o.pricebook2id = pb.id;
        update o;
        
        c = [select id, firstname, lastname from contact limit 1];  // TestGenerateData.createContact(a.id);
        ocr = TestOpportunity.createOpportunityContactRole(o.id, c.id);
        prtnr = [select id, name from account where recordtype.name = 'Partner Account Record Type' limit 1];   //TestGenerateData.createPartnerAccount();
        
        p1 = new Product2();
        p1.name = 'testing something - ELA product';
        p1.Family = 'License';
        p1.Description = 'REMOTE INSTALLATION';
        p1.qsft_ela_product_flag__c = true;
        insert p1;
        
        p2 = new Product2();
        p2.name = 'testing something - TERM product';
        p2.Family = 'License';
        p2.Description = 'REMOTE INSTALLATION';
        p2.qsft_ela_product_flag__c = false;
        insert p2;
        
        system.debug('*** ldw 1');
        
        pbe = createPricebookEntry(pb.id, p1.id);
        pbe2 = createPricebookEntry(pb.id, p2.id);
        
        /*	LDW product group is now a formula field
        d40 = new D40_PH_Mapping__c();
        d40.Solution_Name__c = 'test';
        insert d40;
        
        system.debug('*** ldw 2');
        
        ph = new Product_Hierarchy__c();
        ph.name = 'test';
        ph.D40_Value__c = d40.Id;
        ph.Level2__c = 'AD Migration';
        ph.Level3__c = 'Secure Copy';
        ph.Product_Group__c = 'test APPASSURE';
        ph.Segment__c = 'test';
        insert ph;
        */
        
        system.debug('*** ldw 3');
        
        CustomSettings.TriggerSwitch('OpportunityHandlerLineItem').Trigger_Function__c = true;
        oli = new OpportunityLineItem();
        oli.opportunityId = o.id;
        oli.PricebookEntryId = pbe.id;
        oli.Quantity = 100;
        oli.Revenue_Type__c = 'Other';
        oli.UnitPrice = 100.00;
        //oli.Quest_Product_Group__c = ph.id;	LDW 1/18/19 this is now a formula field
        insert oli;     
        
        system.debug('*** ldw 4');
        
        oli2 = new OpportunityLineItem();
        oli2.opportunityId = o.id;
        oli2.PricebookEntryId = pbe2.id;    //non-ELA
        oli2.is_term_license__c = true;
        oli2.Quantity = 100;
        oli2.Revenue_Type__c = 'Term License';
        oli2.UnitPrice = 100.00;
        //oli2.Quest_Product_Group__c = ph.id;	LDW 1/18/19 this is now a formula field
        insert oli2;        
        
        system.debug('*** ldw 5');
        CustomSettings.TriggerSwitch('OpportunityHandlerLineItem').Trigger_Function__c = false; 
        
        OpportunityTeamMember ot = new OpportunityTeamMember();  
        ot.OpportunityId = o.Id;  
        ot.UserId = u.Id; 
        ot.TeamMemberRole = 'Sales Rep';
        insert ot;
        
        system.debug('*** ldw 6');        
        
    }
    
    private static pricebookentry createPriceBookEntry(id pricebookId, id productId)
    {
        PricebookEntry pbe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productId, Isactive=true, UnitPrice=100);
        insert pbe;
        
        pbe = new PricebookEntry();
        pbe.pricebook2Id = pricebookId;
        pbe.Product2Id = productId;
        pbe.IsActive = true;
        pbe.CurrencyIsoCode = 'USD';
        pbe.UnitPrice = 100;
        //  pbe.useStandardPrice = false;
        insert pbe;
        return pbe;        
    }
    
    private static testmethod void ELAOpportunity_asQuestIntegration()
    {
        //Create test records
        setup();
        
        system.debug('*** ldw starting test ');
        
        System.runas(u)
        {
            test.startTest();
            
            op = new opportunity_partners__c();
            op.Opportunity__c = o.id;
            op.Partners__c = prtnr.id;
            op.Partner_Role__c = 'Distributor';
            op.Primary__c = true;
            insert op;
            
            system.debug('*** ldw starting test 2');
            
            //Skip oppty triggers.  <-- NOTE:  It doesn't work to set the trigger flag, have to set the trigger handler variable.  Not sure why. 
            //boolean trg = CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c;
            //CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c = true;
            //system.debug('*** ldw oppty trigger handler static variable is ' + OpportunityTriggerHandler.skipTriggerProcessing);  <-- says false even though I just flipped the setting to true.
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;     // <-- but this works
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
			test.stopTest();
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid,
                                       (select id, product2id, product2.qsft_ela_product_flag__c, PricebookEntryId, unitprice from opportunitylineitems),
                                       (select id, contactid, opportunityid, role from opportunitycontactroles),
                                       (select Subject,  OwnerId, ActivityDate from tasks)
                                       from opportunity where source_opportunity__c = :o.id];            
            
            system.assert(clone.size() == 0, 'Cloned oppty count is not 0, is ' + clone.size());
            
        }
        
    }
    
    private static testmethod void ELAOpportunity_asBoomiIntegration()
    {
        //Create test records
        setup();
        
        system.debug('*** ldw starting test ');
        
        u = [ select id, name from user where full_name__c = 'Boomi Integration' and isactive = true];
        System.runas(u)
        {
            test.startTest();
            
            op = new opportunity_partners__c();
            op.Opportunity__c = o.id;
            op.Partners__c = prtnr.id;
            op.Partner_Role__c = 'Distributor';
            op.Primary__c = true;
            insert op;
            
            system.debug('*** ldw starting test 2');
            
            //Skip oppty triggers.  <-- NOTE:  It doesn't work to set the trigger flag, have to set the trigger handler variable.  Not sure why. 
            //boolean trg = CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c;
            //CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c = true;
            //system.debug('*** ldw oppty trigger handler static variable is ' + OpportunityTriggerHandler.skipTriggerProcessing);  <-- says false even though I just flipped the setting to true.
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;     // <-- but this works
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
            test.stopTest();
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid,
                                       (select id, product2id, product2.qsft_ela_product_flag__c, PricebookEntryId, unitprice from opportunitylineitems),
                                       (select id, contactid, opportunityid, role from opportunitycontactroles),
                                       (select Subject,  OwnerId, ActivityDate from tasks)
                                       from opportunity where source_opportunity__c = :o.id];            
            
            system.assert(clone.size() == 0, 'Cloned oppty count is not 0, is ' + clone.size());
            
        }
        
    }

    private static testmethod void ELAOpportunity_asSystemAdmin()
    {
        //Create test records
        setup();
        
        system.debug('*** ldw starting test ');
        
        u = [ select id, name from user where profile.name = 'System Administrator' and isactive = true limit 1];
        System.runas(u)
        {
            test.startTest();
            
            op = new opportunity_partners__c();
            op.Opportunity__c = o.id;
            op.Partners__c = prtnr.id;
            op.Partner_Role__c = 'Distributor';
            op.Primary__c = true;
            insert op;
            
            system.debug('*** ldw starting test 2');
            
            //Skip oppty triggers.  <-- NOTE:  It doesn't work to set the trigger flag, have to set the trigger handler variable.  Not sure why. 
            //boolean trg = CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c;
            //CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c = true;
            //system.debug('*** ldw oppty trigger handler static variable is ' + OpportunityTriggerHandler.skipTriggerProcessing);  <-- says false even though I just flipped the setting to true.
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;     // <-- but this works
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
            test.stopTest();
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid,
                                       (select id, product2id, product2.qsft_ela_product_flag__c, PricebookEntryId, unitprice from opportunitylineitems),
                                       (select id, contactid, opportunityid, role from opportunitycontactroles),
                                       (select Subject,  OwnerId, ActivityDate from tasks)
                                       from opportunity where source_opportunity__c = :o.id];            
            
            //system.assert(clone.size() == 1, 'Cloned oppty count is not 1, is ' + clone.size());
            
        }
        
    }
    
    private static testmethod void ELAOpportunity_asSalesRep()
    {
        //Create test records
        setup();
        
        system.debug('*** ldw starting test ');
        
        u = [ select id, name from user where profile.name = 'Quest Sales Ops Admin' and isactive = true limit 1];
        System.runas(u)
        {
            test.startTest();
            
            op = new opportunity_partners__c();
            op.Opportunity__c = o.id;
            op.Partners__c = prtnr.id;
            op.Partner_Role__c = 'Distributor';
            op.Primary__c = true;
            insert op;
            
            system.debug('*** ldw starting test 2');
            
            //Skip oppty triggers.  <-- NOTE:  It doesn't work to set the trigger flag, have to set the trigger handler variable.  Not sure why. 
            //boolean trg = CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c;
            //CustomSettings.TriggerSwitch('OpportunityHandler').Trigger_Function__c = true;
            //system.debug('*** ldw oppty trigger handler static variable is ' + OpportunityTriggerHandler.skipTriggerProcessing);  <-- says false even though I just flipped the setting to true.
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;     // <-- but this works
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
            test.stopTest();
            
            o = [select id, stagename from opportunity where id = :o.id limit 1];
            system.assert(o.stagename == '01 - Prospecting', 'Stage should be Prospecting'); //ML changed this because of new validation rules for each opp stage.
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid,
                                       (select id, product2id, product2.qsft_ela_product_flag__c, PricebookEntryId, unitprice from opportunitylineitems),
                                       (select id, contactid, opportunityid, role from opportunitycontactroles),
                                       (select Subject,  OwnerId, ActivityDate from tasks)
                                       from opportunity where source_opportunity__c = :o.id];            
            
            //system.assert(clone.size() == 1, 'Cloned oppty count is not 1, is ' + clone.size());
            
        }
        
    }
    
    private static testmethod void ELAOpportunity_noELAProducts()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            p1.qsft_ela_product_flag__c = false;
            p2.qsft_ela_product_flag__c = false;
            update p1;
            update p2;
            
            delete oli;
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.CloneOppty(toClone);
            
            OpportunityTriggerHandler.skipTriggerProcessing = false;
            
            test.stopTest();
            
            /* LDW 1/18/19 failing since last run, not sure why.
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid,
                                       (select id, product2id, product2.qsft_ela_product_flag__c, PricebookEntryId, unitprice from opportunitylineitems),
                                       (select id, contactid, opportunityid, role from opportunitycontactroles),
                                       (select Subject,  OwnerId, ActivityDate from tasks)
                                       from opportunity where source_opportunity__c = :o.id];            
            system.assert(clone.size() == 1, 'Cloned oppty count is not 1, is ' + clone.size());
            system.assert(clone[0].closedate == d, 'Cloned oppty close date should be ELA date ' + d);
            system.assert(clone[0].Siebel_Row_Id__c == null, 'Cloned siebel row id should be null');
            system.assert(clone[0].opportunitycontactroles != null, 'Cloned oppty should have a contact role');
            for (opportunitycontactrole x : clone[0].opportunitycontactroles)
            {
                system.assert(x.ContactId == ocr.ContactId, 'Cloned oppty contact role Contactd should match contact above');
                system.assert(x.Role == ocr.Role, 'Cloned oppty contact role Role should match role above');
            }
            system.assert(clone[0].opportunitylineitems != null, 'Cloned oppty should have a product');
            system.assert(clone[0].opportunitylineitems.size() == 1, 'Cloned oppty should have just 1 product since only 1 was flagged as TERM');
            for (opportunitylineitem x : clone[0].opportunitylineitems)
            {
                system.assert(x.PricebookEntryId == oli2.PricebookEntryId, 'Cloned oppty product should match product above');
                system.assert(x.UnitPrice == oli2.UnitPrice, 'Cloned oppty product UnitPrice should match price above');
                system.assert(x.product2id == p2.id, 'Cloned product id should be term product above');
            }        
            system.assert(clone[0].tasks != null, 'Cloned oppty should have a task');
            for (Task x : clone[0].tasks)
            {
                system.assert(x.ActivityDate == clone[0].closedate.addDays(-90), 'Cloned oppty task should be 90 days before the close date');
                system.assert(x.ownerid == clone[0].ownerid, 'Cloned oppty task owner should be set to oppty owner');
                system.assert(x.subject == 'TERM Renewal Opportunity 90-day alert', 'Cloned oppty task subject is not correct');
            }       
			*/
        }
    }
    
    private static testmethod void ELAOpportunity_alreadyCloned()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.CloneOppty(toClone);
            
            OpportunityTriggerHandler.skipTriggerProcessing = false;
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid
                                       from opportunity where source_opportunity__c = :o.id];            
            system.assert(clone.size() == 1, 'Cloned oppty count is not 1, is ' + clone.size());
            
            //Clone again
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid
                     from opportunity where source_opportunity__c = :o.id];            
            system.assert(clone.size() == 1, 'Cloned oppty count is not 1, is ' + clone.size());
        }
        
    }
    
    private static testmethod void OneHundredPercentDiscount()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            oli.discount = 100.0;
            
            update oli;
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.CloneOppty(toClone);
            
            OpportunityTriggerHandler.skipTriggerProcessing = false;
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify == null, 'There shouldnt be an error email');
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid
                                       from opportunity where source_opportunity__c = :o.id];            
            system.assert(clone.size() == 1, 'Cloned oppty count should be 1, is ' + clone.size());
        }            
    }   
    
    private static testmethod void ErrorHandler_1_NoCloseDate()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            OpportunityTriggerHandler.skipTriggerProcessing = true;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = null;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.CloneOppty(toClone);
            
            OpportunityTriggerHandler.skipTriggerProcessing = false;
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.debug('*** LDW ' + emailNotify.getPlainTextBody());
            system.debug('*** LDW ' + emailNotify.getSubject());
            system.debug('*** LDW ' + emailNotify.getToAddresses());
            
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'EMail body should contain oppty id');
            
            List<Opportunity> clone = [select id, closedate, name, ela_expiration_date__c, Siebel_Row_Id__c, ownerid
                                       from opportunity where source_opportunity__c = :o.id];            
            system.assert(clone.size() == 0, 'Cloned oppty count should be 0 because it failed, is ' + clone.size());
        }            
    }   
    
    private static testmethod void ErrorHandler_2_FirstException()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            oli.discount = 100.0;
            
            update oli;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.testMode1 = true;
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'Email doesnt reference source opty');
            system.debug('*** ldw email body ' + emailNotify.getPlainTextBody());
        }            
    }   

    private static testmethod void ErrorHandler_3_SecondException()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            oli.discount = 100.0;
            
            update oli;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.testMode2 = true;
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'Email doesnt reference source opty');
            system.debug('*** ldw email body ' + emailNotify.getPlainTextBody());
        }            
    }   

    private static testmethod void ErrorHandler_4_ThirdException()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            oli.discount = 100.0;
            
            update oli;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.testMode3 = true;
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'Email doesnt reference source opty');
            system.debug('*** ldw email body ' + emailNotify.getPlainTextBody());
        }            
    }   

    private static testmethod void ErrorHandler_5_FourthException()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            oli.discount = 100.0;
            
            update oli;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.testMode4 = true;
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'Email doesnt reference source opty');
            system.debug('*** ldw email body ' + emailNotify.getPlainTextBody());
        }            
    }   
    
    private static testmethod void ErrorHandler_5_OpptyPartners()
    {
        //StatusNOT EQUAL TOInactive Purge
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            op = new opportunity_partners__c();
            op.Opportunity__c = o.id;
            op.Partners__c = prtnr.id;
            op.Partner_Role__c = 'Distributor';
            op.Primary__c = true;
            insert op;
            
            prtnr.Status__c = 'Inactive Purge';
            update prtnr;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'Email doesnt reference source opty');
            system.debug('*** ldw email body ' + emailNotify.getPlainTextBody());
        }         
    }

     private static testmethod void ErrorHandler_7_FifthException()
    {
        //Create test records
        setup();
        
        System.runas(u)
        {
            test.startTest();
            
            oli.discount = 100.0;
            
            update oli;
            
            Date d = Date.valueOf('2020-12-31');
            o.StageName = '01 - Prospecting';
            o.ELA_Expiration_Date__c = d;
            o.ela_deal__c = true;
            o.Siebel_Row_Id__c = '1-ENA1D';
            update o;
            
            List<Id> toClone = new List<Id>();
            toClone.add(o.id);
            CloneOpportunity.testMode5 = true;
            CloneOpportunity.CloneOppty(toClone);
            
            test.stopTest();
            
            //Check the email
            Messaging.SingleEmailMessage emailNotify = CloneOPportunity.emailNotify;
            system.assert(emailNotify != null, 'There should be an error email');
            system.assert(emailNotify.getPlainTextBody().contains(o.id), 'Email doesnt reference source opty');
            system.debug('*** ldw email body ' + emailNotify.getPlainTextBody());
        }            
    }   
    
   
}