public class Q2CTestDataHelper {
    public static Account a;
    public static Account distributorPartner;
    public static Account resellerPartner;
    public static Contact con,aContact;
    public static Country__c c1;
    public static State__c st;
    public static Opportunity opportunity;
    public static Opportunity oppWithPartner;

    public static SBQQ__Quote__c q;
    public static SBQQ__QuoteDocument__c quoteDoc;
    public static SBQQ__QuoteLine__c qi1;
    public static User adminUser, salesUser;
    public static id partnerRecordTypeId;

    static {
        initialize();
    }
    public static void initialize() {
        partnerRecordTypeId = Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId();
    }
    public static void testSetup() {

        OpportunityTriggerHandler.skipTriggerProcessing = true;
        OpportunityLineItemTriggerHandler.lineitemtrigger = true;

        UserRole ur = new UserRole(Name = 'Test');
        insert ur;
        adminUser = TestingFramework.createTestUser('Admin', 'User', 'System Administrator', null);
        salesUser = TestGenerateData.createUser();

        System.runAs(new User(Id = UserInfo.getUserId())) {

        List<Trigger_Switch__c> customSettingsOfTriggerSwitch = new List<Trigger_Switch__c>();
        customSettingsOfTriggerSwitch.add( new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false));

        insert customSettingsOfTriggerSwitch;

        Maintenance_Mode__c mm = new Maintenance_Mode__c(
            CPQ__c = false,
            Profiles__c = UserInfo.getProfileId(),
            System__c = false
        );
        insert mm;
           Trigger_Switch__c bUtil0 =  new Trigger_Switch__c(Name='OpportunityHandlerLineItem', Trigger_Function__c=false);
            Trigger_Switch__c bUtil1 = new Trigger_Switch__c (Name = 'OpportunityHandler ', Trigger_Function__c = false);
            Trigger_Switch__c bUtil2 = new Trigger_Switch__c (Name = 'TaskBeforeSwitch ', Trigger_Function__c = false);
            Trigger_Switch__c bUtil3 = new Trigger_Switch__c (Name = 'TaskAfterSwitch ', Trigger_Function__c = false);
            Trigger_Switch__c bUtil4 = new Trigger_Switch__c (Name = 'Activity_Territory_Assignment ', Trigger_Function__c = false);
            Trigger_Switch__c bUtil5 = new Trigger_Switch__c(Name = 'Product Sales Credit', Trigger_Function__c = false);
            Trigger_Switch__c bUtil6 = new Trigger_Switch__c(Name = 'LeadTrigger', Trigger_Function__c = false);
            Trigger_Switch__c bUtil7 = new Trigger_Switch__c (Name = 'OpptyPartner', Trigger_Function__c = false);
            Trigger_Switch__c bUtil8 = new Trigger_Switch__c (Name = 'Contact_Role_Validation', Trigger_Function__c = false);
			Trigger_Switch__c bUtil9 = new Trigger_Switch__c (Name = 'QuoteLineTrigger', Trigger_Function__c = false);
           Trigger_Switch__c bUti20 =  new Trigger_Switch__c (Name = 'Account_Territory_Assignment', Trigger_Function__c = false);


            insert new Credentials__c(BoomiAccountMergeEndPoint__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    BoomiAccountSyncEndPoint__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    BoomiContactSyncEndPoint__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    BoomiLastModifiedUserAlias__c='https://ALV01EDG01dev.quest.com/ws/simple/',
                    TAX_API_Key__c='96389B62-0723-491B-8F25-8FDCAF965745',
                    Tax_Password__c='TAX_WEB_SERVICE',
                    TAX_URL__c='https://stage-api.quest.com/tax/R12UAT?api_key=',
                    Tax_UserName__c='DSG$569a',
                    VAT_API_TOKEN__c='1F9D977C-A976-4423-A570-F107F327013D',
                    VAT_API_URL__c='https://stage-api.quest.com/api/sfdc/getVATs',
                    SalesSupportProfile__c='Sales Rep - Data Protection - IS,Sales Rep - DataProtection,Sales Manager (InsideSales),Quest Support Admin,Quest Sales Rep,Quest Sales Ops,Quest Sales Ops Admin,Quest Sales Manager,Quest Sales Ops Admin,System Administrator',
                    SalesSupportProfile_Ext1__c='Sales Rep (InsideSales),'
            );

            insert new List<Trigger_Switch__c>{
                    bUtil1, bUtil2, bUtil3, bUtil4, bUtil5, bUtil6, bUtil7,bUtil8, bUtil9, bUti20
            };


            ServerUrl__c sURL = new ServerUrl__c(Name = 'cmsURL', ServerUrl__c = 'https://stage-cfm.quest.com');

            ServerUrl__c sURL2 = new ServerUrl__c(Name='OrderPublishToBoomi',ServerUrl__c ='https://stage-cfm.quest.com');
            insert new List<ServerUrl__c>{sURL,sURL2};



            c1 = new Country__c(Name = 'United States', Global_Geographic_Region__c = 'NAM', Active__c = true, Default_User_Organization__c = '84 - United States');
            Country__c c2 = new Country__c(name = 'Canada');
            insert new List<Country__c>{
                    c2, c1
            };

            st = new State__c(Name = 'Texas', Val__c = 'TX', Country__c = c1.id);
            State__c s1 = new State__c(name = 'British Columbia', Country__c = c2.id);
            State__c s2 = new State__c(name = 'California', Country__c = c1.id);
            insert new List<State__c>{
                    st, s1, s2
            };

            Organization_to_OrgID_Mapping__c orgIDMapping1 = new Organization_to_OrgID_Mapping__c(Name='TEST1',CurrencyCode__c='USD',Invoice_Template__c='SonicWall Invoice US USD',Organization__c='SonicWall',Org_Id__c='1384',Payment_Gateway__c='Use Default Gateway',Public_Sector__c='TRUE',Tax_Country__c='United States',Tax_Country_Code__c='US');

            insert new List<Organization_to_OrgID_Mapping__c>{orgIDMapping1};



            resellerPartner = new Account(RecordTypeId = partnerRecordTypeId, Name = 'Reseller', City__c = 'Plano', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-RESELLER', Country__c = c1.id);
            distributorPartner = new Account(RecordTypeId = partnerRecordTypeId, Name = 'Distributor', City__c = 'Plano', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-DISTRIBUTOR', Country__c = c1.id);

            Account acc = new Account();
            acc.name = 'test';

            a = new Account(Name = 'TestAccount', City__c = 'Plano', Phone = '235-345-4564', Zip_Postal_Code__c = '75043', Siebel_Row_Id__c = '1-AX4BC4', Country__c = c1.id, User_Organization__c='84 - United States', Status__c='Approved');
            insert new List<Account>{
                    a, acc,resellerPartner, distributorPartner
            };

            system.debug('account id = ' + a.id);

            con = new Contact();
            con.firstName = 'test';
            con.lastName = 'test';
            con.accountId = acc.Id;

            aContact = new Contact();
            aContact.firstName = 'test';
            aContact.lastName = 'test';
            aContact.Email='testtest@test.com';
            aContact.accountId = a.Id;

            insert new List<Contact>{con,aContact};

            opportunity = new Opportunity(Name = 'TestOpp', Competitor_Status__c='No Competition',StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = a.id);
            oppWithPartner = new Opportunity(Name = 'PartnerOpportunity', StageName = '01 - Prospecting', CloseDate = System.today(), ForecastCategoryName = 'Pipeline', AccountId = a.id);


            insert new list<Opportunity>{
                    opportunity
            };

            System.debug('\n opp=='+opportunity);

            Id priceBookId;
            Pricebook2 customPB = new Pricebook2(Name = 'Custom Pricebook', isActive = true);
            insert customPB;
            for (priceBook2 priceBook : [select ID,Name from Pricebook2]) {
                priceBookId = priceBook.id;
            }
            System.debug('\n priceBookId==' + priceBookId);

            D40_PH_Mapping__c d = new D40_PH_Mapping__c();
            d.Solution_Name__c = 'test';
            insert d;

            Product_Group__c pg = new Product_Group__c();
            pg.name = 'test';
            pg.name__c = 'test';	// <-- in q2cdev2 this is filled in automatically but in DEVPOC it's not, and throwing a required field error
            insert pg;

            Product_Hierarchy__c ph = new Product_Hierarchy__c();
            ph.name = 'test';
            ph.D40_Value__c = d.Id;
            ph.Business_Unit__c = 'Information Management';//'Platform Management';	//Filters solution area
            ph.Solution_Area__c = 'Database Management';//'Microsoft Platform Management';  //Filters product family
            ph.Level2__c = 'Toad Data Point';//'AD Auditing and Compliance - Toad Oracle';			//Product Family, filters product interest
            ph.Level3__c = 'Toad for Data Analysts';//'Auditing for SAP - Toad for Oracle';		//Product Interest
            ph.Product_Group__c = pg.Id;
            ph.Segment__c = 'test';
            ph.assignment_sales_team__c = pg.id;	//LDW q2cp2 needed for renewal oppty / quote assignment
            insert ph;
			Product2TriggerHandler.triggerEnabled=FALSE;
            Product2 prdA = new Product2();
            prdA.Name = 'TestProduct';
            prdA.ProductCode = 'NHOMESRCH' ;
            prdA.isActive = true;
            prdA.Product_Class__c = 'A';
            prdA.Product_Hierarchy__c = ph.id;
            prdA.Family = 'Professional Services';
            //prdA.Default_Delivery_Method__c='Electronic';
            //insert prdA;

            //Product2 prdParent = new Product2(name = 'testParentproduct', family = 'License',Default_Delivery_Method__c='Electronic');
            Product2 prdParent = new Product2(name = 'testParentproduct', family = 'License',ProductCode = 'NHOMESRCH');
	
            //insert prdParent;

            insert new List<Product2>{prdA, prdParent};
			 Product2TriggerHandler.triggerEnabled=TRUE;
            PricebookEntry pe = new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
            //insert pe;
            PricebookEntry pE1 = new PricebookEntry(PriceBook2id = priceBookId, Product2Id = prdA.Id, Isactive=true, UnitPrice=100);
            //insert pe1;

            insert new List<PricebookEntry>{pe, pE1};

			SBQQ.TriggerControl.disable();
            q = new SBQQ__Quote__c (Quote_Name__c = 'TestQuote123Test',
                    Siebel_Row_Id__c = '3000-Test',
                    Quote_Number__c = 'TestQuote123Test',
                    Revision__c = 1,
                    SBQQ__Primary__c = true,
                    SBQQ__Opportunity2__c = opportunity.Id,
                    SBQQ__SalesRep__c = salesUser.id,
                    SBQQ__PricebookId__c = priceBookId,
                    SBQQ__Account__c=a.Id,
                    Bill_To_Account__c = a.id,
                    Ship_To_Account__c = a.id,
                    End_User_Account__c = a.Id,
                    SBQQ__PrimaryContact__c =aContact.Id,
                    End_User_Contact__c = aContact.Id,
                    Bill_To_Contact__c = aContact.Id,
                    Ship_To_Contact__c = aContact.Id,
                    Active__c = true,
                    SBQQ__Status__c='Draft',
                    Status_Siebel__c = 'draft',
                    ApprovalStatus__c = 'Approved',
                    Estimated_Tax__c = null,
                    Oracle_VAT_Status__c = '',
                    Ship_To_Tax_Area_Id__c = '',
                    Bill_To_Oracle_Customer__c = '',
                    VAT_Registration_Number__c = '',
                    Doc_Cloud_Upload_Status__c = false,
                    SBQQ__StartDate__c = Date.today(),
                    PSO_Email__c = true,
                    Account_Region__c = 'NAM',
                    Is_PO_Attached__c = false,
                    Is_Signed_Quote_Attached__c = false,
                    PO_Number__c = '12345',
                    Business_Unit__c = 'Quest'
            );

            insert q;

            //TODO UNCOMMENT
           // qi1 = new SBQQ__QuoteLine__c (SBQQ__Quote__c = q.Id, Delivery_Method__c='Electronic',SBQQ__Product__c = prdA.Id, SBQQ__PricingMethod__c = 'List', SBQQ__Number__c = 1);
            qi1 = new SBQQ__QuoteLine__c (
                    SBQQ__Quote__c = q.Id,
                    SBQQ__Product__c = prdA.Id,
                   // SBQQ__PricingMethod__c = 'List',
                   // SBQQ__Number__c = 1,
                	SBQQ__Quantity__c = 1,
                   Quote_Line_Type__c = 'Professional Services',
                   Scoping_Required__c = true,
                   Delivery_Method2__c='Electronic',
            SBQQ__StartDate__c = Date.today(),
            SBQQ__EndDate__c = date.today().addDays(180)
            );

            insert qi1;
			SBQQ.TriggerControl.enable();
            quoteDoc = new SBQQ__QuoteDocument__c(SBQQ__Quote__c = q.Id);
            insert quoteDoc;

            Group g = new Group(name = 'QDL_PSO_PM_US_West');
            insert g;

            GroupMember gm = new GroupMember(UserOrGroupId = salesUser.Id, GroupId = g.Id);
            insert gm;

            OpportunityTriggerHandler.skipTriggerProcessing = false;
            OpportunityLineItemTriggerHandler.lineitemtrigger = false;

        }

    }
    public static void loadData() {
        List<SBQQ__QuoteDocument__c> lQDocs = [select Id,Name from SBQQ__QuoteDocument__c limit 1];
        quoteDoc = lQDocs != null && !lQDocs.isEmpty() ? lQDocs[0] : null;
/*
List<Lead> leadsList =[select Id,Name,Siebel_Contact_Row_Id__c,Company from Lead limit 1];
l = leadsList != null && !leadsList.isEmpty() ? leadsList[0] : null;
*/
        for (Account acct : [Select Id,Name, Site from Account limit 3]) {

            if (acct.Name == 'TestAccount') {
                a = acct;
            } else if (acct.Name == 'Distributor') {
                distributorPartner = acct;
            } else if (acct.Name == 'Reseller') {
                resellerPartner = acct;
            }

        }
        for (Opportunity myOpp : [select Id,Name,AccountId,Account.Name,stageName,CurrencyIsoCode from Opportunity limit 1]) {
            System.debug('\n 11111===' + myOpp);
            opportunity = myOpp;
            /*
            if (myOpp.Name.containsIgnoreCase('TestOpp')) {

            } else if (myOpp.Name == 'PartnerOpportunity') {
                oppWithPartner = myOpp;
            }*/
        }
        for (Opportunity_Partners__c myOppPartner : [select Id,Name,Partners__c,Partners__r.Name,Opportunity__c,Opportunity__r.Name, Partners__r.Site from Opportunity_Partners__c limit 2]) {
            if (myOppPartner.Partners__r.Name == 'Reseller') {
                //oppParterReseller = myOppPartner;
            } else if (myOppPartner.Partners__r.Name == 'Distributor') {
                //oppParterDistributor = myOppPartner;
            }
        }
        for (SBQQ__Quote__c quote : [
                select id,
                OwnerId,
                RecordTypeId,
                RecordType.Name,
                Name,
                SBQQ__Opportunity2__c,
                SBQQ__Type__c,
                SBQQ__Status__c,
                ApprovalStatus__c,
                CurrencyIsoCode,
                Account_Region__c,
                PO_Number__c,
                Is_PO_Attached__c,
                Is_Signed_Quote_Attached__c,
                Business_Unit__c
                from SBQQ__Quote__c
        ]) {
            q = quote;
        }
        for (SBQQ__QuoteLine__c quoteLine : [Select Id,Name,SBQQ__Product__c,SBQQ__Quote__c from SBQQ__QuoteLine__c limit 1]) {
            qi1 = quoteLine;
        }
        for(Country__c myCountry: [select Id,Name,Active__c from Country__c]){
            c1 = myCountry;
         }
        for(Contact myContact: [select Id,Name,Email,Phone,LastName,FirstName from Contact]){
            con = myContact;
        }

    }
    public static User createTestUser(String fName, String lName, String profileName, Id contactId) {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ', '').replace(':', '').replace('-', '');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;
        Profile p = [SELECT id, Name FROM Profile WHERE Name = :profileName LIMIT 1];
        User tuser = new User(firstname = fName,
                lastName = lName,
                email = uniqueName + '@test' + orgId + '.org',
                Username = uniqueName + '@test' + orgId + '.org',
                EmailEncodingKey = 'ISO-8859-1',
                Alias = uniqueName.substring(18, 23),

                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                ProfileId = p.Id);

        if (contactId != null) {
            tuser.ContactId = contactId;
        }
        return tuser;
    }

    public static List<SBQQ__Quote__c> getTestQuotes() {
        return [
                select id,OwnerId,
                RecordTypeId,
                RecordType.Name,
                Name,
                SBQQ__Opportunity2__c,
                SBQQ__Type__c,
                SBQQ__Status__c,
                ApprovalStatus__c,
                CurrencyIsoCode,
                PSO_Waived__c,
                PSO_Email__c,
                Bill_To_Account__c,
                Ship_To_Account__c,
            	sbqq__account__c,
                Business_Unit__c,
            	Approved__c, bypass_approval__c, bypass_approval_user__c, bypass_approval_date__c
                from SBQQ__Quote__c
        ];
    }

    public static Opportunity getTestOpportunity() {
        return [select Id,Name,AccountId,Account.Name,stageName,CurrencyIsoCode from Opportunity limit 1][0];
    }

    public static Account getTestAccount() {
        return [Select Id,Name, Site from Account where name = 'TestAccount'][0];
    }

    public static Contact getTestContact() {
        return [select Id,Name,Email,Phone,LastName,FirstName from Contact][0];
    }
}