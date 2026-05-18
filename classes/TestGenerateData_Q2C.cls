// LDW 5/1519:  I don't know what our common test data generator is going to be but I'm tired of updating multiple of my classes with identical
// 				logic to create test quote and quote line.
@isTest
public class TestGenerateData_Q2C 
{

    public static map<string, map<string, list<string>>> buMap = null;
    public static map<object, list<string>> qpfMap = null;
    
    public static Trigger_Switch__c createTriggerSwitch(string theName, boolean isOn)
    {
        Trigger_Switch__c settings = Trigger_Switch__c.getInstance(theName);
        
        if(settings == null) {
            settings = new Trigger_Switch__c(Name = theName, Trigger_Function__c = isOn );
        }

        return settings;
    }
    
    public static Country__c createCountry(string country)
    {
        return new Country__c(Name = country, active__c = true);
    }
    public static state__c createState(string state, id country)
    {
        return new State__c(name = state, country__c = country);            
    }
    
    public static Account createAccount(string acctName, string addr, string city, id state, string zip, id country, string siebelId)
    {
        id rtDefault = Schema.SObjectType.Account.RecordTypeInfosByName.get('Default Account Record Type').RecordTypeId;

        
        Account a =new Account(Name = acctName, Phone = '405-555-1212', Siebel_Row_Id__c = siebelId, Type = 'Commercial', recordtypeid = rtDefault,
                               Street__c = addr, City__c = city, state__c = state, Zip_Postal_Code__c = zip, Country__c = country);

		return a;        
    }
    
    public static Account createPartner(string acctName, string addr, string city, id state, string zip, id country, string siebelId, string partnerLevel, string theType)
    {
        id rtPartner = Schema.SObjectType.Account.RecordTypeInfosByName.get('Partner Account Record Type').RecordTypeId;
        
        Account a =new Account(Name = acctName, Phone = '405-555-1212', Siebel_Row_Id__c = siebelId, Type = thetype, recordtypeid = rtPartner, Partner_Level__c = partnerLevel,
                               Street__c = addr, City__c = city, state__c = state, Zip_Postal_Code__c = zip, Country__c = country);

		return a;        
    }
    
    public static Contact createContact(string fName, string lName, id acctId)
    {
        return new Contact(FirstName = fName, LastName = lName, AccountId = acctId);
    }
    
    public static Opportunity createOpportunity(string oppName, Id acctId)
    {
        return new Opportunity(Name = oppName, AccountId = acctId, CloseDate = system.today().addDays(14), StageName = '01 - Prospecting');
    }    
    public static Opportunity createDealRegOpportunity(string oppName, id acctId)
    {
        Opportunity o = createOpportunity(oppName, acctId);
        o.rvpe__IsDealRegistration__c = true;
        return o;
    }
    
    public static Pricebook2 createPricebook(string pbName, string curCode, boolean active, boolean hidden)
    {
        return new Pricebook2(name = pbName, CurrencyIsoCode = curCode, isActive = active, hidden__c = hidden);
    }
    
	public static SBQQ__Quote__c createCPQQuote(id opptyId, id enduserId, id partnerid, id distiId, id contactId, string status, 
                                                id billAcctId, id billContactId, id shipAcctId, id shipContactId, id euAcctId, id euContactId, 
                                                id pricebookId, boolean primary)
    {
        return new SBQQ__Quote__c(sbqq__opportunity2__c = opptyId,
                                  SBQQ__Account__c = endUserId,
                                  sbqq__partner__c = partnerId,
                                  SBQQ__Distributor__c = distiId,
                                  SBQQ__PrimaryContact__c = contactId,
                                  SBQQ__Status__c = status,
                                  Bill_To_Account__c = enduserid,
                                  Bill_To_Contact__c = contactId,
                                  Ship_To_Account__c = enduserid,
                                  Ship_To_Contact__c = contactid,
                                  End_User_Account__c = enduserid,
                                  End_User_Contact__c = contactid,
                                  SBQQ__StartDate__c = Date.today(),
                                  SBQQ__PricebookId__c = pricebookId,
                                  SBQQ__Primary__c = primary);
        
    }
    
