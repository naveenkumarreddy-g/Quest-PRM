global class RefreshForecastGroups_Batch implements Database.Batchable<sObject>, Database.Stateful
{
    global String sql;
    global set<id> opptyIDSet = new set<id>();
    
    global static void createBatch_forOpptyIds(Set<id> opptyIds) {

        system.debug('*** ldw found ' + opptyIds.size() + ' opportunity ');
        
        String q = 'SELECT Id, createddate, closedate, stagename, SBQQ__PrimaryQuote__r.SBQQ__Status__c, amount ' +
				'FROM Opportunity  ' +
				'where id in :opptyIdSet ';
        system.debug(q);

        RefreshForecastGroups_Batch batchable = new RefreshForecastGroups_Batch(q, opptyIds);
        
	    Id batchInstanceId = database.executebatch(batchable, 1);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }
    
    global static void createBatch() {
        
        //Looking for "recent" oppties that have line items, no forecast groups, a value in the oppty primary quote field,
        //  that quote is also marked as primary, that quote has product sales credits
        
        // 21996 need to process everything closing this FY, not based on oppty create date.
         
        string q = 'SELECT Id, createddate, closedate, stagename, SBQQ__PrimaryQuote__r.SBQQ__Status__c, amount ' +
				'FROM Opportunity  ' +
				'where closedate >= THIS_FISCAL_YEAR ' +
				'and Number_of_LineItems__c > 0 ' +
				'and id not in (select opportunity__c from Opportunity_Forecast_Group__c) ' +
				'and SBQQ__PrimaryQuote__c != null ' +
            	'and SBQQ__PrimaryQuote__r.SBQQ__Primary__c = true ' +
				'and sbqq__primaryquote__c in (select quote__c from product_sales_credit__c) ';
        
        system.debug('*** ldw query ' + q);
        
        RefreshForecastGroups_Batch batchable = new RefreshForecastGroups_Batch(q, null);
        
	    Id batchInstanceId = database.executebatch(batchable, 1);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }

    global RefreshForecastGroups_Batch(string q, set<id> ids)
    {
		sql=q;
        opptyIdSet = ids;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {

        system.debug('*** ldw refresh forecast groups - query is ' + sql);
        
        return Database.getQueryLocator(sql);    
    }
    
    global void execute(Database.BatchableContext BC, List<SObject> objs) {
        List<string> errors = new List<String>();

        system.debug('*** ldw in execute, objs is ' + objs);
        
        list<id> opptyIds = new list<id>();
        for(sObject o :objs)
        {
            opptyIds.add(o.id);
        }
        
        try {
            
            ProductSalesCreditTriggerHelper.refreshOpptyForecastGroups(opptyIds);
            
        } catch (Exception e)
        {
            errors.add(e.getMessage());
        }
        
        if (test.isRunningTest()) errors.add('This is a test');
        
        if (errors != null && errors.size() > 0)
        {
            system.debug('*** ldw refresh forecast groups - errors ' + errors);
            
            Messaging.SingleEmailMessage emailNotify = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] { 'linnae.wright@quest.com' };
                emailNotify.setToAddresses(toAddresses);
            emailNotify.setSubject('RefreshForecastGroups_batch - Completed with Errors');
            string body = 'RefreshForecastGroups_batch failed for:\r\n\r\n';
            for (string s : errors)
            {
                body += s + '\r\n';
            }
            emailNotify.setPlainTextBody(body);     
            
            if(!Test.isRunningTest())
            {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { emailNotify });        
            }
            
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }

}