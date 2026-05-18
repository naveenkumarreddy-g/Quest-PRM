public class locationDuplicateCheck {
    
    public class MyDupeException extends Exception {}
    
    @InvocableMethod(label='Duplicate Location Check')
    public static List<List<Location__c>> duplicateLocationsExist(List<Location__c> address)
    {
        if (address == null || address.size() == 0)
            throw new MyDupeException('Method duplicateLocationExists, address input is null');

        //Only want the first one
        List<Location__c> locList = new List<Location__c>();
        locList.add(address[0]); 
        
        Datacloud.FindDuplicatesResult[] results;
        
        try {
            results = Datacloud.FindDuplicates.findDuplicates(locList);
        } catch (Exception e)
        {
            
        }
        
        // Get duplicate records
        List<string> duplicateRecords = new List<string>();
        List<id> matchIds = new list<id>();
        List<Location__c> retList = null;
        
        if (results != null && results.size() > 0) 
        {
            system.debug('*** ldw found duplicates');
            
            for (Datacloud.FindDuplicatesResult findDupeResult : results) 
            {
                system.debug('*** ldw findDupeResult: ' + findDupeResult);
                
                for (Datacloud.DuplicateResult dupeResult : findDupeResult.getDuplicateResults()) 
                {
        			system.debug('*** ldw dupeResult: ' + dupeResult);
                    
                    // Return only match results of matching rules that 
                    //  find duplicate records
                    Datacloud.MatchResult[] matchResults = 
                            dupeResult.getMatchResults();

                    // Just grab first match result (which contains the 
                    //   duplicate record found and other match info)
                    Datacloud.MatchResult matchResult = matchResults[0];

                    system.debug('*** ldw matchResults[0] ' + matchResult);

                    Datacloud.MatchRecord[] matchRecords = matchResult.getMatchRecords();

                    system.debug('*** ldw matchRecords ' + matchRecords);
                    
                    // Add matched record to the duplicate records variable
                    for (Datacloud.MatchRecord matchRecord : matchRecords) {
                        System.debug('MatchRecord: ' + matchRecord.getRecord());
						matchIds.add(((Location__c)matchRecord.getRecord()).id);
                    }                    
                    
                }
            }
            
            if (matchIds != null && matchIds.size() > 0)
            {
				retList = [select id, name, account__r.name, account__r.site, location_name__c, street__c, city__c, state_province__r.name, 
                                      country__r.name, zip_postal_code__c 
                                      from location__c where id in :matchIds limit 20];
            }
        }

        //return duplicateRecords;
        return new list<list<location__c>>{ retList };
    }
}