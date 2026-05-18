/**
 * @description       : 
 * @author            : Michael Allen
 * @group             : 
 * @last modified on  : 12-16-2021
 * @last modified by  : Michael Allen - Diabsolut
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   06-17-2021   Michael Allen   Initial Version
 * 1.1   12-16-2021   Michael Allen   Added a check for no assignment
 *                                    on a specific timecard so that
 *                                    when a global project with no assignments
 *                                    and a project with assignments are saved/
 *                                    submitted at the same time on the same
 *                                    timesheet it will not throw the dreaded
 *                                    de-reference null object error :)
**/
public with sharing class QSI_TimecardHeaderTriggerService {

    public class totalTriggerHoursClass {
        public Decimal newTimecardHours = 0;
        public Decimal oldTimecardHours = 0;
    }

    // ============================================================================
    // = checkTimecardHours
    // ============================================================================

    public static void checkTimecardHours(list<pse__Timecard_Header__c> newTimecardList, Map<Id, pse__Timecard_Header__c> oldTimecardMap) {
        system.debug('START QSI_TimecardHeaderTriggerService.checkTimecardHours');
        system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardList.size(): '+newTimecardList.size());

        Set <Id> assignmentIdSet = new Set<Id>();
        Map<Id,pse__Assignment__c> assignmentMap = new Map<Id,pse__Assignment__c>();
        Map <ID,Decimal> assignmentIdToTotalTimecardHoursMap = new Map <ID,Decimal>();
        Map <ID,totalTriggerHoursClass> assignmentIdToTotalTriggerHoursMap = new Map <ID,totalTriggerHoursClass>();
        
        for(pse__Timecard_Header__c newTimecardRec : newTimecardList){
            pse__Timecard_Header__c oldTimecardRec = new pse__Timecard_Header__c();
            Decimal oldTimecardTotalHours = 0;
            Decimal newTimecardTotalHours = newTimecardRec.pse__Monday_Hours__c
                                          + newTimecardRec.pse__Tuesday_Hours__c
                                          + newTimecardRec.pse__Wednesday_Hours__c
                                          + newTimecardRec.pse__Thursday_Hours__c
                                          + newTimecardRec.pse__Friday_Hours__c
                                          + newTimecardRec.pse__Saturday_Hours__c
                                          + newTimecardRec.pse__Sunday_Hours__c;
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardRec.Id: '+newTimecardRec.Id);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardRec.Name: '+newTimecardRec.Id);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardRec.pse__Billable__c: '+newTimecardRec.pse__Billable__c);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardRec.pse__Status__c: '+newTimecardRec.pse__Status__c);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardTotalHours: '+newTimecardTotalHours);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardRec.pse__Assignment__c: '+newTimecardRec.pse__Assignment__c);
            if (newTimecardRec.id != null) {
                oldTimecardRec = oldTimecardMap.get(newTimecardRec.Id);
                oldTimecardTotalHours = oldTimecardRec.pse__Monday_Hours__c
                                      + oldTimecardRec.pse__Tuesday_Hours__c
                                      + oldTimecardRec.pse__Wednesday_Hours__c
                                      + oldTimecardRec.pse__Thursday_Hours__c
                                      + oldTimecardRec.pse__Friday_Hours__c
                                      + oldTimecardRec.pse__Saturday_Hours__c
                                      + oldTimecardRec.pse__Sunday_Hours__c;
                    system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - oldTimecardTotalHours: '+oldTimecardTotalHours);
                }
            if(newTimecardRec.pse__Billable__c && 
               ((newTimecardRec.Id == null) || 
                (newTimecardRec.pse__Status__c == 'Submitted' && oldTimecardRec.pse__Status__c == 'Saved') || 
                (oldTimecardRec.pse__Status__c == 'Saved' && newTimecardTotalHours != oldTimecardTotalHours))) {
                    assignmentIdSet.add(newTimecardRec.pse__Assignment__c);
                    totalTriggerHoursClass totalTriggerHours = new totalTriggerHoursClass();
                    system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - totalTriggerHours1: '+totalTriggerHours);
                    if (assignmentIdToTotalTriggerHoursMap.containsKey(newTimecardRec.pse__Assignment__c)) {
                        totalTriggerHours = assignmentIdToTotalTriggerHoursMap.get(newTimecardRec.pse__Assignment__c);
                        system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - totalTriggerHours2: '+totalTriggerHours);
                    }
                    totalTriggerHours.newTimecardHours = totalTriggerHours.newTimecardHours + newTimecardTotalHours;
                    totalTriggerHours.oldTimecardHours = totalTriggerHours.oldTimecardHours + oldTimecardTotalHours;
                    system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - totalTriggerHours3: '+totalTriggerHours);
                    assignmentIdToTotalTriggerHoursMap.put(newTimecardRec.pse__Assignment__c,totalTriggerHours);
            }           
        }
        
        if(assignmentIdSet.isEmpty()) {
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - No assignments were loaded into the assignmentIdSet so we are not doing anything');
            return;
        }

        assignmentMap = getAssignmentMap(assignmentIdSet);
        assignmentIdToTotalTimecardHoursMap = getAssignmentIdToTotalTimecardHoursMap(assignmentIdSet);

        for(pse__Timecard_Header__c TimecardRec : newTimecardList){

            pse__Timecard_Header__c oldTimecardRec = new pse__Timecard_Header__c();
            pse__Assignment__c assignmentRec = new pse__Assignment__c();
            Decimal remainingPlannedHours = 0;
            Decimal totalRemainingPlannedHours = 0;
            Decimal oldHours = 0;
            Decimal totalTimecardHours = 0;
            Decimal oldTimecardTotalHours = assignmentIdToTotalTriggerHoursMap.containsKey(TimecardRec.pse__Assignment__c) ? 
                                            assignmentIdToTotalTriggerHoursMap.get(TimecardRec.pse__Assignment__c).oldTimecardHours : 0;
            Decimal newTimecardTotalHours = assignmentIdToTotalTriggerHoursMap.containsKey(TimecardRec.pse__Assignment__c) ? 
                                            assignmentIdToTotalTriggerHoursMap.get(TimecardRec.pse__Assignment__c).newTimecardHours : 0;

            oldTimecardRec = TimecardRec.Id != null ? oldTimecardMap.get(TimecardRec.Id) : null;
            assignmentRec = assignmentMap.containsKey(TimecardRec.pse__Assignment__c) ? assignmentMap.get(TimecardRec.pse__Assignment__c) : null;
            if (assignmentRec == null || assignmentRec.QSI_Expense_Assignment__c) {continue;}

            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c: '+assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - remainingPlannedHours: '+remainingPlannedHours);
            //system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - oldHours: '+oldHours);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - totalRemainingPlannedHours: '+totalRemainingPlannedHours);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - oldTimecardTotalHours: '+oldTimecardTotalHours);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - newTimecardTotalHours: '+newTimecardTotalHours);

            totalTimecardHours = newTimecardTotalHours != null ? newTimecardTotalHours : 0;
            if (assignmentIdToTotalTimecardHoursMap != null && 
               !assignmentIdToTotalTimecardHoursMap.isEmpty() && 
               assignmentIdToTotalTimecardHoursMap.containsKey(TimecardRec.pse__Assignment__c)) {
                totalTimecardHours = assignmentIdToTotalTimecardHoursMap.get(TimecardRec.pse__Assignment__c) - oldTimecardTotalHours + newTimecardTotalHours;
            }

            remainingPlannedHours = assignmentRec != null && assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c != null ? assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c : 0;
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - remainingPlannedHours: '+remainingPlannedHours);
            system.debug('QSI_TimecardHeaderTriggerService.checkTimecardHours - totalTimecardHours: '+totalTimecardHours);

            if (totalTimecardHours > remainingPlannedHours) {
                TimecardRec.addError(Label.QSI_TotalTimecardHoursExceedRemainingPlannedHours);
            }
        }

        system.debug('END QSI_TimecardHeaderTriggerService.checkTimecardHours');

    }

    // ============================================================================
    // = getAssignmentMap
    // ============================================================================

    public static map<Id,pse__Assignment__c> getAssignmentMap(Set<Id> assignmentIdSet) {
        //system.debug('START QSI_TimecardHeaderTriggerService.getAssignmentMap');
        Map<Id,pse__Assignment__c> assignmentMap = new Map<Id,pse__Assignment__c>([Select id,
                                                           Name,
                                                           pse__Planned_Hours__c,
                                                           pse__Billable_Hours_Submitted__c,
                                                           QSI_Expense_Assignment__c,
                                                           QSI_Remaining_Planned_Hours_To_Bill__c
                                                      FROM pse__Assignment__c
                                                     WHERE id in :assignmentIdSet]);

        //for (pse__Assignment__c assignmentRec : assignmentMap.values()) {
            //system.debug('QSI_TimecardHeaderTriggerService.getAssignmentMap - assignmentRec.Id: '+assignmentRec.Id);
            //system.debug('QSI_TimecardHeaderTriggerService.getAssignmentMap - assignmentRec.Name: '+assignmentRec.Name);
            //system.debug('QSI_TimecardHeaderTriggerService.getAssignmentMap - assignmentRec.pse__Planned_Hours__c: '+assignmentRec.pse__Planned_Hours__c);
            //system.debug('QSI_TimecardHeaderTriggerService.getAssignmentMap - assignmentRec.pse__Billable_Hours_Submitted__c: '+assignmentRec.pse__Billable_Hours_Submitted__c);
            //system.debug('QSI_TimecardHeaderTriggerService.getAssignmentMap - assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c: '+assignmentRec.QSI_Remaining_Planned_Hours_To_Bill__c);
        //}
        //system.debug('END QSI_TimecardHeaderTriggerService.getAssignmentMap');

        return assignmentMap != null && !assignmentMap.isEmpty() ? assignmentMap : new Map<Id,pse__Assignment__c>();
    }

    // ============================================================================
    // = getAssignmentIdToTotalTimecardHoursMap
    // ============================================================================

    public static Map<Id,Decimal> getAssignmentIdToTotalTimecardHoursMap(Set<Id> assignmentIdSet) {
        //system.debug('START QSI_TimecardHeaderTriggerService.getAssignmentIdToTotalTimecardHoursMap');
 
        Map <ID,Decimal> assignmentIdToTotalTimecardHoursMap = new Map <ID,Decimal>();

        AggregateResult[] timecardResults = [SELECT pse__Assignment__c, 
                                                      SUM(pse__Total_Hours__c) totalAssignmentHours
                                                 FROM pse__Timecard_Header__c
                                                WHERE pse__Assignment__c in :assignmentIdSet
                                                  AND pse__Status__c in ('Draft','Saved','Unsaved')
                                             GROUP BY pse__Assignment__c];

        for (AggregateResult timecardResultsRec : timecardResults)  {
            assignmentIdToTotalTimecardHoursMap.put((Id)timecardResultsRec.get('pse__Assignment__c'),(Decimal)timecardResultsRec.get('totalAssignmentHours'));
        }

        //system.debug('END QSI_TimecardHeaderTriggerService.getAssignmentIdToTotalTimecardHoursMap');
        return assignmentIdToTotalTimecardHoursMap != null ? assignmentIdToTotalTimecardHoursMap : new Map<Id,Decimal>();

    }

}