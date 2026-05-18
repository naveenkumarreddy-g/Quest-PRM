public with sharing class TaskTriggerHandler {
    public static void handleBeforeDelete(List<Task> oldVersions) {

        SCP_TaskHelper.preventTaskDeletion(oldVersions);
    }
}