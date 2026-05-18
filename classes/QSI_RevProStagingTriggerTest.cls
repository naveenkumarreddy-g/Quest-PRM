/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 07-13-2021
 * @last modified by  : Michael Allen
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   07-01-2021   Michael Allen   Initial Version
**/
@isTest
public with sharing class QSI_RevProStagingTriggerTest {
    @testSetup
    private static void setup() {
        QSI_RevProStagingDataFactoryTest.createSysAdminUser();       
    }
    
    @isTest
    private static void testUpdateRevProStaging() {
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            QSI_RevProStagingDataFactoryTest.init();
            F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();
            
            pse__Milestone__c milestone1 = QSI_RevProStagingDataFactoryTest.createMilestone();
            pse__Milestone__c milestone2 = QSI_RevProStagingDataFactoryTest.createMilestone();

            RevPro_Staging__c revProStaging1 = QSI_RevProStagingDataFactoryTest.createRevProStaging(milestone1.id,100);
            RevPro_Staging__c revProStaging2 = QSI_RevProStagingDataFactoryTest.createRevProStaging(milestone2.id,-300);
            List <RevPro_Staging__c> revProStagingList = new List <RevPro_Staging__c>();
             
            Test.startTest();
    
                toggles.QSI_UpdateRevenueToRevProOnProject__c  = true;
                update toggles;

                revProStaging1.QSI_ProcessedToRevPro__c = true;
                revProStaging2.QSI_ProcessedToRevPro__c = true;
                revProStagingList.add(revProStaging1);
                revProStagingList.add(revProStaging2);
                update revProStagingList;

            Test.stopTest();
            
            pse__Proj__c projectRec = [SELECT Id, QSI_RevenueToRevPro__c FROM pse__Proj__c];
            
            System.assertEquals(-200, projectRec.QSI_RevenueToRevPro__c);
        }
    }
    
    @isTest
    private static void testUpdateRevProStagingErrors() {
        User user = [SELECT Id FROM User WHERE lastName = 'TstUser' AND Alias = 'billing' LIMIT 1];
        System.runAs(user){
            QSI_RevProStagingDataFactoryTest.init();
            F52_TriggerToggle__c toggles = F52_TriggerToggle__c.getOrgDefaults();
            
            pse__Milestone__c milestone1 = QSI_RevProStagingDataFactoryTest.createMilestone();
            pse__Milestone__c milestone2 = QSI_RevProStagingDataFactoryTest.createMilestone();

            RevPro_Staging__c revProStaging1 = QSI_RevProStagingDataFactoryTest.createRevProStaging(milestone1.id,100);
            RevPro_Staging__c revProStaging2 = QSI_RevProStagingDataFactoryTest.createRevProStaging(milestone2.id,-300);
            List <RevPro_Staging__c> revProStagingList = new List <RevPro_Staging__c>();
            
            Test.startTest();

                toggles.QSI_UpdateRevenueToRevProOnProject__c   = true;
                toggles.QSI_ForcedErrorInTestClass__c           = true;
                update toggles;

                revProStaging1.QSI_External_Id__c = 'Test';
                revProStaging2.QSI_ProcessedToRevPro__c = true;
                revProStagingList.add(revProStaging1);
                revProStagingList.add(revProStaging2);
                update revProStagingList;
            Test.stopTest();
        
            revProStagingList = [SELECT Id,
                                        Name,
                                        QSI_External_Id__c,
                                        QSI_ProcessedToRevPro__c,
                                        QSI_RevenueToRevProUpdateError__c,
                                        QSI_RevenueToRevProUpdateErrorMessage__c
                                FROM RevPro_Staging__c];

            for (RevPro_Staging__c revProStagingRec : revProStagingList) {
                system.debug ('===============================================================');
                system.debug ('revProStagingRec.Name: '+revProStagingRec.Name);
                system.debug ('revProStagingRec.QSI_External_Id__c: '+revProStagingRec.QSI_External_Id__c);
                system.debug ('revProStagingRec.QSI_ProcessedToRevPro__c: '+revProStagingRec.QSI_ProcessedToRevPro__c);
                system.debug ('revProStagingRec.QSI_RevenueToRevProUpdateError__c: '+revProStagingRec.QSI_RevenueToRevProUpdateError__c);
                system.debug ('revProStagingRec.QSI_RevenueToRevProUpdateErrorMessage__c: '+revProStagingRec.QSI_RevenueToRevProUpdateErrorMessage__c);
                system.debug ('===============================================================');
                if (revProStagingRec.QSI_External_Id__c == 'Test') {
                    system.assertEquals(false, revProStagingRec.QSI_RevenueToRevProUpdateError__c);
                    system.assertEquals(null, revProStagingRec.QSI_RevenueToRevProUpdateErrorMessage__c);
                } else {
                    system.assertEquals(true, revProStagingRec.QSI_RevenueToRevProUpdateError__c);
                    system.assertEquals('Unknown error, manually update Revenue to RevPro amount on the Project', revProStagingRec.QSI_RevenueToRevProUpdateErrorMessage__c);
                }
            }
        }

    }

}