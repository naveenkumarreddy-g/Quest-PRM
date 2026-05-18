public with sharing class CountryStateHelper {
    private static Map<Id, Country__c> m_countryMap = null;
    private static Map<Id, State__c> m_stateMap = null;
    private static Map<String, State__c> m_stateMapByShortCode = null;
          
    static public Map<Id, Country__c> countryMap{
    	get{
    		if(m_countryMap == null){
		        m_countryMap = new Map<Id, Country__c> ([select Id, Name, Global_Geographic_Region__c from Country__c]);
    		}

    		return m_countryMap;
    	}
    }
    
    static public Map<Id, State__c> stateMap{
    	get{
    		if(m_stateMap == null){
				m_stateMap = new Map<Id, State__c> ([select Id, Name, Val__c, Country__c from State__c]);    			
    		}
    		
    		return m_stateMap;
    	}
    }

    static public Map<String, State__c> stateMapByShortCode{
    	get{
    		if(m_stateMapByShortCode == null){
				m_stateMapByShortCode = new Map<String, State__c>();
				for(State__c item : CountryStateHelper.stateMap.values())
					m_stateMapByShortCode.put(item.Val__c, item);
    		}
    		
    		return m_stateMapByShortCode;
    	}
    }

    static public Map<Id, State__c> getStateMap(Id CountryId){
        Map<Id, State__c> filteredMap = new Map<Id, State__c>();
        for(Id mapId : CountryStateHelper.stateMap.keySet()){
            if(String.valueOf(CountryStateHelper.stateMap.get(mapId).Country__c) == String.valueOf(CountryId)){
            	filteredMap.put(mapId, CountryStateHelper.stateMap.get(mapId));
            }
		}
        
        return filteredMap;
    }
}