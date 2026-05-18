public class EntitlementOverrideHandler {

	@testVisible
	private static boolean runApplyOverrideOnce = true;
	public static boolean runApplyOverrideOnce() {
		if (runApplyOverrideOnce) {
			runApplyOverrideOnce = false;
			return true;
		} else {
			return runApplyOverrideOnce;
		}
	}
	
	public static void applyOverride(List<Entitlement_Override__c> overrides, Map<Id, Entitlement_Override__c> oldOverrides) {
		runApplyOverrideOnce = true;
		Map<Id, Entitlement_Override__c> applyOverrides = new Map<Id, Entitlement_Override__c>();
		Map<Id, Entitlement_Override__c> restoreOverrides = new Map<Id, Entitlement_Override__c>();
		Set<Id> entIds = new Set<Id>();
		// created with applied state or change to applied
		for (Entitlement_Override__c ov :overrides) {
			if ((oldOverrides == null && ov.Status__c == 'Applied') ||
				(oldOverrides != null && ov.Status__c == 'Applied' && oldOverrides.get(ov.Id)?.Status__c != 'Applied')) {
					applyOverrides.put(ov.Id, ov);
					entIds.add(ov.Entitlement__c);
			} else if (oldOverrides != null && oldOverrides.get(ov.Id)?.Status__c == 'Applied' &&  ov.Status__c != 'Applied') {
					System.debug('restore');
					restoreOverrides.put(ov.Id, ov);
					entIds.add(ov.Entitlement__c);
			}
		}

		List<Entitlement> entUpdates = new List<Entitlement>();
		List<Entitlement_Override__c> entOvUpdates = new List<Entitlement_Override__c>();

		Map<Id, Entitlement> ents = New Map<Id, Entitlement>([SELECT Id, StartDate, EndDate, Support_Level2__c, Source__c FROM Entitlement WHERE Id IN : entIds]);

		// Apply
		System.debug('EntitlementOverrideHandler.applyOverride :: applyOverrides = ' + applyOverrides);
		if (applyOverrides.size() > 0) {
			for (Id ovId: applyOverrides.keySet()) {

				Entitlement_Override__c a = applyOverrides.get(ovId);

				if (ents.containsKey(a.Entitlement__c)) {
					Entitlement ent = ents.get(a.Entitlement__c);

					String entPrev = JSON.serialize(ent);

					a.Entitlement_Config__c = entPrev;

					if (a.Start_Date__c != null)
						ent.StartDate = a.Start_Date__c;

					if (a.End_Date__c != null)
						ent.EndDate = a.End_Date__c;

					if (String.isNotBlank(a.Support_Level__c))
						ent.Support_Level2__c = a.Support_Level__c;

					ent.Source__c = 'Override';

					entUpdates.add(ent);
				}

			}
		}

		// Restore
		System.debug('EntitlementOverrideHandler.applyOverride :: restoreOverrides = ' + restoreOverrides);
		if (restoreOverrides.size() > 0) {
			for (Id ovId: restoreOverrides.keySet()) {

				Entitlement_Override__c a = restoreOverrides.get(ovId);

				if (ents.containsKey(a.Entitlement__c)) {
					Entitlement ent = ents.get(a.Entitlement__c);

					Entitlement entPrev = (Entitlement)JSON.deserialize(a.Entitlement_Config__c, SObject.class);
					System.debug('EntitlementOverrideHandler.applyOverride :: entPrev = ' + entPrev);

					a.Entitlement_Config__c = '';

					ent.StartDate = entPrev.StartDate;
					ent.EndDate = entPrev.EndDate;
					ent.Support_Level2__c = entPrev.Support_Level2__c;
					ent.Source__c = '';

					entUpdates.add(ent);
					
				}

			}
		}

		// save point? 
		if (entUpdates.size() > 0)
			update entUpdates;


	}


}