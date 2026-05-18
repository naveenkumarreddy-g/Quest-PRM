public with sharing class RecordTypeHelper {
	public enum NameLikeType {NONE, BEFORE, AFTER, BOTH}
	
	static private map <String, List<RecordType>> m_recordtypes = new map<String, List<RecordType>>(); 

	static public RecordType GetRecordType(String sObjectType, String RtName){
		return GetRecordType(sObjectType, RtName, NameLikeType.NONE);
	}
	
	static public RecordType GetRecordType(String sObjectType, String RtName, NameLikeType liketype){
		RecordType recordType = null;	// method returns single record type	
		
		List<RecordType> recordTypes = GetRecordTypes(sObjectType, RtName, liketype);
		if(recordTypes != null){
			if(recordTypes.size() > 0){
				recordType = recordTypes[0];
			}
		}
		
		return recordType;
	}
	
	static public RecordType GetRecordType(Id RecordTypeId){
		String key = RecordTypeId;
		List<RecordType> recordTypes = m_recordtypes.get(key);

		RecordType recordType = null;	// method returns single record type		

		//	Retrieve Recordtypes if Not Cached		
		if(recordTypes == null){
			String query = 'Select Id, Name From RecordType Where Id = \'' + RecordTypeId + '\'';

			recordTypes = database.query(query);
			m_recordtypes.put(key, recordTypes);
		}
		
		//	Retrieve Single Recordtype if RecordType List Has Been Created		
		if(recordTypes != null){
			m_recordtypes.put(key, recordTypes);
			if(recordTypes.size() > 0)
				recordType = recordTypes[0]; 
		}
		
		return recordType;
	}
	
	static public List<RecordType> GetRecordTypes(String sObjectType, String RtName, NameLikeType liketype){
		String key = getKey(sObjectType, RtName, liketype);
		List<RecordType> recordTypes = m_recordtypes.get(key);
		
		if(recordTypes == null){
			String query = getQuery(sObjectType, RtName, liketype);
			
			recordTypes = database.query(query);
			if(recordTypes != null){
				m_recordtypes.put(key, recordTypes);
			}
		}
		
		return recordTypes;
	}
	
	static private String getKey(String sObjectType, String RtName, NameLikeType liketype){
		String liketypeStr = 'null';

		//	NameLikeType.NONE - lk0, NameLikeType.BEFORE - lk1, NameLikeType.AFTER - lk2, NameLikeType.BOTH - lk3,
		if(liketype == null)
			liketypeStr = 'null';
		if(liketype == NameLikeType.None)
			liketypeStr = 'lk0';
		if(liketype == NameLikeType.BEFORE)
			liketypeStr = 'lk1';
		if(liketype == NameLikeType.AFTER)
			liketypeStr = 'lk2';
		if(liketype == NameLikeType.BOTH)
			liketypeStr = 'lk3';
		
		return 
			((sObjectType == null) ? 'null' : sObjectType) + '_' +
			((RtName == null) ? 'null' : RtName) +  '_' +
			liketypeStr;
	}
	
	static private String getQuery(String sObjectType, String RtName, NameLikeType liketype){
		String base_query = 'Select Id, Name From RecordType Where sObjectType = ';
		String ret_query = null;
		
		String namecrit = '';
		
		//	Add Name Criteria Only if RecordType Name is Not Specified
		if(RtName != null){
			if(liketype == NameLikeType.NONE)
				namecrit = ' AND Name = \'' + RtName + '\'';

			if(liketype == NameLikeType.BEFORE)
				namecrit = ' AND Name = \'%' + RtName + '\'';

			if(liketype == NameLikeType.AFTER)
				namecrit = ' AND Name = \'' + RtName + '%\'';

			if(liketype == NameLikeType.BOTH)
				namecrit = ' AND Name = \'%' + RtName + '%\''; 	
		}
		
		ret_query = base_query + '\'' + sObjectType + '\'' + namecrit;
		
		return ret_query;
	}
}