    //LDW Q2CP2 assignment sales team is now required on product hierarchy for renewal oppty/quote assignment
    public static Product_Hierarchy__c createProductHierarchy(integer iBU, integer iSA, integer iPF, integer iPI, string sName, string sSeg, string sGroup, id assignTeam)
    {
        if (buMap == null)
            buMap = utils.getThreeLevelPicklist(Product_Hierarchy__c.Solution_Area__c, Product_Hierarchy__c.Level2__c);
        if (qpfMap == null)
            qpfMap = utils.getDependentPicklistValues(Product_Hierarchy__c.level3__c);

        if (buMap.containskey('NON-DSG'))
            buMap.remove('NON-DSG');

        
        string bu = TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, iBU);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, iSA);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, iPF);
        string pi = TestGenerateData_Q2C.getProductInterestByPosition(qpfMap, pf, iPI);
        if (pi.endsWith('BT')) pi = TestGenerateData_Q2C.getProductInterestByPosition(qpfMap, pf, iPI+1); // not sure why these binary tree entries throw errors
        system.debug('*** ldw createPH - bu = ' + bu + ', sa = ' + sa + ', pf = ' + pf + ', pi = ' + pi);
        return TestGenerateData_Q2C.createProductHierarchy(sName, sSeg, bu, sa, pf, pi, sGroup, assignTeam);
    }
    public static Product_Hierarchy__c createProductHierarchy(string sBU, integer iSA, integer iPF, integer iPI, string sName, string sSeg, string sGroup, id assignTeam)
    {
        if (buMap == null)
            buMap = utils.getThreeLevelPicklist(Product_Hierarchy__c.Solution_Area__c, Product_Hierarchy__c.Level2__c);
        if (qpfMap == null)
            qpfMap = utils.getDependentPicklistValues(Product_Hierarchy__c.level3__c);

        if (buMap.containskey('NON-DSG'))
            buMap.remove('NON-DSG');

        string bu = sBU;	//TestGenerateData_Q2C.getBusinessUnitByPosition(buMap, iBU);
        string sa = TestGenerateData_Q2C.getSolutionAreaByPosition(buMap, bu, iSA);
        string pf = TestGenerateData_Q2C.getQuestProductFamilyByPosition(buMap, bu, sa, iPF);
        string pi = TestGenerateData_Q2C.getProductInterestByPosition(qpfMap, pf, iPI);
        if (pi.endsWith('BT')) pi = TestGenerateData_Q2C.getProductInterestByPosition(qpfMap, pf, iPI+1); // not sure why these binary tree entries throw errors
        system.debug('*** ldw createPH - bu = ' + bu + ', sa = ' + sa + ', pf = ' + pf + ', pi = ' + pi);
        return TestGenerateData_Q2C.createProductHierarchy(sName, sSeg, bu, sa, pf, pi, sGroup, assignTeam);
    }
    
    private static Product_Hierarchy__c createProductHierarchy(string hName, string segment, string bu, string sa, string pf, string pi, string pg, id assignTeam)
    {
            return new Product_Hierarchy__c(Name = hName, Business_Unit__c = bu, solution_Area__c = sa, 
                                            level2__c = pf, level3__c = pi, product_group__c = pg, Segment__c = hName, assignment_sales_team__c = assignTeam);
    }

	public static Product2 createProduct(string prdName, string prdCode, string prdClass, id prodHierarchyId, string prdFamily, string discountEx)
    {
        //License, Maintenance, Professional Services, Subscription
        //A, B, C, D, E, F, G
        return new Product2(Name = prdName, ProductCode = prdName , isActive = true, special_discount_exception__c = discountEx,
                            Product_Class__c = prdClass, Product_Hierarchy__c = prodHierarchyId, Family = prdFamily);
    }
    
    public static PricebookEntry createStandardPricebookEntry(id productId, decimal price)
    {
        return new PricebookEntry(PriceBook2id = Test.getStandardPricebookId(), Product2Id = productId, Isactive = true, UnitPrice = price);
    }
    public static PricebookEntry createCustomPricebookEntry(id pricebookId, id productId, decimal price)
    {
        return new PricebookEntry(PriceBook2id = pricebookId, Product2Id = productId, Isactive = true, UnitPrice = price);
    }
    
    public static SBQQ__QuoteLine__c createQuoteLine(id quoteId, id productId, integer qty)
    {
        return new SBQQ__QuoteLine__c(sbqq__quote__c = quoteId, SBQQ__Product__c = productId, SBQQ__Quantity__c = 1);
    }    
    
    public static string getBusinessUnitByPosition(map<string, map<string, list<string>>> buMap, integer index)
    {
        integer ct = 0;
        for (string s : buMap.keyset())
        {
            if (ct == index) return s;
            else ct ++;
        }
        return '';
    } 
    public static string getSolutionAreaByPosition(map<string, map<string, list<string>>> buMap, string bu, integer index)
    {
        if (buMap.containskey(bu))
        {
            integer ct = 0;
            for (string s : buMap.get(bu).keyset())
            {
                if (ct == index) return s;
                else ct ++;
            }
        }
        
        return '';
    }
    public static string getQuestProductFamilyByPosition(map<string, map<string, list<string>>> buMap, string bu, string sa, integer index)
    {
        if (buMap.containsKey(bu) && buMap.get(bu).containsKey(sa))
        {
            integer ct = 0;
            for (string s : buMap.get(bu).get(sa))
            {
                if (ct == index) return s;
                else ct ++;
            }
        }
        
        return '';
    }
    public static string getProductInterestByPosition(map<object, List<string>> qpfMap, string qpf, integer index)
    {
        if (qpfMap.containsKey(qpf))
        {
            integer ct = 0;
            for (string s : qpfMap.get(qpf))
            {
                if (ct == index) return s;
                else ct ++;
            }
        }
        
        return '';
    }
     
}