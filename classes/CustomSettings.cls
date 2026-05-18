public class CustomSettings {
	
	private static Map<String, Trigger_Switch__c> pTriggerSwitch = new Map<String, Trigger_Switch__c>();
	private static Map<String, NumberSetting__c> pNumberSetting = new Map<String, NumberSetting__c>();
	

	public static Trigger_Switch__c TriggerSwitch(String instance){
		//	Cache Instance of Setting into a Static Map Variable if it is Not Already There
		if(!pTriggerSwitch.containsKey(instance)){
			pTriggerSwitch.put(instance, Trigger_Switch__c.getInstance(instance));
		}

		//	Static Map Variable Returned for Every Subsequent Call
		return pTriggerSwitch.get(instance);
	}
	
	public static NumberSetting__c NumberSetting(String instance){
		//	Cache Instance of Setting into a Static Map Variable if it is Not Already There
		if(!pNumberSetting.containsKey(instance)){
			pNumberSetting.put(instance, NumberSetting__c.getInstance(instance));
		}

		//	Static Map Variable Returned for Every Subsequent Call
		return pNumberSetting.get(instance);
	}

	public static boolean exists(String instance) {
		return (Trigger_Switch__c.getInstance(instance)== null)? false : true;
	}
	
}