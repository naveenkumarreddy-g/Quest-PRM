global class CaseCommitTimeMilestoneCalculator implements Support.MilestoneTriggerTimeCalculator {

	public static String COMMITTIME_MS = 'Commit Time';

	public Map<String, Integer> LevelMap(Integer bc, Integer pre, Integer adm, Integer lic) {

		return new Map<String, Integer>{
			'bcstandard' => bc,
			'premier' => pre,
			'admin' => adm,
			'license' => lic
		};
	}

	global Integer calculateMilestoneTriggerTime(String caseId, String milestoneTypeId){

		Case c = [SELECT Priority,SCP_Entitlement_Level__c, RecordType.DeveloperName FROM Case WHERE Id=:caseId];
        MilestoneType mt = [SELECT Name FROM MilestoneType WHERE Id=:milestoneTypeId];

		// get current milestone time in minutes
		list<CaseMilestone> cmList = [SELECT TargetResponseInMins, TimeRemainingInMins FROM CaseMilestone WHERE CaseId = :caseId AND MilestoneType.Name = :COMMITTIME_MS AND IsCompleted = false LIMIT 1];
        CaseMilestone cm = (cmList != null && cmList.size() > 0) ? cmList[0] : null;
        Integer currentminutes = (cm == null) ? null : cm.TargetResponseInMins;
        
		System.debug('CaseCommitTimeMilestoneCalculator.calculateMilestoneTriggerTime :: currentminutes = ' + currentminutes);

        //Get the remaining time in minutes
        String remainingMinutes = cm == null ? '' : cm.TimeRemainingInMins;
        integer remainingMins = (remainingMinutes != null && remainingMinutes.contains(':')) ? integer.valueof(remainingMinutes.split(':')[0]) : null;
        
		System.debug('CaseCommitTimeMilestoneCalculator.calculateMilestoneTriggerTime :: remainingMinutes = ' + remainingMinutes);
		System.debug('CaseCommitTimeMilestoneCalculator.calculateMilestoneTriggerTime :: remainingMins = ' + remainingMins);
		
		Map<String, Map<String, Integer>> commitTimeMap = new Map<String, Map<String, Integer>>{
			'Level 1' => LevelMap(60, 30, 720, 1440),
			'Level 2' => LevelMap(120, 60, 720, 1440),
			'Level 3' => LevelMap(240, 120, 720, 1440),
			'Level 4' => LevelMap(720, 240, 720, 1440)
		};

		//SCP_Technical_Support, SCP_Support_Admin, SCP_Licensing
		String key = 'bcstandard';

		if (c.RecordType.DeveloperName == 'SCP_Support_Admin') {
			key = 'admin';
		} else if (c.RecordType.DeveloperName == 'SCP_Licensing') {
			key = 'license';
		} else if (c.SCP_Entitlement_Level__c == 'Premier') {
			key='premier';
		}

		Integer commitTime = commitTimeMap?.get(c.Priority)?.get(key);

		System.debug('CaseCommitTimeMilestoneCalculator.calculateMilestoneTriggerTime :: calculated commit time = ' + commitTime);

		// Not allowed to extend commit time. but you can shorten it
		if ((currentminutes != null && currentminutes > 0 ) && commitTime > currentminutes)
			commitTime = currentminutes;

        // ADO 10481 Per misty:  The original requirements said we would not change the SLA commit To time if it
        //   would result in 30 minutes or less for the tech to meet the SLA.
        if (currentminutes != null && currentminutes > 0) 		
        {  
            integer elapsedMinutes = currentminutes - remainingmins;
            
            // less than 30 minutes remaining, automatic no change
            if (remainingMins != null && remainingMins <= 30)	
                commitTime = currentminutes;
            
            // if elapsed time is already more than new commit time, new commit date will be expired.  no change.
            else if (elapsedMinutes > commitTime)				
                commitTime = currentminutes;
            
            // if new time minus what i've already used (new time remaining) ends up less than 30 minutes, no change.
            else if (commitTime - elapsedMinutes < 30)
                commitTime = currentminutes;
        }
        
		System.debug('CaseCommitTimeMilestoneCalculator.calculateMilestoneTriggerTime :: commitTime = ' + commitTime);
		
		return commitTime;
	}


	
}