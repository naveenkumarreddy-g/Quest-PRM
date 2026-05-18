/***
 * @author(s): Rick Baker, Treeh ouse Interactive.
 * Description:
 *
 *    This class serves as a repository of common unit testing defines.
 *
 * Contact: rick.baker@impartner.com for any questions or concerns about this or related logic.
 ***/
public with sharing class RVTestDefines {
    // Common defines for unit testing
    public static final String TstValRVAccountName = 'Test RV Account';
    public static final String TstValRVAccountName1 = 'Test RV Account 01';
    public static final String TstValRVAccountName2 = 'Test RV Account 02';
    public static final String TstValRVAccountName3 = 'Test RV Account 03';

    public static final String TstValSFDCAccountName = 'Test SFDC Account';
    public static final String TstValSFDCAccountName1 = 'Test SFDC Account 01';
    public static final String TstValSFDCAccountName2 = 'Test SFDC Account 02';
    public static final String TstValSFDCAccountName3 = 'Test SFDC Account 03';

    public static final String TstValRVBizPlanName = 'RV Account 01 - 2015 Plan';
    public static final String TstValFiscalYear = '2015';
    public static final String TstValConvOppTitle = 'Converted from {0} {1}';
    public static final String TstValStatus1 = 'Submitted by partner for approval';
    public static final String TstValStatus2 = 'Awaiting partner approval';
    public static final String TstValStatus3 = 'Approved';
    public static final String TstValStatus4 = 'Denied';
    public static final String TstValTextArea1 = 'This is textarea text 1...';
    public static final String TstValTextArea2 = 'This is textarea text 2...';
    public static final String TstValTextArea3 = 'This is textarea text 3...';

    public static final Double TstValExternId1 = 1111;
    public static final Double TstValExternId2 = 1112;
    public static final Double TstValExternId3 = 1113;

    public static final String TstValSalutation = 'Mr.';
    public static final String TstValTitle = 'Vice President Finance';
    public static final String TstValFirstName = 'Mickey';
    public static final String TstValLastName = 'Mouse';
    public static final String TstValCountry = 'United States';
    public static final String TstValCity = 'Park City';
    public static final String TstValZipPostal = '84098';
    public static final String TstValStateProvince = 'UT';
    public static final String TstValAddress1 = '75 Matterhorn Drive';
    public static final String TstValPhone = '111-111-1111';
    public static final String TstValFax = '222-222-2222';
    public static final String TstValMobile = '333-333-3333';
    public static final String TstValWebSite = 'www.somewhere.com';
    public static final String TstValMemberName = String.format('{0} {1}', new String[] {TstValFirstName, TstValLastName});
    public static final String TstValUserName = String.format('{0}.{1}@Disneyland.com', new String[] {TstValFirstName, TstValLastName});
    public static final String TstValComments = 'This is my comment. No comment.';
    public static final String TstValCompany_1 = 'Empty Promises, LLC';

    public static final String TstValSalutation_2 = 'Sir';
    public static final String TstValTitle_2 = 'The Big Cheese';
    public static final String TstValFirstName_2 = 'Donald';
    public static final String TstValLastName_2 = 'Duck';
    public static final String TstValCountry_2 = 'Canada';
    public static final String TstValCity_2 = 'Quebec';
    public static final String TstValZipPostal_2 = 'G1R';
    public static final String TstValStateProvince_2 = 'CA';
    public static final String TstValAddress1_2 = '75 Quebec Drive';
    public static final String TstValPhone_2 = '555-555-5555';
    public static final String TstValFax_2 = '666-666-6666';
    public static final String TstValMobile_2 = '777-777-7777';
    public static final String TstValWebSite_2 = 'www.somewhere.in.canada.com';
    public static final String TstValMemberName_2 = String.format('{0} {1}', new String[] {TstValFirstName_2, TstValLastName_2});
    public static final String TstValUserName_2 = String.format('{0}.{1}@somewhere.in.canada.com', new String[] {TstValFirstName_2, TstValLastName_2});
    public static final String TstValComments_2 = 'My new country if Donald Trump is the next US president!';
    public static final String TstValCompany_2 = 'Polititians for Hire, LLC';

    public static final String TstVal_RetURL = '/apex/RVBizPlanDet';
    public static final String TstVal_ForYear = String.valueOf(Date.today().Year());
    public static final String TstVal_RVAccountName_1 = 'RV Test Account 01';
    public static final String TstVal_RVAccountName_2 = 'RV Test Account 02';
    public static final String TstVal_RVMemberFirstName_1 = 'John';
    public static final String TstVal_RVMemberLastName_1 = 'Lennon';
    public static final String TstVal_RVMemberFirstName_2 = 'Paul';
    public static final String TstVal_RVMemberLastName_2 = 'McCartney';
    public static final String TstVal_RVMemberFirstName_3 = 'George';
    public static final String TstVal_RVMemberLastName_3 = 'Harrison';
    public static final String TstVal_RVMemberFirstName_4 = 'Ringo';
    public static final String TstVal_RVMemberLastName_4 = 'Starr';
    public static final String TstVal_RVMemberFullName_1 = String.format('{0} {1}', new String[] {TstVal_RVMemberFirstName_1, TstVal_RVMemberLastName_1});
    public static final String TstVal_RVMemberFullName_2 = String.format('{0} {1}', new String[] {TstVal_RVMemberFirstName_2, TstVal_RVMemberLastName_2});
    public static final String TstVal_RVMemberFullName_3 = String.format('{0} {1}', new String[] {TstVal_RVMemberFirstName_3, TstVal_RVMemberLastName_3});
    public static final String TstVal_RVMemberFullName_4 = String.format('{0} {1}', new String[] {TstVal_RVMemberFirstName_4, TstVal_RVMemberLastName_4});
    public static final String TstVal_UserName_1 = String.format('{0}.{1}@AppleRecords.com', new String[] {TstVal_RVMemberFirstName_1, TstVal_RVMemberLastName_1});
    public static final String TstVal_UserName_2 = String.format('{0}.{1}@AppleRecords.com', new String[] {TstVal_RVMemberFirstName_2, TstVal_RVMemberLastName_2});
    public static final String TstVal_UserName_3 = String.format('{0}.{1}@AppleRecords.com', new String[] {TstVal_RVMemberFirstName_3, TstVal_RVMemberLastName_3});
    public static final String TstVal_UserName_4 = String.format('{0}.{1}@AppleRecords.com', new String[] {TstVal_RVMemberFirstName_4, TstVal_RVMemberLastName_4});
    public static final String TstVal_RVObjectiveSubject = 'Host dinner party for top clients';
    public static final String TstVal_RVObjectiveDesc = 'Plan and host dinner party to wine and dine top clients.';
    public static final String TstVal_RVObjectiveOutcome = 'Exceeded expectations.';
    public static final String TstVal_MaskEditURL = '/apex/RVBizPlanObjEd?id={0}';

    public static final Double TstValRevenueObjective = 250000;
    public static final Double TstValRevenueObjective2 = 500000;

    public static final String TstValOpportunityPartnerAcceptance_1 = 'Pending';
    public static final String TstValOpportunityPartnerAcceptance_2 = 'Accepted';
    public static final String TstValOpportunityPartnerAcceptance_3 = 'Rejected';

    public static final Double TstValOpportunityAmount_1 = 2500000.00;
    public static final Double TstValOpportunityAmount_2 = 10000000.00;

    public static final String TstValProfileName = 'Standard User';

    // Use some random test values
    public static final String TSTValString_1 = RVTestDefines.TstVal_RVObjectiveSubject;
    public static final String TSTValString_2 = RVTestDefines.TstVal_RVObjectiveDesc;
    public static final String TSTValString_3 = RVTestDefines.TstVal_RVObjectiveOutcome;
    public static final String TSTValString_4 = RVTestDefines.TstValWebSite;
}