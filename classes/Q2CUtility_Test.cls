/**
 * Created by Quest
 */

/****************************************************************************************************
*                            M O D I F I C A T I O N   L O G                                        *
*****************************************************************************************************
*   Date        Developer   Description                                                             *
*   ----------  ----------- ------------------------------------------------------------------------*
*   2018-10-28  Quest  		Initial Creation                                                        *
*                                                                                                   *
*****************************************************************************************************
*/
/**
* @description Test class for Q2CUtility apex class
* @author Quest
* @date 2018-10-28
*/
@isTest  class Q2CUtility_Test {
    @testSetup  static void testController() {
        Q2CTestDataHelper.testSetup();
    }
    @isTest static void testQ2CUtilityTestPB() {

        Pricebook2 pb1 = new Pricebook2(Name = 'OI NAM USD RETAIL PRICING', isActive = true);
        Pricebook2 pb2 = new Pricebook2(Name = 'OI LATAM RETAIL USD PRICING', isActive = true);
        Pricebook2 pb3 = new Pricebook2(Name = 'OI LATAM MXN RETAIL PRICING', isActive = true);
        Pricebook2 pb4 = new Pricebook2(Name = 'OI LATAM USD ESTORE PRICING', isActive = true);
        Pricebook2 pb5 = new Pricebook2(Name = 'OI MEXICAN PESO PRICE LIST', isActive = true);
        Pricebook2 pb6 = new Pricebook2(Name = 'OI INTL USD RETAIL PRICING', isActive = true);

        Pricebook2 pb7 = new Pricebook2(Name = 'OI EMEA EURO RETAIL PRICING', isActive = true);
        Pricebook2 pb8 = new Pricebook2(Name = 'OI APJ INDIA USD RETAIL PRICING', isActive = true);
        insert new List<Pricebook2>{pb1,pb2,pb3,pb4,pb5,pb6,pb7,pb8};

        Q2CUtility.getPriceBookNameByRegionCurrency('Identity','EMEA','EUR');
        Q2CUtility.getPriceBookNameByRegionCurrency('Identity','APJ','INR');
        Q2CUtility.getPriceBookNameByRegionCurrency('Identity','LATAM','MXN');
        Q2CUtility.getPriceBookNameByRegionCurrency('Identity','LATAM','USD');
        Q2CUtility.getPriceBookNameByRegionCurrency('Identity','LATAM','BZ');
        Q2CUtility.getPriceBookNameByRegionCurrency('Identity','','USD');

    }
    @isTest static void testQ2CUtility() {
        test.startTest();

        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        System.debug('\n opportunity=='+opportunity);

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');


        List<OpportunityContactRole> contactRoles = Q2CUtility.getOpportunityContactRoles(opportunity);
        System.debug('\n contactRoles=='+contactRoles);
        System.assert(contactRoles == null || contactRoles.isEmpty() ,'Contact roles not found.');

        OpportunityContactRole role= Q2CUtility.getPrimaryContactRole(contactRoles);
        
        OpportunityContactRole role2 = Q2CUtility.getPrimaryContactRole(new List<OpportunityContactRole>{
            new OpportunityContactRole(IsPrimary = true)
        });

        Legal_Entity__mdt returnMDT = Q2CUtility.getLegalEntity('Quest','84 - United States');
        System.assert(returnMDT != null,'Matching record is found.');


        String qName = Q2CUtility.createQuoteName(quote,opportunity);
        System.assert(qName != null,'Quote name is generated');

        String retBU = Q2CUtility.getQuoteBusinessUnit('IAM');
        System.assertEquals(retBU,'OneIdentity','Business unit is derived');

        Map<String,Legal_Entity__mdt>  retMap = Q2CUtility.getAllMatchingLegalEntity();
        System.assert(retMap.size() > 0,'all legal entity is retrieved');


        boolean validUser =Q2CUtility.isValidCreateQuoteProfile(UserInfo.getUserId());
        System.assertEquals(validUser,true,'Valid user profile to create quote');

        boolean oppStatus =Q2CUtility.isOppStatusBookedClosedCancelled(opportunity);
        System.assertEquals(oppStatus,false,'Opportunity stage is correct for quote creation');

        boolean quoteValid =Q2CUtility.isQuoteStatusValidForEmail(quote);
        System.assertEquals(quoteValid,false,'Quote status is invalid');

        String retString = Q2CUtility.getEntityNameFromAccount(null);
        System.debug('\n retString=='+retString);
        Account a = [select Id, Country__r.Name from Account where Id=:account.Id];
        String retString2 = Q2CUtility.getEntityNameFromAccount(a);

        List<PSO_User_Group_Assignment__mdt> ret = Q2CUtility.getAllPSOGroupAssignments();
        List<PSO_User_Group_Assignment__mdt> matchedGroups = Q2CUtility.getMatchingPSOUserGroup(ret,'NAM',new Set<String>{'Platform Management'},'US East');
        List<PSO_User_Group_Assignment__mdt> matchedGroupsNoMatch = Q2CUtility.getMatchingPSOUserGroup(ret,'ABC',new Set<String>{'ABC'},'ABC');

        boolean retFlag = Q2CUtility.isUserFromSalesSupportTeam();

        boolean retOrderFlag= Q2CUtility.oracleOrderTypeValidation(new Order(), new SBQQ__Quote__c());


        boolean webQuoteValid =Q2CUtility.isQuoteValidForWebQuoteOrder(quote);
        System.assertEquals(webQuoteValid,false,'Quote is invalid');

        List<Case> newCases = Q2CUtility.createCaseForOrderCreation(new List<SBQQ__Quote__c>{quote});
        System.assertEquals(newCases.size(), 1,'No case is created');

        List<Opportunity_Partners__c> opportunityPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.assertEquals(opportunityPartners.size(), 0,'No partners available');

        Legal_Entity__mdt legalEntity  = Q2CUtility.getMatchingLegalEntity('84 - United States');
        System.assert(legalEntity != null,'Matching entity is found');

        Q2CUtility.getOracleOrderTypeMap();
        Q2CUtility.getInactivateQuoteBatchQuery();
        Q2CUtility.processInactivateQuoteBatch(new List<SBQQ__Quote__c>{new SBQQ__Quote__c()});
        
        test.stopTest();
    }
    @isTest static void testQ2CUtilityOppPartners() {
        test.startTest();

        Q2CTestDataHelper.loadData();
        SBQQ__Quote__c quote= Q2CTestDataHelper.q;
        Account account =Q2CTestDataHelper.a;
        Opportunity opportunity =Q2CTestDataHelper.opportunity;
        System.debug('\n opportunity=='+opportunity);

        System.assert(quote != null && quote.Id != null,'A quote record is created');
        System.assert(account != null && account.Id != null,'An account record is created');
        System.assert(opportunity != null && opportunity.Id != null,'An opportunity record is created');

        Account resellerPartner = Q2CTestDataHelper.resellerPartner;

        Opportunity_Partners__c oppParterReseller = new Opportunity_Partners__c(Opportunity__c=opportunity.Id,Partners__c=resellerPartner.Id,Partner_Role__c='Reseller',Primary__c=true);
        insert new List<Opportunity_Partners__c>{oppParterReseller};

        List<Opportunity_Partners__c> opportunityPartners = Q2CUtility.getOpportunityPartners(opportunity);
        System.assert(opportunityPartners != null && opportunityPartners.size() > 0,'Opportunity partners are found.');
        System.assertEquals(opportunityPartners.size(), 1,'One partner available');

        Account retAccount = Q2CUtility.getPartnerBillToAccount(oppParterReseller);
        System.assert(retAccount == null,'Reseller account is not found.');

        Opportunity_Partners__c reselPartner = Q2CUtility.getResellerPartner(opportunityPartners);
        System.assert(reselPartner != null,'Reseller partner is found.');

        Opportunity_Partners__c primReselPartner = Q2CUtility.getPrimaryResellerPartner(opportunityPartners);
        System.assert(primReselPartner != null,'Reseller primary partner is found.');


        Opportunity_Partners__c primDistPartner = Q2CUtility.getDistributorPartner(opportunityPartners);
        System.assert(primDistPartner == null,'Distributor partner is not found.');

        boolean directSales = Q2CUtility.isDirectSalesMotion(opportunityPartners);
        System.assert(directSales ==false,'Direct sales opportunity.');

        boolean tier2Sales = Q2CUtility.isTier2SalesMotion(opportunityPartners);
        System.assert(tier2Sales ==true,'Tier2 sales opportunity.');

        boolean tier3Sales = Q2CUtility.isTier3SalesMotion(opportunityPartners);
        System.assert(tier3Sales ==false,'Tier3 sales opportunity.');


        Q2CUtility.getMatchingQuoteProcessMDT(quote);
        List<RecordType> rTypes = Q2CUtility.getAllQuoteRecordTypes();
        Q2CUtility.getQuoteRecordTypeIdByName('Quote',rTypes);

        Legal_Entity__mdt retMDT = Q2CUtility.getMatchingLegalEntity('84 - United States');
        System.assert(retMDT !=null,'Legal entity metadata found.');

        Q2CUtility.getRemainderPartner(new List<Opportunity_Partners__c>{new Opportunity_Partners__c(Partner_Role__c = 'Reseller')});
        /*
        //retAccount = Q2CUtility.getPartnerBillToAccount(oppPartDistributor);

        OpportunityContactRole contactRole = Q2CUtility.getPrimaryContactRole(contactRoles);

        boolean diretSales = Q2CUtility.isDirectSalesMotion(oppPartners);
        System.assert(diretSales ==true,'Direct sale opportunity.');

        boolean tier2Sales = Q2CUtility.isTier2SalesMotion(oppPartners);
        boolean tier3Sales = Q2CUtility.isTier3SalesMotion(oppPartners);


        Opportunity_Partners__c distPartner = Q2CUtility.getDistributorPartner(oppPartners);


*/


        test.stopTest();
    }
}