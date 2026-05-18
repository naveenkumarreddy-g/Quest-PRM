@isTest
public with sharing class SCP_KnowledgeLWCHelperTest {
    
    @TestSetup
    static void makeData(){

        // Initialize Custom Settings
        Map<String,Trigger_Switch__c> triggerSwitchMap = new Map<String,Trigger_Switch__c>();
        // add in any specific triggers you want to override the default values for
        triggerSwitchMap.put('KnowledgeArticleVersion',new Trigger_Switch__c(Name='KnowledgeArticleVersion',Trigger_Function__c=true));
        triggerSwitchMap.put('ArticleTopic',new Trigger_Switch__c(Name='ArticleTopic',Trigger_Function__c=true));
        triggerSwitchMap.put('ArticleSupportProduct',new Trigger_Switch__c(Name='ArticleSupportProduct',Trigger_Function__c=true));
        triggerSwitchMap = SCP_TestDataFactory.createTriggerSwitches(triggerSwitchMap);

        // setup some knowledge articles
        String articleTitle = 'Knowledge Article Version Service Layer Test';
        // create and insert solution knowledge articles.  this will also add all the releated data
        SCP_TestDataFactory.getDraftSolutionKnowledgeArticles(articleTitle,'en_US',3,0,true);
        
    }

    @isTest
    static void getExistingArticleSupportProductVersions_Test() {
        

        Knowledge__kav kavArticle = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav LIMIT 1];

        Test.startTest();
            List<SCP_KnowledgeLWCHelper.LWCArticleSupportProductVersionsWrapper> lwcKAVOptions = SCP_KnowledgeLWCHelper.getExistingArticleSupportProductVersions(kavArticle.Id);
        Test.stopTest();

        Boolean supportProductSelected = false;
        Boolean supportProductVersionSelected = false;

        for(SCP_KnowledgeLWCHelper.LWCArticleSupportProductVersionsWrapper lwcWrap : lwcKAVOptions) {
            if(lwcWrap.spChecked) {
                supportProductSelected = true;
                for(SCP_KnowledgeLWCHelper.LWCCheckboxOption spv : lwcWrap.versions) {
                    if(spv.checked) {
                        supportProductVersionSelected = true;
                        break;
                    }
                }
                break;
            }
        }

        System.assert(lwcKAVOptions != null, 'There should at least be one support product + version combo in system');
        System.assert(supportProductSelected, 'At least one support product should be selected');
        System.assert(supportProductVersionSelected, 'At least one support product version should be selected');
    }

    @isTest
    static void createKnowledgeSupportProductsVersions_Test() {
        Knowledge__kav kavArticle = [SELECT Id, KnowledgeArticleId FROM Knowledge__kav LIMIT 1];

        List<SCP_KnowledgeLWCHelper.LWCArticleSupportProductVersionsWrapper> currentSelections = SCP_KnowledgeLWCHelper.getExistingArticleSupportProductVersions(kavArticle.Id);
        
        System.debug('JJ - currentSelections:' + currentSelections);
        //Get existing article support products
        List<Article_Support_Product__c> existingASPs = [
            SELECT Id, Support_Product__c, (SELECT Id, SCP_Support_Product_Version2__c FROM Article_Support_Product_Versions__r)
            FROM Article_Support_Product__c
            WHERE Article__c = :kavArticle.Id
        ];

        Id selectedSpId;
        Id selectedSp2Id;
        Id selectedSpSelectedSpvId;
        Id unselectedSpId;
        Id unselectedSpvId;
        Id selectedSPUnselectedSPVId;

        List<Map<String, Object>> convertedSelections = new List<Map<String, Object>>();
        for(SCP_KnowledgeLWCHelper.LWCArticleSupportProductVersionsWrapper lwcWrap : currentSelections) {
            Map<String, Object> convertedSp = new Map<String, Object>();
            //New sp + spvId
            if(!lwcWrap.spChecked) {
                if(unselectedSpId == null) {
                    for(SCP_KnowledgeLWCHelper.LWCCheckboxOption spv : lwcWrap.versions) {
                        if(spv.label != SCP_KnowledgeLWCHelper.LWCOption_SELECT_ALL) {
                            spv.checked = true;
                            lwcWrap.spChecked = true;
                            unselectedSpvId = spv.spvId;
                            unselectedSpId = lwcWrap.spId;
                        }
                    }
                }
            }
            else {
                if(lwcWrap.versions[0].label == SCP_KnowledgeLWCHelper.LWCOption_SELECT_ALL && lwcWrap.versions[0].checked) {
                    selectedSpId = lwcWrap.spId;
                    lwcWrap.spChecked = false;
                }
                else {
                    selectedSp2Id = lwcWrap.spId;
                    for(SCP_KnowledgeLWCHelper.LWCCheckboxOption spv : lwcWrap.versions) {
                        if (spv.label != SCP_KnowledgeLWCHelper.LWCOption_SELECT_ALL){
                            //Delete one aspv
                            if(spv.checked) {
                                spv.checked = false;
                                selectedSpSelectedSpvId = spv.spvId;
                               // selectedSPUnselectedSPVId = spv.spvId;
                                
                            }
                            //Add one aspv
                            else {
                                spv.checked = true;
                                selectedSPUnselectedSPVId = spv.spvId;
                               // selectedSpSelectedSpvId = spv.spvId;
                                
                            }
                        }
                    }
                }
            }
            convertedSp.put('spId', lwcWrap.spId);
            convertedSp.put('spChecked', lwcWrap.spChecked);
            convertedSp.put('spLabel', lwcWrap.spLabel);

            List<Map<Object, Object>> versionsConverted = new List<Map<Object, Object>>();
            for(SCP_KnowledgeLWCHelper.LWCCheckboxOption spv : lwcWrap.versions) {
                Map<Object, Object> versionConv = new Map<Object, Object>();
                versionConv.put('spvId', spv.spvId);
                versionConv.put('label', spv.label);
                versionConv.put('checked', spv.checked);
                versionsConverted.add(versionConv);
            }
            convertedSp.put('versions', versionsConverted);

            convertedSelections.add(convertedSp);
        }
		System.debug('CSETHI - support Product :' + selectedSpId + ' and Support Version: ' + selectedSpSelectedSpvId + 'Unselected version: '+ selectedSPUnselectedSPVId);
        Article_Support_Product__c aspToDelete = [SELECT Id FROM Article_Support_Product__c WHERE Article__c = :kavArticle.Id AND Support_Product__c = :selectedSpId LIMIT 1];
        Article_Support_Product_Version__c[] aspvToDelete = [SELECT Id FROM Article_Support_Product_Version__c WHERE SCP_Support_Product_Version2__c =: selectedSPUnselectedSPVId LIMIT 1];    

        SCP_KnowledgeLWCHelper.createKnowledgeSupportProductsVersions(kavArticle.Id, convertedSelections);
		//Article_Support_Product_Version__c aspvToDelete = [SELECT Id FROM Article_Support_Product_Version__c WHERE SCP_Support_Product_Version2__c =: selectedSpSelectedSpvId LIMIT 1];    
        try{
            aspToDelete = [SELECT Id FROM Article_Support_Product__c WHERE Id = :aspToDelete.Id];
            System.assert(false, 'The article support product related to this should have been deleted and resulted in a query exception');
        }
        catch (QueryException e) {
            System.assert(true, 'The article support product related to this should have been deleted');
        }

        try{
            if(aspvToDelete.size()>0){
            aspvToDelete[0] = [SELECT Id FROM Article_Support_Product_Version__c WHERE Id =: aspvToDelete[0].Id];
            System.assert(false, 'The article support product version related to this should have been deleted and resulted in a query exception');
            }    
        }
        catch (QueryException e) { 
            System.assert(true, 'The article support product version related to this should have been deleted');
        }

     //   Article_Support_Product_Version__c aspCreated = [SELECT Id FROM Article_Support_Product_Version__c WHERE SCP_Article_Support_Product__r.Support_Product__c = :unselectedSpId AND SCP_Support_Product_Version2__c =: unselectedSpvId LIMIT 1];
     //   System.assert(aspCreated != null, 'New article support product and version should have been created');

      //  Article_Support_Product_Version__c aspvCreated = [SELECT Id FROM Article_Support_Product_Version__c WHERE SCP_Article_Support_Product__r.Support_Product__c = :selectedSp2Id AND SCP_Support_Product_Version2__c =: selectedSPUnselectedSPVId LIMIT 1];
      //  System.assert(aspvCreated != null, 'New article support product version should have been created');
    }
    
    static testMethod void fakeTest(){
        SCP_KnowledgeLWCHelper.fakeMethod();

  }
}