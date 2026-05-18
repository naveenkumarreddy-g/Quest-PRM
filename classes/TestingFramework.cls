public class TestingFramework {
    public static Lead l;
    public static Account a;
    public static Account distributorPartner;
    public static Account resellerPartner;
    public static Contact c;
    public static Country__C c1;
    public static State__c st;
    public static Opportunity opp;
    public static Opportunity oppWithPartner;
    public static Opportunity_Partners__c oppParterReseller;
    public static Opportunity_Partners__c oppParterDistributor;
    public static SBQQ__Quote__c q;
    public static SBQQ__QuoteDocument__c quoteDoc;
    public static SBQQ__QuoteLine__c  qi1;
    public static echosign_dev1__SIGN_Agreement__c  agreement;
    public static Attachment myAttachment{get;set;}
    public static string fileName{get;set;}
    public static Blob fileBody{get;set;}
    public static User salesUser;
    static {
        initialize();
    }
    public static void initialize() {
        
    }
    public static void testSetup() {
        
        salesUser = TestGenerateData.createUser();
        
        Trigger_Switch__c  bUtil1 = new Trigger_Switch__c (Name='OpportunityHandler ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil2 = new Trigger_Switch__c (Name='TaskBeforeSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil3 = new Trigger_Switch__c (Name='TaskAfterSwitch ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil4 = new Trigger_Switch__c (Name='Activity_Territory_Assignment ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil5 = new Trigger_Switch__c(Name='Product Sales Credit',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil6 = new Trigger_Switch__c(Name='LeadTrigger',Trigger_Function__c =false);
        Trigger_Switch__c  bUtil7 = new Trigger_Switch__c (Name='OpptyPartner ',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil8 = new Trigger_Switch__c (Name='Contact_Role_Validation',Trigger_Function__c  =false);
        Trigger_Switch__c  bUtil9 = new Trigger_Switch__c (Name='QuoteLineTrigger',Trigger_Function__c  =true);
        
        insert new List<Trigger_Switch__c>{bUtil1,bUtil2,bUtil3,bUtil4,bUtil5,bUtil6, bUtil7,bUtil8,bUtil9};
        
        ServerUrl__c sURL = new ServerUrl__c(Name='cmsURL',ServerUrl__c ='https://stage-cfm.quest.com');
        insert new List<ServerUrl__c>{sURL};
            
        c1=new Country__c(Name='United States',Active__c=true);
        Country__c c2 = new Country__c(name='Canada');
        insert new List<Country__c>{c2,c1};
        
        st=new State__c(Name='Texas',Val__c='TX',Country__c=c1.id);
        State__c s1 = new State__c(name = 'British Columbia',Country__c=c2.id);
        State__c s2 = new State__c(name = 'California',Country__c=c1.id);
        insert new List<State__c>{st,s1,s2};

        id partnerRecordTypeId = Sobjecttype.Account.getRecordTypeInfosByName().get('Partner Account Record Type').getRecordTypeId();


        resellerPartner =new Account(RecordTypeId=partnerRecordTypeId,Name='Reseller',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-RESELLER',Country__c=c1.id);
        distributorPartner =new Account(RecordTypeId=partnerRecordTypeId,Name='Distributor',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-DISTRIBUTOR',Country__c=c1.id);


        a=new Account(Name='TestAccount',City__c='Plano',Phone='235-345-4564',Zip_Postal_Code__c='75043',Siebel_Row_Id__c='1-AX4BC4',Country__c=c1.id);
        insert new List<Account>{a,resellerPartner,distributorPartner};


        Account acc = new Account();
        acc.name = 'test';


        insert acc;
        
        Contact con = new Contact();
        con.firstName = 'test';
        con.lastName = 'test';
        con.accountId = acc.Id;
        insert con;
        
        OpportunityTriggerHandler.skipTriggerProcessing = true;
        opp=new Opportunity(Name='TestOpp',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id);
        oppWithPartner=new Opportunity(Name='PartnerOpportunity',StageName='01 - Prospecting',CloseDate=System.today(),ForecastCategoryName='Pipeline',AccountId=a.id);

        insert new list<Opportunity> {opp,oppWithPartner};
        OpportunityTriggerHandler.skipTriggerProcessing = false;
        
        Opportunity o = new Opportunity();
        o.name = 'test';
        o.stageName = '01 - Prospecting';
        o.Type = 'License';
        o.accountId = acc.Id;
        o.Type = 'Subscription';
        o.closeDate = system.today().addDays(14);
        o.amount = 1000;

        insert o;


        oppParterReseller = new Opportunity_Partners__c(Opportunity__c=oppWithPartner.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Reseller',Primary__c=true);
        oppParterDistributor = new Opportunity_Partners__c(Opportunity__c=oppWithPartner.Id,Partners__c=distributorPartner.Id,Partner_Role__c='Distributor',Primary__c=false);

        Id priceBookId;
        //List<Pricebook2> lPB = [select ID from Pricebook2 where IsStandard = TRUE];
        //update lPB;
        Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert customPB;
        for(priceBook2 priceBook : [select ID,Name from Pricebook2 ]){
            priceBookId = priceBook.id;
        }
        System.debug('\n priceBookId=='+priceBookId);
        Product2 prdParent = new Product2(name='testParentproduct',family='License');
        insert prdParent;
        
        q = new SBQQ__Quote__c (
            Quote_Name__c = 'TestQuote123Test',
            Siebel_Row_Id__c='3000-Test',
            Quote_Number__c = 'TestQuote123Test',
            Revision__c= 1, 
            SBQQ__Primary__c = true,
            SBQQ__Opportunity2__c= opp.Id,
            SBQQ__Account__c = acc.Id,
            SBQQ__SalesRep__c=salesUser.id,
            Bill_To_Account__c=acc.id,
            Ship_To_Account__c=acc.id,
            Active__c=true,
            Status_Siebel__c='draft',
            ApprovalStatus__c='Approved',
            Estimated_Tax__c=null,
            Oracle_VAT_Status__c='',
            Ship_To_Tax_Area_Id__c='',
            Bill_To_Oracle_Customer__c='',
            VAT_Registration_Number__c='',
            Doc_Cloud_Upload_Status__c=false,
            SBQQ__PrimaryContact__c = con.id,
            SBQQ__StartDate__c=Date.today(),
            Bill_To_Contact__c = con.id,
            Ship_To_Contact__c = con.id,
            End_User_Account__c = acc.id,
            End_User_Contact__c = con.id
        );
        
        insert q;
        
        qi1 = new SBQQ__QuoteLine__c (SBQQ__Quote__c=q.Id,SBQQ__Product__c=prdParent.Id, SBQQ__PricingMethod__c='List',SBQQ__Number__c = 1, SBQQ__Quantity__c=1);
        insert qi1;        
    }

    public static void loadData() {
        List<SBQQ__QuoteDocument__c> lQDocs =[select Id,Name from SBQQ__QuoteDocument__c limit 1];
        quoteDoc = lQDocs != null && !lQDocs.isEmpty() ? lQDocs[0] : null;

        for(Account acct : [Select Id,Name, Site from Account limit 3]){

            if(acct.Name=='TestAccount'){
                a =acct;
            }else if(acct.Name=='Distributor'){
                distributorPartner=acct;
            }else if(acct.Name=='Reseller'){
                resellerPartner=acct;
            }

        }
        for(Opportunity myOpp:[select Id,Name,AccountId,Account.Name,stageName from Opportunity limit 2]){
            System.debug('\n 11111==='+myOpp);
            if(myOpp.Name=='TestOpp'){
                opp = myOpp;
            }else if(myOpp.Name=='PartnerOpportunity'){
                oppWithPartner = myOpp;
            }
        }
        for(Opportunity_Partners__c myOppPartner :[select Id,Name,Partners__c,Partners__r.Name,Opportunity__c,Opportunity__r.Name, Partners__r.Site from Opportunity_Partners__c limit 2]){
            if(myOppPartner.Partners__r.Name=='Reseller'){
                oppParterReseller = myOppPartner;
            }else if(myOppPartner.Partners__r.Name=='Distributor'){
                oppParterDistributor = myOppPartner;
            }
        }
        for(SBQQ__Quote__c quote:[select id,Name,SBQQ__Opportunity2__c,SBQQ__Type__c,SBQQ__Status__c,ApprovalStatus__c from SBQQ__Quote__c]){
            q = quote;
        }
        for(SBQQ__QuoteLine__c quoteLine : [Select Id,Name,SBQQ__Product__c,SBQQ__Quote__c from SBQQ__QuoteLine__c limit 1]){
            qi1 = quoteLine;
        }
    }

    public static User createTestUser(String fName, String lName,String profileName,Id contactId) {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));
        String uniqueName = orgId + dateString + randomInt;
        Profile p=[SELECT id, Name FROM Profile WHERE Name=:profileName LIMIT 1];
        User tuser = new User(  firstname = fName,
                              lastName = lName,
                              email = uniqueName + '@test' + orgId + '.org',
                              Username = uniqueName + '@test' + orgId + '.org',
                              EmailEncodingKey = 'ISO-8859-1',
                              Alias = uniqueName.substring(18, 23),
                              
                              TimeZoneSidKey = 'America/Los_Angeles',
                              LocaleSidKey = 'en_US',
                              LanguageLocaleKey = 'en_US',
                              ProfileId = p.Id);
        
        if(contactId != null){
            tuser.ContactId = contactId;
        }
        return tuser;
    }
}