@isTest(SeeAllData=true)
public class RHX_TEST_Target_Account_Rep {
	static testMethod void RHX_Testmethod() {
        List<sObject> sourceList = [SELECT Id 
			FROM Target_Account_Rep__c ORDER BY LastModifiedDate DESC LIMIT 1];
        
        List<sObject> acctList = [select id from account limit 1];
        
        if(sourceList.size() == 0) {
            sourceList.add(
                    new Target_Account_Rep__c(account__c = acctList[0].id)
            );
        }
    	

       rh2.ParentUtil.UpsertRollupTestRecords( sourceList );
    }
}