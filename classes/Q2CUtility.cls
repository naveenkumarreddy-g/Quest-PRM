public class Q2CUtility {

    public static List<Case> createCaseForOrderCreation(List<SBQQ__Quote__c> quotes) {

        List<Case> cases = new List<Case>();

        //CRMEHMT-1014 LDW 11/1/22 renaming record type
        Id oeOrderRtId = Sobjecttype.Case.getRecordTypeInfosByName().get('Order Management').getRecordTypeId(); 

        AssignmentRule AR = new AssignmentRule();
        AR = [select id from AssignmentRule where SobjectType = 'Case' and Active = true limit 1];
        Database.DMLOptions dmlOpts = new Database.DMLOptions();
        dmlOpts.assignmentRuleHeader.assignmentRuleId= AR.id;

        for (SBQQ__Quote__c quote : quotes) {
            Case c = new Case();
            c.recordTypeId = oeOrderRtId;
            c.Status = 'New';
            c.Quote__c = quote.Id;
            c.Opportunity__c = quote.SBQQ__Opportunity2__c;
            c.Origin = 'Quote';
            c.Subject = 'Quote: '+quote.Name+' ready for order processing';
            c.setOptions(dmlOpts);
            c.Region__c = ((quote.Account_Region__c == 'NAM' || quote.Account_Region__c == 'Unspecified') ? 'NOAM' : quote.Account_Region__c );

            if((quote.PO_Number__c == '' || quote.PO_Number__c == null) || quote.Is_PO_Attached__c == false || quote.Is_Signed_Quote_Attached__c == false) {
                c.Description = 'The Quote has no PO or Signed Quote attached';
            }

            cases.add(c);
        }

        return cases;

    }
    public static List<Opportunity_Partners__c> getOpportunityPartners(Opportunity opp) {
        List<Opportunity_Partners__c> oppPartnerList;
        if (opp != null) {
            //LDW 3/30/21 BKFX-770 - create quote looks at all oppty partners to see if quote should be channel, rather than
            //			just pulling quote primary partner & quote distributor & oppty RTM from the oppty.  Oppty partners
            //			can now include referral & influencer & distributor but those can never be primary.  if oppty has
            //			referral or influencer it's still a direct deal.
            oppPartnerList = [select id,Partner_Role__c,Partners__c,Partners__r.Name,Partners__r.Country__c,Partners__r.Site,
                              		Partners__r.User_Organization__c,Opportunity__c,Partner_Tier__c,Primary__c,
                              		PSO_Partner_Amount_Under_Purchased__c,PSO_Partner_Model__c 
                              from Opportunity_Partners__c where Opportunity__c = :opp.Id and Partners__c != null
                             and partner_role__c not in ('Referral', 'Influencer')];
        }

        return oppPartnerList;
    }
    public static Account getPartnerBillToAccount(Opportunity_Partners__c oppPartner) {
        Account partnerBillToAccount;

        if (oppPartner != null) {
            String partnerSite = oppPartner.Partners__r.Site;
            String partnerName = oppPartner.Partners__r.Name;
            String partnerCountryId = oppPartner.Partners__r.Country__c;
            String accountSite = partnerSite != null ? partnerSite.replaceFirst('P_', '') : null;


            List<Account> billToAccounts
                    = [select Id,Name,User_Organization__c from Account where Name = :partnerName And Site = :accountSite AND Type = 'Commercial' and RecordType.Name = 'Default Account Record Type' limit 1];

            if(billToAccounts == null || billToAccounts.size() == 0){
                billToAccounts
                        = [select Id,Name,User_Organization__c from Account where Name = :partnerName And Country__c = :partnerCountryId AND status__c ='Interfaced' AND Type = 'Commercial' and RecordType.Name = 'Default Account Record Type' limit 1];
            }
            if(billToAccounts == null || billToAccounts.size() == 0){
                billToAccounts
                        = [select Id,Name,User_Organization__c from Account where Name = :partnerName And Country__c = :partnerCountryId AND status__c ='Approved' AND Type = 'Commercial' and RecordType.Name = 'Default Account Record Type' limit 1];
            }
            if(billToAccounts == null || billToAccounts.size() == 0){
                billToAccounts
                        = [select Id,Name,User_Organization__c from Account where Name = :partnerName And Country__c = :partnerCountryId AND status__c ='Under Review' AND Type = 'Commercial' and RecordType.Name = 'Default Account Record Type' limit 1];
            }
            system.debug('GK: Bill To Account'+billToAccounts + ', Bill to size'+ billToAccounts.size());
            partnerBillToAccount = billToAccounts != null && !billToAccounts.isEmpty() ? billToAccounts[0] : null;
        }
        return partnerBillToAccount;
    }
    public static List<OpportunityContactRole> getOpportunityContactRoles(Opportunity opp) {
        List<OpportunityContactRole> oppContactRolesList;
        if (opp != null) {
            oppContactRolesList = [select Id,OpportunityId,ContactId,Contact.AccountId,Role,IsPrimary from OpportunityContactRole where OpportunityId = :opp.Id];
        }

        return oppContactRolesList;
    }

    public static OpportunityContactRole getPrimaryContactRole(List<OpportunityContactRole> oppContactRolesList) {
        OpportunityContactRole oppContactRole = new OpportunityContactRole();
        if (oppContactRolesList != null && !oppContactRolesList.isEmpty()) {
            for (OpportunityContactRole contactRole : oppContactRolesList) {
                if (contactRole.IsPrimary) {
                    oppContactRole = contactRole;
                    break;
                }
            }
        }

        return oppContactRole;
    }

    public static String getEntityNameFromAccount(Account acct) {
        
        String entityName = (acct != null && acct.Country__c != null) ? acct.Country__r.Name : 'US';

        if (entityName == 'US' || entityName == 'USA') {
            entityName = 'United States';
        } else if (entityName == 'JP' || entityName == 'JAP') {
            entityName = 'Japan';
        } else if (entityName == 'CA') {
            entityName = 'Canada';
        } else if (entityName == 'PS') {
            entityName = 'Public Sector';
        } else if (entityName == 'IE') {
            entityName = 'International';
        } else if (entityName == 'CN') {
            entityName = 'China';
        } else if (entityName == 'MX') {
            entityName = 'Mexico';
        } else {
            entityName = 'United States';
        }


        return entityName;
    }

    public static Map<String, Legal_Entity__mdt> getAllMatchingLegalEntity() {
        Map<String, Legal_Entity__mdt> returnEntity = new Map<String, Legal_Entity__mdt>();

        String mapKey;
        
        for (Legal_Entity__mdt legalEntity : [SELECT MasterLabel,Label, Type__c,QualifiedApiName, Corresponding_QuestOrg__c, Org_Id__c,Entity__c,Legal_Company_Name__c,Short_Entity_Code__c,Address__c FROM Legal_Entity__mdt]) {
            
            mapKey = legalEntity.Type__c + '-' + legalEntity.Corresponding_QuestOrg__c;
            mapKey = mapKey != null ? mapKey.replaceAll(' ', '') : null;

            returnEntity.put(mapKey, legalEntity);

        }
        System.debug('\n returnEntity==' + returnEntity);

        return returnEntity;
    }
    public static Legal_Entity__mdt getLegalEntity(String userCompany, String userOrganization) {

        Legal_Entity__mdt returnEntity;
        if (userOrganization == null || userCompany == null) {
            return returnEntity;
        }

        for (Legal_Entity__mdt legalEntity : [SELECT MasterLabel, Label,Type__c,QualifiedApiName, Corresponding_QuestOrg__c, Org_Id__c,Entity__c,Legal_Company_Name__c,Short_Entity_Code__c,Address__c FROM Legal_Entity__mdt where Type__c = :userCompany AND Corresponding_QuestOrg__c = :userOrganization]) {
            returnEntity = legalEntity;
            break;
        }
        if (returnEntity == null) {
            returnEntity = [SELECT MasterLabel,Label, Type__c,QualifiedApiName, Corresponding_QuestOrg__c, Org_Id__c,Entity__c,Legal_Company_Name__c,Short_Entity_Code__c,Address__c FROM Legal_Entity__mdt where MasterLabel = '84 - United States' limit 1];
        }
        return returnEntity;
    }
    public static Legal_Entity__mdt getMatchingLegalEntity(String userOrganization) {
        Legal_Entity__mdt returnEntity;
        if (userOrganization == null) {
            return returnEntity;
        }

        for (Legal_Entity__mdt legalEntity : [SELECT MasterLabel, Label,Type__c,QualifiedApiName, Corresponding_QuestOrg__c, Org_Id__c,Entity__c,Legal_Company_Name__c,Short_Entity_Code__c,Address__c FROM Legal_Entity__mdt]) {
            System.debug(legalEntity.MasterLabel + '-' + legalEntity.QualifiedApiName);
            if (legalEntity.MasterLabel.containsIgnoreCase(userOrganization)) {
                returnEntity = legalEntity;
                break;
            }
        }
        if (returnEntity == null) {
            returnEntity = [SELECT MasterLabel, Label,Type__c,QualifiedApiName, Corresponding_QuestOrg__c, Org_Id__c,Entity__c,Legal_Company_Name__c,Short_Entity_Code__c,Address__c FROM Legal_Entity__mdt where MasterLabel = '84 - United States' limit 1];
        }
        return returnEntity;
    }
    public static List<PSO_User_Group_Assignment__mdt> getAllPSOGroupAssignments() {
        System.debug('\n getAllPSOGroupAssignments==');
        List<PSO_User_Group_Assignment__mdt> returnEntity = [SELECT MasterLabel, Label,QualifiedApiName, Default__c,BusinessUnit__c,ContactEmailAddress__c,DistributionList__c,Region__c,RegionalSegment__c FROM PSO_User_Group_Assignment__mdt];

        return returnEntity;
    }

    public static List<PSO_User_Group_Assignment__mdt> getMatchingPSOUserGroup(List<PSO_User_Group_Assignment__mdt> allPSOGroupAssignments, String region, Set<String> businessUnits, String regionalSegment) {
        List<PSO_User_Group_Assignment__mdt> returnEntities = new List<PSO_User_Group_Assignment__mdt>();
        PSO_User_Group_Assignment__mdt returnEntity;
        if (region == null || businessUnits == null || regionalSegment == null) {
            return returnEntities;
        }


        for (String businessUnit : businessUnits) {
            String inputKey = region + '-' + businessUnit + '-' + regionalSegment;
            inputKey = inputKey.toUpperCase();

            for (PSO_User_Group_Assignment__mdt entity : allPSOGroupAssignments) {
                System.debug(entity.Region__c + '-' + entity.BusinessUnit__c + '-' + entity.RegionalSegment__c);
                String psoKey = entity.Region__c + '-' + entity.BusinessUnit__c + '-' + entity.RegionalSegment__c;
                psoKey = psoKey.toUpperCase();

                if (psoKey.containsIgnoreCase(inputKey)) {
                    returnEntities.add(entity);
                    break;
                }
            }
        }

        if (returnEntities.isEmpty()) {
            returnEntity = [SELECT MasterLabel, Label,QualifiedApiName, Default__c,BusinessUnit__c,ContactEmailAddress__c,DistributionList__c,Region__c,RegionalSegment__c FROM PSO_User_Group_Assignment__mdt where Default__c = true limit 1];
            returnEntities.add(returnEntity);
        }
        return returnEntities;
    }

    public static String getQuoteBusinessUnit(String userBusinessUnit) {
        String businessUnit;
        if (userBusinessUnit != null && (userBusinessUnit.toUpperCase() == 'IAM' ||
                userBusinessUnit.toUpperCase().containsIgnoreCase('ONE IDENTITY') ||
                userBusinessUnit.toUpperCase().containsIgnoreCase('IDENTITY') ||
                userBusinessUnit.toUpperCase().containsIgnoreCase('AND SECURITY MANAGEMENT'))) {
            businessUnit = 'OneIdentity';
        } else {
            businessUnit = 'Quest';
        }

        return businessUnit;
    }
    public static Pricebook2 getPriceBookNameByRegionCurrency(String quoteBusinessUnit,String accountRegion ,String oppCurrencyIsoCode) {
        Pricebook2 pricebook2s;
        //String accountRegion = opportunity.Account.Global_Geographic_Region__c;
        String priceBookName= quoteBusinessUnit != null && quoteBusinessUnit.containsIgnoreCase('Identity') ? 'OI ' :'';
        String priceBookName2= quoteBusinessUnit != null && quoteBusinessUnit.containsIgnoreCase('Identity') ? 'OI ' : '';
        boolean usePsoPriceBook=false;
        if(quoteBusinessUnit != null){
            usePsoPriceBook = true;
            if(accountRegion != null && (accountRegion.toUpperCase()=='APJ' || accountRegion.toUpperCase()=='EMEA' || accountRegion.toUpperCase()=='NAM')){
                if(oppCurrencyIsoCode != null && oppCurrencyIsoCode =='INR'){
                    priceBookName2 +=accountRegion.toUpperCase() + ' INDIA USD RETAIL PRICING';
                }
                else if(oppCurrencyIsoCode != null && oppCurrencyIsoCode =='EUR'){
                    priceBookName2 +=accountRegion.toUpperCase() + ' EURO RETAIL PRICING';
                }
                priceBookName +=accountRegion.toUpperCase() + ' '+oppCurrencyIsoCode.toUpperCase() + ' RETAIL PRICING';


            }
            else if(accountRegion != null &&  accountRegion.toUpperCase()=='LATAM'){
                //priceBookName =accountRegion.toUpperCase() + ' '+oppCurrencyIsoCode.toUpperCase() + ' RETAIL PRICING';

                if(oppCurrencyIsoCode != null && oppCurrencyIsoCode =='MXN'){
                    priceBookName2 +=accountRegion.toUpperCase() + ' MEXICAN PESO PRICE LIST';
                }
                else if(oppCurrencyIsoCode != null && oppCurrencyIsoCode =='USD'){
                    priceBookName2 +=accountRegion.toUpperCase() + ' USD ESTORE PRICING';
                    priceBookName +=accountRegion.toUpperCase() + ' USD RETAIL PRICING';

                }
                else if(oppCurrencyIsoCode != null && (oppCurrencyIsoCode =='BZ'|| oppCurrencyIsoCode =='BZL' || oppCurrencyIsoCode =='BRL')){
                    priceBookName2 +=accountRegion.toUpperCase() + ' BZL RETAIL PRICING';
                }
                if(priceBookName == null || priceBookName == '')
					priceBookName +=accountRegion.toUpperCase() + ' '+oppCurrencyIsoCode.toUpperCase() + ' RETAIL PRICING';
            }
            else{
                priceBookName +='INTL USD RETAIL PRICING';
            }
			SYSTEM.debug('priceBookName is: '+ priceBookName+ ' , priceBookName2 is: '+priceBookName2);
            string priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') +' From Pricebook2 where (Name=:priceBookName OR Name=:priceBookName2) AND IsActive=true  order by name desc ' ;
            
            for(Pricebook2 pricebook : (List<Pricebook2>)Database.Query(priceBookQuery)){
                system.debug('iterated Pricebook: '+ pricebook);
                if(priceBookName.containsIgnoreCase(pricebook.Name)){
                    pricebook2s =   pricebook;
                    break;
                }else if(priceBookName2.containsIgnoreCase(pricebook.Name)){
                    pricebook2s =   pricebook;
                    break;
                }
            }
        }

        return pricebook2s;
    }
    public static boolean isDirectSalesMotion(List<Opportunity_Partners__c> oppPartnerList) {
        boolean directSales = false;
        if (oppPartnerList == null || oppPartnerList.isEmpty()) {
            directSales = true;
        }
        return directSales;
    }


    public static boolean isTier2SalesMotion(List<Opportunity_Partners__c> oppPartnerList) {
        boolean isTier2 = false;
        boolean isDistributor = false;

        //If a partner with role of distributor is found then it is tier3 and not tier2.
        //If opportunity partners exists and none of them are distributors then it is a reseller
        if (oppPartnerList != null && !oppPartnerList.isEmpty()) {
            for (Opportunity_Partners__c oppPartner : oppPartnerList) {
                if (oppPartner.Partner_Role__c == 'Distributor') {
                    isDistributor = true;
                    break;
                }
            }
            if (!isDistributor) {
                isTier2 = true;
            }
        }
        return isTier2;
    }

    //If a partner with role of distributor is found then it is tier3
    public static boolean isTier3SalesMotion(List<Opportunity_Partners__c> oppPartnerList) {
        boolean isTier3 = false;

        //If a partner with role of distributor is found then it is tier3 and not tier2.
        if (oppPartnerList != null && !oppPartnerList.isEmpty()) {
            for (Opportunity_Partners__c oppPartner : oppPartnerList) {
                if (oppPartner.Partner_Role__c == 'Distributor') {
                    isTier3 = true;
                    break;
                }
            }
        }
        return isTier3;
    }

    public static Opportunity_Partners__c getResellerPartner(List<Opportunity_Partners__c> oppPartnerList) {
        Opportunity_Partners__c resellerPartner;
        if (oppPartnerList != null && !oppPartnerList.isEmpty()) {

            for (Opportunity_Partners__c oppPartner : oppPartnerList) {
                if (oppPartner.Partner_Role__c == 'Reseller') {
                    resellerPartner = oppPartner;
                    break;
                }
            }

        }
        return resellerPartner;
    }
    public static Opportunity_Partners__c getRemainderPartner(List<Opportunity_Partners__c> oppPartnerList) {
        Opportunity_Partners__c otherPartner;
        if (oppPartnerList != null && !oppPartnerList.isEmpty()) {

            for (Opportunity_Partners__c oppPartner : oppPartnerList) {
                if (!oppPartner.Partner_Role__c.containsIgnoreCase('Reseller') &&
                        !oppPartner.Partner_Role__c.containsIgnoreCase('Distributor')) {
                    otherPartner = oppPartner;
                    //break;
                }
            }

        }
        return otherPartner;
    }
    public static Opportunity_Partners__c getPrimaryResellerPartner(List<Opportunity_Partners__c> oppPartnerList) {
        Opportunity_Partners__c resellerPartner;
        if (oppPartnerList != null && !oppPartnerList.isEmpty()) {

            for (Opportunity_Partners__c oppPartner : oppPartnerList) {
                if (oppPartner.Partner_Role__c == 'Reseller' && oppPartner.Primary__c) {
                    resellerPartner = oppPartner;
                    break;
                }
            }

        }
        return resellerPartner;
    }

    public static Opportunity_Partners__c getDistributorPartner(List<Opportunity_Partners__c> oppPartnerList) {
        Opportunity_Partners__c resellerPartner;
        if (oppPartnerList != null && !oppPartnerList.isEmpty()) {

            for (Opportunity_Partners__c oppPartner : oppPartnerList) {
                if (oppPartner.Partner_Role__c == 'Distributor') {
                    resellerPartner = oppPartner;
                    break;
                }
            }

        }
        return resellerPartner;
    }

    public static String createQuoteName(SBQQ__Quote__c quote, Opportunity opp) {
        String quoteName;
        if (quote != null && opp != null) {
            quoteName = quote.Name + '-' + opp.Account.Name + '-' + quote.SBQQ__Type__c;
        }
        return quoteName;
    }
    public static boolean isValidCreateQuoteProfile(String id) {
        boolean validProfile = false;

        List<User> users = [select Id,Profile.Name from User where Id = :Id];
        User user = users != null && !users.isEmpty() ? users[0] : null;
        String validProfileNames = Label.Create_Quote_Profile;
        List<String> lstvalidProfileNames = validProfileNames.split(',');
        String userProfileName;
        if (user != null) {
            userProfileName = user.Profile.Name;
        }
        if (lstvalidProfileNames.contains(userProfileName)) {
            validProfile = true;
        }
        return validProfile;
    }
    public static boolean isOppStatusBookedClosedCancelled(Opportunity opportunity) {
        boolean returnValue = false;
        if (Opportunity != null && (opportunity.stageName == '07 - Won & Submitted' ||
                opportunity.stageName == '08 - Closed-Won' ||
                opportunity.stageName == 'Closed Lost')) {
            returnValue = true;
        }
        return returnValue;

    }
    public static boolean isQuoteStatusValidForEmail(SBQQ__Quote__c quote) {
        boolean returnValue = false;

        if (quote != null && (
                quote.SBQQ__Status__c == '4 - Received from Customer' ||
                quote.SBQQ__Status__c == '5 - Pending Order Creation' ||
                quote.SBQQ__Status__c == '6 - Created Order' ||
                quote.SBQQ__Status__c == '7 - Cancelled' ||
                quote.SBQQ__Status__c == 'Closed Lost')) {
            returnValue = true;
        }
        return returnValue;

    }

    public static boolean isQuoteValidForWebQuoteOrder(SBQQ__Quote__c quote) {
        boolean webQuoteValid = false;
        if (quote.SBQQ__Status__c == '6 - Created Order' &&
                quote.Quote_Source__c == 'Web' &&
                quote.SBQQ__Primary__c &&
                quote.SBQQ__Ordered__c) {

            webQuoteValid = true;

        }
        return webQuoteValid;
    }

    public static boolean isUserFromSalesSupportTeam() {

        boolean retFlag = false;
        User salesRep = [select Id,CompanyName,Business_Unit__c, ProfileId,Profile.Name from User where Id = :UserInfo.getUserId()];

        String businessUnit = salesRep.CompanyName;
        String salesSupportTeamProfiles = Credentials__c.getOrgDefaults().SalesSupportProfile__c;
        salesSupportTeamProfiles += ',' + Credentials__c.getOrgDefaults().SalesSupportProfile_Ext1__c;
        salesSupportTeamProfiles = salesSupportTeamProfiles.replace(',,', ',');

        List<String> salesSupportProfiles = salesSupportTeamProfiles != null ? salesSupportTeamProfiles.split(',') : new List<String>();

        if (salesSupportProfiles != null && salesSupportProfiles.contains(salesRep.Profile.Name)) {
            retFlag = true;
        }
        return retFlag;
    }

    public static boolean oracleOrderTypeValidation(Order order, SBQQ__Quote__c quote) {
        boolean retFlag = false;
        if (!isUserFromSalesSupportTeam() ||
                quote.SBQQ__Status__c != GlobalConstant.QUOTE_STATUS_CREATED_ORDER ||
                order.Status == ''
                ) {
            retFlag = true;

        }
        return retFlag;

    }

    public static Contact findMatchingContactForRVMember(Set<Id> rvMemberIds, Opportunity opportunity){

        List<Contact> rvContacts = new List<Contact>();
        Contact rvContactToUse;
        if (!rvMemberIds.isEmpty()) {

            List<rvpe__RVMember__c> rvMembers = [select id, rvpe__SFContact__c, rvpe__SFContact__r.Id from rvpe__RVMember__c where id in :rvMemberIds];
            for (rvpe__RVMember__c member : rvMembers) {
                if(opportunity.rvpe__RVMember__c == member.Id){
                    rvContactToUse = member.rvpe__SFContact__r;
                    break;
                }else{
                    rvContactToUse = member.rvpe__SFContact__r;
                }
            }
        }
        return rvContactToUse;
    }

    public static List<Quote_Process__mdt> getAllQuoteProcessMDT() {     
        List<Quote_Process__mdt> returnQPs = [SELECT MasterLabel,Label, QualifiedApiName, ApplyToRecordTypes__c,QuoteRecordTypeDevName__c, Quote_Line_Record_Type__c, QuoteStatus__c FROM Quote_Process__mdt];
        return returnQPs;
    }

    /**
     * Load the quote process custom metadata and map it by quote status
     */
    public static Map<String, Quote_Process__mdt> getQuoteProcessByStatus() {
        Map<String, Quote_Process__mdt> mapped = new Map<String, Quote_Process__mdt>();

        List<Quote_Process__mdt> quoteProcess = [SELECT MasterLabel,Label, QualifiedApiName, ApplyToRecordTypes__c,QuoteRecordTypeDevName__c, Quote_Line_Record_Type__c, QuoteStatus__c FROM Quote_Process__mdt];
        for (Quote_Process__mdt cp: quoteProcess) {
            mapped.put(cp.QuoteStatus__c, cp);
        }

        return mapped;
    }

    public static Quote_Process__mdt getMatchingQuoteProcessMDT(SBQQ__Quote__c quote) {

        List<Quote_Process__mdt> allQPs = getAllQuoteProcessMDT();
        Quote_Process__mdt returnQP;
        String quoteStatus = quote.SBQQ__Status__c;

        String quoteRTDevName = quote.RecordTypeId != null ? Schema.SObjectType.SBQQ__Quote__c.getRecordTypeInfosById().get(quote.RecordTypeId).getDeveloperName() :'Quote';
        System.debug('\n Record Developer Name ====> '+quoteRTDevName);

        for(Quote_Process__mdt qp : allQPs){

            System.debug('\n qp ====> '+qp);
            System.debug('\n quoteStatus ====> '+quoteStatus);
            System.debug('\n quoteRTDevName ====> '+quoteRTDevName);

            Set<String> allowedRTValuesForQP = new Set<String>();
            if(qp.QuoteStatus__c.containsIgnoreCase(quoteStatus)){

                System.debug('\n xxx qp ====> '+qp);
                List<String> allowedRTValues = qp.ApplyToRecordTypes__c != null ? qp.ApplyToRecordTypes__c.split(',') : null;

                if(allowedRTValues != null){
                    allowedRTValuesForQP.addAll(allowedRTValues);
                }
                System.debug('\n allowedRTValuesForQP ====> '+allowedRTValuesForQP);

                if (qp.ApplyToRecordTypes__c == null ||
                                allowedRTValuesForQP == null ||
                                allowedRTValuesForQP.isEmpty() ||
                                allowedRTValuesForQP.contains(quoteRTDevName)) {
                    System.debug('\n 111 qp ====> '+qp);
                    returnQP = qp;
                    break;

                }
            }

        }

        return returnQP;
    }

    /**
     * Based on a list of quote lines determine if the record type id should be changed based on the quote status and the setting values 
     * from the quote process custom metadata type
     */
    public static List<SBQQ__QuoteLine__c> processQuoteLineRecordTypes (List<SBQQ__QuoteLine__c> lines, Map<Id, SBQQ__Quote__c> quoteMap) {

        List<SBQQ__QuoteLine__c> updates = new List<SBQQ__QuoteLine__c>();
        Map<String, Quote_Process__mdt> qps =  Q2CUtility.getQuoteProcessByStatus();
        Map<String, RecordType> recordTypes = Utils.getRecordTypes('SBQQ__QuoteLine__c');
        Map<String, RecordType> recordTypesIdMap = Utils.toRecordTypeIdMap(recordTypes);

        System.debug(LoggingLevel.DEBUG, 'Q2CUtility.processQuoteLineRecordTypes :: recordTypesIdMap = ' + recordTypesIdMap);

        for (SBQQ__QuoteLine__c line: lines) {
            String status = quoteMap.get(line.SBQQ__Quote__c).SBQQ__Status__c;
            if (qps.containsKey(status)) {
                Quote_Process__mdt qp = qps.get(status);

                String currentRT = (line.RecordTypeId != null) ? recordTypesIdMap.get(line.RecordTypeId).DeveloperName : 'Default';
                System.debug(LoggingLevel.DEBUG, 'Q2CUtility.processQuoteLineRecordTypes :: currentRT <> processRT = '+currentRT+' <> ' + qp.Quote_Line_Record_Type__c);

                if (currentRT != qp.Quote_Line_Record_Type__c)
                updates.add(new SBQQ__QuoteLine__c(Id=line.Id, RecordTypeId=recordTypes.get(qp.Quote_Line_Record_Type__c).Id));
            }
        }


        return updates;
    }


    public static List<RecordType> getAllQuoteRecordTypes(){

        List<RecordType> rtypes = [SELECT Id, Name, DeveloperName FROM RecordType WHERE SObjectType = 'SBQQ__Quote__c'];
        return rtypes;
    }
    public static String getQuoteRecordTypeIdByName(String recordTypeDevName,List<RecordType> rtypes){
        String recordTypeId;
        System.debug('\n getQuoteRecordTypeIdByName=='+recordTypeDevName);
        for(RecordType rt: rtypes){
            if(rt.DeveloperName.equalsIgnoreCase(recordTypeDevName)){
                System.debug('\n final rtype.Id=='+rt.Id);
                recordTypeId = rt.Id;
                break;
            }
        }
        return recordTypeId;
    }


    /**
     * Get the Oracle order type map by ship to legal entity
     * CRC
     */
    public static Map<String, Legal_Entity__mdt > oracleOrderTypeMap;

    public static Map<String, Legal_Entity__mdt > getOracleOrderTypeMap() {

        Map<String, Legal_Entity__mdt > typeMap = new Map<String, Legal_Entity__mdt>();

        if (oracleOrderTypeMap == null) {
            List<Legal_Entity__mdt> legalEntities = [SELECT MasterLabel, Default_Oracle_Order_Type__c,Hybrid_Oracle_Order_Type__c, Oracle_Order_Type_With_Delivery__c, Oracle_Order_Type_Without_Delivery__c FROM Legal_Entity__mdt WHERE Default_Oracle_Order_Type__c <> NULL];
            for (Legal_Entity__mdt le: legalEntities)
                typeMap.put(le.MasterLabel, le);
            oracleOrderTypeMap = typeMap;
        } else {
            typeMap = oracleOrderTypeMap;
        }


        return typeMap;
    }

    public static String getInactivateQuoteBatchQuery() {
        return 'Select Id From SBQQ__Quote__c where SBQQ__EndDate__c != null AND SBQQ__EndDate__c < TODAY AND SBQQ__Status__c != \'Order Created\' AND Active__c=true';
    }

    public static List<SBQQ__Quote__c> processInactivateQuoteBatch(List<SBQQ__Quote__c> quotes) {
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        for (SBQQ__Quote__c quote : quotes) {
            quote.Active__c = false;
            quotesToUpdate.add(quote);
        }

        return quotesToUpdate;
    }
}