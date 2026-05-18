public with sharing class UtilsQueryClass {
	private static Map<String, List<sObject>> psObjectList = new Map<String, List<sObject>>();
	private static integer index = 0;

	public static List<sObject> getList(String query){
		boolean turnOffCache = false;

		Trigger_Switch__c toc_setting = Trigger_Switch__c.getInstance('TurnOffCache');
		if (toc_setting == null)
			turnOffCache = false;
		else
			turnOffCache = toc_setting.Trigger_Function__c;
		
		List<sObject> sObjectList = new List<sObject>(); 
		
		index +=1;
		//	Cache Results of Query into a Static Map Variable if it is Not Already There
		
		if(!query.contains('([empty set])')){
			if(!psObjectList.containsKey(query) || turnOffCache){

				List<SObject> objs = new List<SObject>();
				for (SObject s : Database.query(query)) {
					objs.add(s);
				}
				psObjectList.put(query, objs);
			}

			//	Return Query Results from Static Memory
			sObjectList = psObjectList.get(query);	
		}
		return sObjectList;
	}

	public static sObject getItem(String query){
		boolean turnOffCache = false;
		
		List<sObject> sObjectList = new List<sObject>(); 
		
		index +=1;
		//	Cache Results of Query into a Static Map Variable if it is Not Already There
		
		if(!query.contains('([empty set])')){
			if(!psObjectList.containsKey(query) || turnOffCache){
				
				List<SObject> objs = new List<SObject>();
				for (SObject s : Database.query(query)) {
					objs.add(s);
				}
				psObjectList.put(query, objs);
			}

			//	Return Query Results from Static Memory
			sObjectList = psObjectList.get(query);	
		}
		return sObjectList[0];
	}
	
	public static String WhereEscaped(String value)
	{
      	value = value.replace('\'', '\\\'');
      	return '\'' + value + '\'';
	}


	public static String WhereSerialized(List<Id> whereCollection){
		List<String> stringList = new List<String>();
		for(Id item : whereCollection){
			stringList.add(item);
		}

		return UtilsQueryClass.WhereSerialized(stringList);
	}
	
	public static String WhereSerialized(Set<Id> whereCollection){
		Set<String> stringSet = new Set<String>();
		for(Id item : whereCollection){
			stringSet.add(item);
		}
		
		return UtilsQueryClass.WhereSerialized(stringSet);
	}

	public static String WhereSerialized(Set<String> whereCollection){
		List<String> whereList = new List<String>();
		for(String item : whereCollection){
			whereList.add(item);
		}
		
		return UtilsQueryClass.WhereSerialized(whereList);
	}
	
	public static String WhereSerialized(List<String> whereCollection){
		String serialValue = null;

		if(whereCollection.size() > 0){	
			serialValue = '(';
			
			for(String item : whereCollection){
				serialValue += UtilsQueryClass.WhereEscaped(item) + ',';
			}
			serialValue =  serialValue.substring(0, serialValue.length()-1) + ')';
		}else{
			serialValue = '([empty set])';
		}
		
		
		return serialValue ;
	}
	
}