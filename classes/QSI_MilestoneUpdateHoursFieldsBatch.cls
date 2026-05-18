/**
 * @description       : 
 * @author            : Michael Allen - Diabsolut
 * @group             : 
 * @last modified on  : 04-04-2022
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log
 * Ver   Date         Author                      Modification
 * 1.0   03-31-2022   Michael Allen - Diabsolut   Initial Version
**/
public with sharing class QSI_MilestoneUpdateHoursFieldsBatch implements Database.Batchable<sObject> {
    private Set<Id> milestoneIdSet = new Set<Id>();

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    * @param Set<Id> milestoneIdSetParam 
    **/
    public QSI_MilestoneUpdateHoursFieldsBatch(Set<Id> milestoneIdSetParam) {
        this.milestoneIdSet = milestoneIdSetParam != null ? milestoneIdSetParam : new Set<Id>(); 
    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    * @param Database.BatchableContext BC 
    * @return Database.QueryLocator 
    **/
    public Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug ('START QSI_MilestoneUpdateHoursFieldsBatch.start');
        string queryString;
        string milestoneRecordTypeName = 'Product Tracking';
        string statusOpen = 'Open';
        string whereClause = ' WHERE RecordType.Name = :milestoneRecordTypeName' +
                             ' AND pse__Planned_Hours__c > 0';

        if (!milestoneIdSet.isEmpty()) {
            whereClause = whereClause + ' AND id in :milestoneIdSet';
        } else {
            whereClause = whereClause + ' AND pse__Status__c = :statusOpen';
        }

        queryString = 'SELECT Id'
                    + ' FROM pse__Milestone__c'
                    + whereClause;

        system.debug ('END QSI_MilestoneUpdateHoursFieldsBatch.start - queryString: '+queryString);
        return Database.getQueryLocator(queryString);
    
    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    * @param Database.BatchableContext BC 
    * @param List<pse__Milestone__c> scope 
    **/
    public void execute(Database.BatchableContext BC, List<pse__Milestone__c> scope) {

        List <pse__Milestone__c> milestoneList = [SELECT Id,
                                                         Name,
                                                         QSI_RemainingPlannedBillableHours__c,
                                                         QSI_AssignedHours__c,
                                                         (SELECT Id, 
                                                                 QSI_Remaining_Planned_Hours_To_Bill__c, 
                                                                 pse__Planned_Hours__c
                                                            FROM Assignments__r)
                                                    FROM pse__Milestone__c
                                                   WHERE id in :scope
                                                     AND (pse__Project__r.QSI_Ahead_of_Paper__c = true OR 
                                                         (pse__Project__r.QSI_Ahead_of_Paper__c = false AND QSI_Order_Product__c != null))];
        for (pse__Milestone__c milestoneRec : milestoneList) {

            Decimal remainingPlannedHoursToBill = 0;
            Decimal assignedHours = 0;
            
            for (pse__Assignment__c assignmentRec : milestoneRec.Assignments__r) {
                remainingPlannedHoursToBill = assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c == null ? remainingPlannedHoursToBill : remainingPlannedHoursToBill + assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c;
                assignedHours = assignmentRec.pse__Planned_Hours__c == null ? assignedHours : assignedHours + assignmentRec.pse__Planned_Hours__c;
            }
            milestoneRec.QSI_RemainingPlannedBillableHours__c = remainingPlannedHoursToBill;
            milestoneRec.QSI_assignedHours__c = assignedHours;
        }

        if (!milestoneList.isEmpty()) {
            //update milestoneList;

            Database.SaveResult[] srMilestoneList = Database.update(milestoneList, false);

            for (Integer sr = 0; sr < srMilestoneList.size(); sr++) {
                if (!srMilestoneList[sr].isSuccess()) {
                    for (Database.Error srError : srMilestoneList[sr].getErrors()) {
                        System.debug('QSI_MilestoneUpdateHoursFieldsBatch.execute - Error updating Milestone: '+srError.getMessage()+'Fields: '+srError.getFields());
                    }
                }
            }
        }
    }

    /**
    * @description 
    * @author Michael Allen - Diabsolut | 03-31-2022 
    * @param Database.BatchableContext BC 
    **/
    public void finish(Database.BatchableContext BC) {

    }

}