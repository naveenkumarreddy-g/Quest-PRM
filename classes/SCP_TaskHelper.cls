public with sharing class SCP_TaskHelper {

    public static void preventTaskDeletion(List<Task> tasks) {
        //Retrieve all tasks that are related to a case RecordType
        Map<Id, Task> tasksRelatedToSCPCases = new Map<ID, Task>([
            SELECT Id, WhatId 
            FROM Task 
            WHERE Id IN :tasks 
                AND What.Type = 'Case' 
                AND What.RecordType.DeveloperName IN :SCP_Utilities.SCP_CASE_RECORD_TYPES]);
        
        //If tasks are related to a case, add error and prevent deletion
        for(Task t : tasks) {
            if(tasksRelatedToSCPCases.containsKey(t.Id)) {
                t.addError(SCP_Utilities.ERROR_EMAIL_TASK_DELETION);
            }
        }
    }
}