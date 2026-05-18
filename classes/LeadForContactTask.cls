global class LeadForContactTask {

    webservice static string chkOptyCreation(string id)
    {
        Task t = [Select Id, Opportunity_Created__c, status, RecordTypeId From Task where Id=: id all rows];
        string returnValue='True';
        string opp = string.valueOf(t.Opportunity_Created__c);
        if(t.Opportunity_Created__c == true || t.status == 'Oppty Created')
        {
            Opportunity o =[Select id, Salesforce_Oppty_ID__c from opportunity where taskid__c =:id];
            returnValue=o.Salesforce_Oppty_ID__c;
        }
        
        return returnValue;
    } 

	public static testmethod void testchkOptyCretion()
	{
		chkOptyCreation('00T3000001P2jqX');
	} 
}