@isTest
public with sharing class SCP_Invocable_GenerateKnowledgeURL_Test {

    @TestSetup
    static void setupData(){

        SCP_TestDataFactory.createTriggerSwitches();
        SCP_TestDataFactory.createServerUrls();
        List<Support_Product__c> supportProducts = SCP_TestDataFactory.createSupportProducts();
        SCP_TestDataFactory.createSupportProductAttributes(supportProducts);

        List<Account> accounts = SCP_TestDataFactory.getAccounts('Test Account', 2, true);
        Account acct = accounts[0];
        
        List<Contact> contacts = SCP_TestDataFactory.getContacts(acct.Id, 'Test', 'Contact', 'caseHandlerTest.requestor@email.trash', '800111222', 1, true);
        List<Case> cases = SCP_TestDataFactory.getTechnicalSupportCases(acct.Id, contacts[0].Id, 'API Test Case', 'Test Case Created In API', 'en_US', 'web', 'Level 1', 5, false);
        Case cse = cases[0];
        cse.SCP_Support_Product__c = supportProducts[0].Id;
        insert cse;

        // create and insert solution knowledge articles.  this will also add all the releated data
        SCP_TestDataFactory.getDraftSolutionKnowledgeArticles('articletitle','en_US',3,0,true);
    }

    @isTest
    public static void generateKnowledgeURL_ShortURL_NoExistingKav() {

        List<SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest> gurs = new List<SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest>();
        SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest gur = new SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest();
        gur.caseId = ([SELECT Id, CaseNumber FROM Case]).Id;
        gur.caseSubject = 'This could be a case-name, or th@#$%?';
        gur.caseNumber = '000001';
        gurs.add(gur);

        List<String> urlNames = SCP_Invocable_GenerateKnowledgeURL.generateCaseKnowledgeURLName(gurs);

        String urlName = '000001-This-could-be-a-case-name-or-th';

        System.assert(urlNames.size() == 1);
        System.assertEquals(urlNames[0], urlName, 'The values should match');
    }

    @isTest
    public static void generateKnowledgeURL_LongURL_ExistingKav() {

        Knowledge__kav kav = [
            SELECT Id, KnowledgeArticleId, VersionNumber, Language
            FROM Knowledge__kav
            LIMIT 1
        ];

        Case cse = [SELECT Id FROM Case];

        CaseArticle ca = new CaseArticle();
        ca.CaseId = cse.Id;
        ca.KnowledgeArticleId = kav.KnowledgeArticleId;
        ca.ArticleVersionNumber = kav.VersionNumber;
        ca.ArticleLanguage = kav.Language;
        insert ca;

        List<SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest> gurs = new List<SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest>();
        SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest gur = new SCP_Invocable_GenerateKnowledgeURL.GenerateURLRequest();


        gur.caseId = cse.Id;
        gur.caseSubject = 'This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name, or th@#$%?This could be a case-name';
        gur.caseNumber = '000001';
        gurs.add(gur);

        List<String> urlNames = SCP_Invocable_GenerateKnowledgeURL.generateCaseKnowledgeURLName(gurs);

        String urlName = '000001-2-This-could-be-a-case-name-or-th-This-could-be-a-case-name-or-th-This-could-be-a-case-name-or-th-This-could-be-a-case-name-or-th-This-could-be-a-case-name-or-th-This-could-be-a-case-name-or-th-This-could-be-a-case-name-or-th-This-could-be-a-case-';


        System.assert(urlNames.size() == 1);
        System.assertEquals(urlNames[0], urlName, 'The values should match');
    }
}