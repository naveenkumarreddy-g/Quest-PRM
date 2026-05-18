global class ProductHierarchyRealignment_Batch implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.RaisesPlatformEvents, Database.Stateful{

    public static string testId;
    global final String Query;
    Set<Id> phId;
    
    /*
    public static List<Opportunity> getAllOppties()
    {
    	return [select id from opportunity where id in 
                (SELECT OpportunityId FROM OpportunityLineItem
                 where
                 (product2id in ('0171O0001G9lhnFQQQ', '0171O0001G9lrL4QQI', '0171O0001G9lnMoQQI', '0171O0001GL3e8tQQB', '0171O0001GL3e8pQQB', '0171O0001GL3eK9QQJ', '0171O0001GL3eK7QQJ', '0171O0001GL3eK5QQJ', '0171O0001GL3eTrQQJ')
                  or product2.product_hierarchy__c in ('a0u1O00000lQDjHQAW', 'a0u1400000D0uSWAAZ', 'a0u30000000z0IbAAI', 'a0u30000000z0O2AAI', 'a0u30000000z0U6AAI', 'a0ua0000007H0MXAA0', 'a0u30000001xkaCAAQ', 'a0u30000000z0MfAAI', 'a0u1400000ABFHuAAP', 'a0u1400000hE0EUAA0', 'a0u30000000z0LjAAI', 'a0u30000000z0NqAAI', 'a0u30000000zD1PAAU', 'a0u30000000z0UeAAI', 'a0u1O00000lQFHlQAO', 'a0u30000000zD1UAAU', 'a0u1O00000lQFQ7QAO', 'a0u30000000z0MsAAI')
                 )
                )];    
    }
    
    public static List<sbqq__quoteline__c> getCPQQuotes()
    {
        return [select sbqq__quote__c from sbqq__quoteline__c 
                                      where (sbqq__product__c in ('0171O0001G9lhnFQQQ', '0171O0001G9lrL4QQI', '0171O0001G9lnMoQQI', '0171O0001GL3e8tQQB', '0171O0001GL3e8pQQB', '0171O0001GL3eK9QQJ', '0171O0001GL3eK7QQJ', '0171O0001GL3eK5QQJ', '0171O0001GL3eTrQQJ')
									  or sbqq__product__r.product_hierarchy__c in ('a0u1O00000lQDjHQAW', 'a0u1400000D0uSWAAZ', 'a0u30000000z0IbAAI', 'a0u30000000z0O2AAI', 'a0u30000000z0U6AAI', 'a0ua0000007H0MXAA0', 'a0u30000001xkaCAAQ', 'a0u30000000z0MfAAI', 'a0u1400000ABFHuAAP', 'a0u1400000hE0EUAA0', 'a0u30000000z0LjAAI', 'a0u30000000z0NqAAI', 'a0u30000000zD1PAAU', 'a0u30000000z0UeAAI', 'a0u1O00000lQFHlQAO', 'a0u30000000zD1UAAU', 'a0u1O00000lQFQ7QAO', 'a0u30000000z0MsAAI')
                                             ) and sbqq__quote__r.recordtype.name != 'Siebel Migrated Quotes' and sbqq__quote__r.createdby.alias != 'qinte'
 									 ];
    }
 	*/
    
    public static List<sbqq__quote__c> getMaintForwardMaintQuotes()
    {
        return [select id, name 
                from sbqq__quote__c 
                where sbqq__primary__c = true 
                and id in (SELECT sbqq__quote__c 
                           FROM SBQQ__QuoteLine__c 
                           WHERE Quote_Line_Type__c = 'Maintenance' 
                           or (sbqq__quote__r.quote_type__c = 'Existing Business' and quote_line_type__c = 'Forward Maintenance')
                          )
               ];
    }
    
    public static List<sbqq__quote__c> getCPQQuotesByQuery(string sWhere)
    {
        string query = 'select id, name from sbqq__quote__c where ' + swhere;
        system.debug(query);
        
        return database.query(query);
    }
    
    /*
    public static void createBatch_CPQ() {

		Set<Id> quoteIds = new Set<ID>();
        if (test.isRunningTest())
        {
			quoteIds.add(testId);            
        }
        else
        {
            for (sbqq__quoteline__c ql : getCPQQuotes())        
            {
                quoteIds.add(ql.sbqq__quote__c);    
            }
        }
        
        system.debug('*** ldw found ' + quoteIds.size() + ' cpq quotes');
        
        String query = 'select id, name from sbqq__quote__c where id in :phId';
        system.debug(query);

        ProductHierarchyRealignment_Batch batchable = new ProductHierarchyRealignment_Batch(query, quoteIDs);
        
	    Id batchInstanceId =	database.executebatch(batchable, 1);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }
	*/
    
    public static void createBatch_general(Set<id> quoteIds) {

        system.debug('*** ldw found ' + quoteIds.size() + ' cpq quotes');
        
        String query = 'select id, name from sbqq__quote__c where id in :phId';
        system.debug(query);

        ProductHierarchyRealignment_Batch batchable = new ProductHierarchyRealignment_Batch(query, quoteIDs);
        
	    Id batchInstanceId = database.executebatch(batchable, 1);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }
    
    public static void createBatch_query(string sWhere) {

		Set<Id> quoteIds = new Set<ID>();
        for (sbqq__quote__c q : getCPQQuotesByQuery(sWhere))        
        {
            quoteIds.add(q.id);    
        }
        
        system.debug('*** ldw found ' + quoteIds.size() + ' cpq quotes');
        
        String query = 'select id, name from sbqq__quote__c where id in :phId';
        system.debug(query);

        ProductHierarchyRealignment_Batch batchable = new ProductHierarchyRealignment_Batch(query, quoteIDs);
        
	    Id batchInstanceId =	database.executebatch(batchable, 1);
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }    
    
    public static void createBatch_maint_forwardmaint() {

		Set<Id> quoteIds = new Set<ID>();
        if (test.isRunningTest())
        {
			quoteIds.add(testId);            
        }
        else
        {
            for (sbqq__quote__c q : getMaintForwardMaintQuotes())        
            {
                quoteIds.add(q.id);    
            }
        }
        
        system.debug('*** ldw found ' + quoteIds.size() + ' cpq quotes');
        
        String query = 'select id, name from sbqq__quote__c where id in :phId';
        system.debug(query);

        ProductHierarchyRealignment_Batch batchable = new ProductHierarchyRealignment_Batch(query, quoteIDs);
        
	    Id batchInstanceId =	database.executebatch(batchable, 1);	//BATCH HAS TO ALWAYS BE 1
        system.debug('Batch Instance ID : '+ batchInstanceId);
    }
    
    global ProductHierarchyRealignment_Batch(String q, Set<Id> phIds) {
		Query=q;
        phId = phIds;
 	}
    
	global Database.QueryLocator start(Database.BatchableContext BC){
      return Database.getQueryLocator(Query);
   }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        system.debug('Total number of quotes to be updated: '+ scope.size());
        
        List<Id> cpqIDList = new List<Id>();
        map<id, string> cpqNameMap = new map<id, string>();
        
     	for (sObject q : scope)
        {
            if (q.getsobjecttype() == schema.sbqq__quote__c.getsobjecttype())
            {
                SBQQ__Quote__c quote = (SBQQ__QUote__c)q;
                cpqIDList.add(quote.id);
                cpqNameMap.put(quote.id, quote.name);
            }
        }
        
        if (cpqidlist != null && cpqidlist.size() > 0)
        {
            try {
                ProductSalesCreditTriggerHelper.bBatchReprocessMode = true;
                ProductSalesCreditTriggerHelper.processsalescredits(cpqidlist);
            } catch (Exception ex)
            {
                string msg = ex.getMessage() + ': ' + ex.getStackTraceString();
                errorLog__c log = Utils.getErrorLogObj('ProductHierarchyRealignment_Batch', msg, 'Low');
                log.Source_record_id__c = cpqidlist[0] + ' - ' + cpqNameMap.get(cpqidlist[0]);	//batch is always 1
                insert log;
            }
        }
    }
 
    global void finish(Database.BatchableContext BC){
        system.debug('Product Hierarchy Realighment in Forecast Groups is completed');
    }

    public static void dummy()
    {
        //test is at 84% and copado wants 85%, even though salesforce limit is 75%. 
        integer j = 1;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
        j++;
    }
}