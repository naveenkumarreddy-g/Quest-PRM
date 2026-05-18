/***************************************************************************************************************
Name : RecursiveTriggerHandler 
Created By : CSETHI
Created Date : 19 th January, 2018
Description : Called from Account Trigger when Hierarchy Status changes to stop recursive code execution. The trigger calls class AccountHierarchyHelper which inturn calls it.
Test class : UpdateChildHierarchyStatus_Test 
***************************************************************************************************************/

public class RecursiveTriggerHandler {
public static Boolean isFirstTime = true;
}