/***************************************************************************************************************
Name            : Contact 
Related PR      : PR-08164
Created By      : Abhishek (Appirio Offshore)
Created Date    : 03rd Feb, 2011
Description     :Copies custom address fields to standard address fields
****************************************************************************************************************/
trigger Contact on Contact (before insert, before update) {
    
    /*User Story 8410: Apex Triggers: Update API Version to 62 : Updated the trigger moving out the try and catch block from Trigger to ContactHelper class to improve code coverage and Null check by ETG*/
    ContactHelper.copyAddressFields(Trigger.new);
    
}