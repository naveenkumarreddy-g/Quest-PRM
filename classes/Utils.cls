/***************************************************************************************************************
Name : Utils
Created By : Reena (Appirio Offshore)
Created Date : 15 th December, 2010
Description : Class is used to add errors in Error log object.


***************************************************************************************************************/
public class Utils{

	public enum PhoneNumberParts{
		CountryCode,
		AreaCode,
		MainNumber,
		Extension
	}
	
	// Add exception error to error log
	public static void addErrorInLogForException(Exception ex, String source){
		ErrorLog__c err = new ErrorLog__c();
		err.Description__c = ex.getMessage() + '\n\n' + ex.getStackTraceString();
		err.Source__c = source;
		err.Severity__c = 'High';
		insert err;     
		
	}
	
	public static ErrorLog__c getErrorLogObj(String source, String error, String severity){
		ErrorLog__c err = new ErrorLog__c();
		err.Description__c = error;
		err.Source__c = source;
		err.Severity__c = severity;
		return err;
	}
	

	/**
	 * Check if a field has changed
	 */
	public static Boolean hasChanged(Object n, Object o) {
		
		if (n == null && o == null)
			return false;

		if (n != o)
			return true;
		
		return false;
	}

	/**
	 * Check if a field has been changed to a specific value
	 */
	public static Boolean hasChangesTo(Object v, Object n, Object o) {
		return (hasChanged(n,o) && n == v && o != v)? true : false;
	}

	/**
	 * Helper for field changes
	 */
	public static Boolean hasFieldChangedTo(String fn, Object v, sObject sn, sObject so) {
		Object n = sn.get(fn);
		Object o = so.get(fn);
		return hasChangesTo(v, n, o);
	}

	/**
	 * Load all an objects record types into a map based on the id
	 * @Author CRC
	 * @param String obj
	 * @return Map<String, RecordType>
	 */
	public static Map<String, RecordType> getRecordTypeIdMap(String obj) {
		List<RecordType> rtList = [SELECT Id, Name, DeveloperName
							   	   	   FROM RecordType
							   	   	   WHERE SobjectType = :obj];

		Map<String, RecordType> rtMap = new Map<String, RecordType>();
		for(RecordType rt : rtList)
			rtMap.put(rt.Id, rt);
			
		return rtMap;
	}

	/**
	 * Load all an objects record types into a map
	 * @param String obj
	 * @return Map<String, RecordType>
	 */
	public static Map<String, RecordType> getRecordTypes(String obj) {
		List<RecordType> rtList = [SELECT Id, Name, DeveloperName
							   	   	   FROM RecordType
							   	   	   WHERE SobjectType = :obj];

		Map<String, RecordType> rtMap = new Map<String, RecordType>();
		for(RecordType rt : rtList)
			rtMap.put(rt.DeveloperName, rt);

		return rtMap;
	}

	/**
	 * Convert record type map to be mapped by id instead, doing this saves a query
	 */
	public static Map<String, RecordType> toRecordTypeIdMap(Map<String, RecordType> convert) {
		List<RecordType> rtList = convert.values();

		Map<String, RecordType> rtMap = new Map<String, RecordType>();
		for(RecordType rt : rtList)
			rtMap.put(rt.Id, rt);
			
		return rtMap;
	}

	/**
	 * Get Currency Settings from advanced currency management settings
	 */
	public static List<CurrencyType> getCurrencySettings() {
		List<CurrencyType> curTypes = [SELECT Id, IsCorporate, IsoCode, ConversionRate, DecimalPlaces FROM CurrencyType WHERE IsActive=true];

		return curTypes;
	}

	/**
	 * Get Currency Types map by currecny code
	 */
	public static Map<String, CurrencyType> getCurrencyMapByCode(){

		Map<String, CurrencyType> codeMap = new Map<String, CurrencyType>();
		
		for (CurrencyType t: Utils.getCurrencySettings()) {
			codeMap.put(t.IsoCode.toUpperCase(), t);
		}
		return codeMap;
	}



	// Getters
	
