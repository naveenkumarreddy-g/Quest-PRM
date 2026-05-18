public class LWCUtils {
	
	@AuraEnabled(cacheable=true)
	public static List<SObject> getMetadataRecords(String metadataTypeApiName) {
		try {
			String fullTypeName = metadataTypeApiName.endsWith('__mdt') ? metadataTypeApiName : metadataTypeApiName + '__mdt';

			Map<String, Schema.SObjectField> fieldsMap = Schema.getGlobalDescribe().get(fullTypeName).getDescribe().fields.getMap();
			List<String> fieldNames = new List<String>();
			for (String fieldName : fieldsMap.keySet())
				fieldNames.add(fieldName);


			String soql = 'SELECT ' + String.join(fieldNames, ',') + ' FROM ' + fullTypeName;
			List<SObject> records = Database.query(soql);
			return records;
		} catch (Exception e) {
			throw new AuraHandledException('Error fetching MDT records: ' + e.getMessage());
		}
	}

	@AuraEnabled(cacheable=true)
	public static SObject getMetadataRecordByDeveloperName(String metadataTypeApiName, String developerName) {
		try {
			String fullTypeName = metadataTypeApiName.endsWith('__mdt') ? metadataTypeApiName : metadataTypeApiName + '__mdt';

			Map<String, Schema.SObjectField> fieldsMap = Schema.getGlobalDescribe().get(fullTypeName).getDescribe().fields.getMap();
			List<String> fieldNames = new List<String>();
			for (String fieldName : fieldsMap.keySet())
				fieldNames.add(fieldName);

			String soql = 'SELECT ' + String.join(fieldNames, ',') + ' FROM ' + fullTypeName + ' WHERE DeveloperName = :developerName LIMIT 1';
			List<SObject> records = Database.query(soql);
			return records.isEmpty() ? null : records[0];
		} catch (Exception e) {
			throw new AuraHandledException('Error fetching MDT record: ' + e.getMessage());
		}
	}
}