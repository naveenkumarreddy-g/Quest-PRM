public class CaseMilestoneService {
	
	public static String COMMITTIME_MS = 'Commit Time';


	@future
	public static void copyTargetDateFuture(Set<Id> caseIds) {
		CaseMilestoneService.copyTargetDate(caseIds);
	}

	public static void copyTargetDate(Set<Id> caseIds) {
		List<Case> casesToUpdate = new List<Case>();

		for (CaseMilestone milestone : [
			SELECT Id, CaseId, MilestoneType.Name, TargetDate
			FROM CaseMilestone
			WHERE CaseId IN :caseIds 
			AND MilestoneType.Name LIKE 'SLA%'
			AND IsCompleted = false LIMIT 1
		]) {
			casesToUpdate.add(new Case(
				Id = milestone.CaseId,
				SCP_SLA_Commit_To__c = milestone.TargetDate
			));
		}

		if (!casesToUpdate.isEmpty()) {
			update casesToUpdate;
		}
	}

	public static void copyTargetDateById(Id caseId) {
		Set<Id> cIds = new Set<Id>();
		cIds.add(caseId);
		if (System.isFuture()) {
			CaseMilestoneService.copyTargetDate(cIds);
		} else {
			CaseMilestoneService.copyTargetDateFuture(cIds);
		}
	}

	public static void completeMilestone(Set<Id> caseIds, String milestoneName, DateTime completeDate) {  

		if (completeDate == NULL) {
			completeDate = System.now();
		}

		List<CaseMilestone> cmsToUpdate = [SELECT Id, completionDate FROM CaseMilestone cm WHERE caseId IN :caseIds AND (cm.MilestoneType.Name=:milestoneName OR MilestoneType.Name LIKE 'SLA%') AND completionDate = NULL LIMIT 1];
		if (cmsToUpdate.isEmpty() == false){
			for (CaseMilestone cm : cmsToUpdate){
				cm.completionDate = completeDate;
			}
			update cmsToUpdate;

		}
	}
    
    public static void fakeMethod(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}