	public static Boolean isLeadAccountGroupAssignmentOn(){
		return CustomSettings.TriggerSwitch('Lead_Account_Group_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isLeadTerritoryAssignmentOn(){
		return CustomSettings.TriggerSwitch('Lead_Territory_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isResponseAccountGroupAssignmentOn(){
		return CustomSettings.TriggerSwitch('Response_Account_Group_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isResponseTerritoryAssignmentOn(){
		return CustomSettings.TriggerSwitch('Response_Territory_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isAccountAccountGroupAssignmentOn(){
		return CustomSettings.TriggerSwitch('Account_Account_Group_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isAccountTerritoryAssignmentOn(){
		return CustomSettings.TriggerSwitch('Account_Territory_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isAccGrpProdGrpProductCriteriaUpdateOn(){
		return CustomSettings.TriggerSwitch('AccGrpProdGrp_Product_Criteria_Update').Trigger_Function__c;
	}
	
	public static Boolean isActivityTerritoryAssignmentOn(){
		if(Test.isRunningTest()){
			return true;
		}
		return CustomSettings.TriggerSwitch('Activity_Territory_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isEmailCriteriaProductCriteriaUpdateOn(){
		return CustomSettings.TriggerSwitch('Email_Criteria_Product_Criteria_Update').Trigger_Function__c;
	}
	
	public static Boolean isNameCriteteriaUpdateOn(){
		return CustomSettings.TriggerSwitch('NameCriteria_AccGrpMasterPrCrit_Update').Trigger_Function__c;
	}
	
	public static Boolean isDomainCriteriaProductCriteriaUpdateOn(){
		return CustomSettings.TriggerSwitch('DomCriteria_AccGrpMasterPrCrit_Update').Trigger_Function__c;
	}
	
	public static Boolean isOObTerritoryToCustomTerritoryUpdateOn(){
		return CustomSettings.TriggerSwitch('OOBTerritory_To_CustomTerritory_Update').Trigger_Function__c;
	}
	
	public static Boolean isOpportunityTerritoryAssignmentOn(){
		return CustomSettings.TriggerSwitch('Opportunity_Territory_Assignment').Trigger_Function__c;
	}
	
	public static String getServerURL(){
		return ServerDomainURL__c.getInstance('Org_Domain').URL__c;
	}
	
	public static Boolean isContactRoleValidationOn(){
		return CustomSettings.TriggerSwitch('Contact_Role_Validation').Trigger_Function__c;
	}
	
	public static Boolean isPartnerRoleValidationOn(){
		return CustomSettings.TriggerSwitch('Partner_Role_Validation').Trigger_Function__c;
	}
	
	public static Boolean isDomainAssignmentOn(){
		return CustomSettings.TriggerSwitch('DomainCriteriaAssignment').Trigger_Function__c;
	}

	public static Boolean isProdLineItemProdInterestAssignmentOn(){
		return CustomSettings.TriggerSwitch('Prod_Line_Item_PI_Assignment').Trigger_Function__c;
	}
	
	public static Boolean isProdLineItemAccGroupAssignmentOn(){
		return CustomSettings.TriggerSwitch('Prod_Line_Item_AG_Assignment').Trigger_Function__c;
	}

	public static Boolean isProdLineItemTerritoryAssignmentOn(){
		return CustomSettings.TriggerSwitch('Prod_Line_Item_Territory_Assignment').Trigger_Function__c;
	}    
	
	public static Boolean isDellOpportunityIntegrationOn(){
		return CustomSettings.TriggerSwitch('Dell_Opportunity_Integration').Trigger_Function__c;
	}
	
	public static Boolean isDellIntegrationObjectPopulationOn(){
		return CustomSettings.TriggerSwitch('DellIntegrationObjectPopulation').Trigger_Function__c;
	}
	
	public static void setAccountAccountGroupAssignmentSwitch(Boolean switchOn){
		Trigger_Switch__c.getInstance('Account_Account_Group_Assignment').Trigger_Function__c = switchOn;
	}
	
	public static void setAccountTerritoryAssignmentSwitch(Boolean switchOn){
		Trigger_Switch__c.getInstance('Account_Territory_Assignment').Trigger_Function__c = switchOn;
	}

	public static String GetPhoneNumPart(String phone, PhoneNumberParts part){
		String value = null;
		
		final String regexpattern = '^(?:[\\+]?[\\(]?([\\d]{1,3})[\\s\\-\\.\\)]+)?(?:[\\(]?([\\d]{1,3})[\\s\\-\\/\\)]+)([2-9][0-9\\s\\-\\.]{6,}[0-9])(?:[\\s\\D]+([\\d]{1,5}))?$';
		
		Pattern p = Pattern.compile(regexpattern);
		Matcher m = p.matcher(phone);
		
		if (m.find()) {
			if(part == Utils.PhoneNumberParts.CountryCode){
				value = m.group(1);             
			}else if(part == Utils.PhoneNumberParts.AreaCode){
				value = m.group(2);             
			}else if(part == Utils.PhoneNumberParts.MainNumber){
				value = m.group(3);             
			}else if(part == Utils.PhoneNumberParts.Extension){
				value = m.group(4);             
			}               
		}
		
		return value;
	}
	
	private static Map<Id, String> OppNameMap = new Map<Id, String>();
	public static Map<Id, String> OpportunityNameMap{
		get{ return OppNameMap;}
	}
	public static boolean NameCriteriaTriggerExceptionTest = false;
	public static boolean EmailCriteriaTriggerExceptionTest = false;
	public static boolean OOBTerritoryTriggerExceptionTest = false;
	public static boolean DomainCriteriaExceptionTest = false;
	
 
	// ***********************************************************************************
	//                      To get dependent picklist values
	//  **********************************************************************************
	
	/*
	 
	NOTE:  This is a more straightforward way of getting dependent picklist values, going through the metadata...however it makes test classes fail due to no callouts allowed.
			So each test class that uses the method needs a "mock" class manually setting up the custom field metadata picklist values.  Frustrating.
	
	public static map<object, list<string>> getDependentPicklistValues (string objectDotField)
	{
		map<object, list<string>> ret = new map<object, list<string>>();
		
		MetadataService.MetadataPort service = MetadataService_PopulatePicklist.createService();  
		MetadataService.CustomField customField = (MetadataService.CustomField) service.readMetadata('CustomField', new String[] { objectDotField }).getRecords()[0];
		MetadataService.valueSet values = customField.valueset;	
		
		//Metadata.customField.ValueSet has 2 properties - ValueSetValueDefinition and ValueSettings.  
		//Metadata.ValueSetValueDefinition has a list of CustomValue --> this gives a list of all picklist values and whether they're active or not
		//Metadata.ValueSettings list --> this is the mapping to the controlling field.  It has ControllngFieldValue list which is the list of parent picklist values

		//This seems to automatically exclude any inactive values since when inactivating a picklist entry it removes it from the mapping.  When
		//reactivating a picklist value you need to remap it.
		
		//We also don't care about dependent picklist values that have no controlling mapping.  They would be inaccessible anyway.
		
		 if (values.valuesettings == null || values.valuesettings.size() == 0) return ret;
		
		for (integer i = 0; i< values.valuesettings.size(); i++)	// describes each picklist entry
		{
			MetadataService.valueSettings v = customField.valueset.valuesettings[i];
			
			for (integer j = 0; j< v.controllingFieldValue.size(); j++)
			{
				if (!ret.containskey(v.controllingFieldValue[j]))
					ret.put(v.controllingfieldvalue[j], new list<string>());
				ret.get(v.controllingFieldValue[j]).add(v.valueName);
				
				system.debug('value = ' + v.valuename + ' : controlled by = ' + v.controllingfieldvalue[j]);
			}
		}        
		
		return ret;
	}
	*/

	
	public static Map<Object,List<String>> getDependentPicklistValues( Schema.sObjectField dependToken )
	{
		Schema.DescribeFieldResult depend = dependToken.getDescribe();
		Schema.sObjectField controlToken = depend.getController();
		
		system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : depend ' + depend);        
		system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : controlToken ' + controlToken);        

		if ( controlToken == null ) return null;
		Schema.DescribeFieldResult control = controlToken.getDescribe();
		List<Schema.PicklistEntry> controlEntries =
			(   control.getType() == Schema.DisplayType.Boolean
			 ?   null
			 :   control.getPicklistValues()
			);
		
		system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : control ' + control);        
		system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : controlEntries ' + controlEntries);        
		
		String base64map = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
		Map<Object,List<String>> dependentPicklistValues = new Map<Object,List<String>>();
		for ( Schema.PicklistEntry entry : depend.getPicklistValues() ) if ( entry.isActive() )
		{
			List<String> base64chars =
				String.valueOf
				(   ((Map<String,Object>) JSON.deserializeUntyped( JSON.serialize( entry ) )).get( 'validFor' )
				).split( '' );
			
			system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : base64chars ' + base64chars);        
			
			if (base64chars == null || base64chars.size() == 0 || (base64chars.size() == 1 && (base64chars[0] == null || base64chars[0] == '') )) 
				continue;

			for ( Integer index = 0; index < (controlEntries != null ? controlEntries.size() : 2); index++ )
			{
				Object controlValue =
					(   controlEntries == null
					 ?   (Object) (index == 1)
					 :   (Object) (controlEntries[ index ].isActive() ? controlEntries[ index ].getLabel() : null)
					);
				
				system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : controlValue ' + controlValue);        
				
				Integer bitIndex = index / 6, bitShift = 5 - Math.mod( index, 6 );

				system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : bitIndex ' + bitIndex);        
				system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : bitShift ' + bitShift);        

				try {                
				if  (   controlValue == null
					 ||  (base64map.indexOf( base64chars[ bitIndex ] ) & (1 << bitShift)) == 0
					) continue;
				} catch (Exception ex) { continue ; }
				
				if ( !dependentPicklistValues.containsKey( controlValue ) )
				{
					dependentPicklistValues.put( controlValue, new List<String>() );
				}
				dependentPicklistValues.get( controlValue ).add( entry.getLabel() );

				system.debug(LoggingLevel.fine, 'utils.getDependentPicklistValues : added ' + controlValue + ' = ' + entry.getLabel());        
			}
		}
		return dependentPicklistValues;
	}
	
	public static map<string, map<string, list<string>>> getThreeLevelPicklist(Schema.sObjectField middleField, Schema.sObjectField bottomField)
	{
		map<string, map<string, list<string>>> combos = new map<string, map<string, list<string>>>();
		Map<object,List<String>> level1 = getDependentPicklistValues(middleField);
		Map<object,List<String>> level2 = getDependentPicklistValues(bottomField);
		
		for (object top : level1.keyset())
		{
			Map<string, list<string>> x = new map<string, list<string>>();
			
			for (string mid : level1.get(top))
			{
				if (level2.containskey(mid))
				{
					//for (string bot : picklistSet.get(top).get(mid))
					//    system.debug(top + '|' + mid + '|' + bot);
					
					x.put(mid, level2.get(mid));
				}
				else
				{
					//system.debug(top + '|' + mid + '| NO THIRD LEVEL');
					x.put(mid, new list<string>());
				}
			}
			combos.put((string)top, x);
		}    
		
		return combos;
	}
}