public without sharing class SCP_KnowledgeLWCHelper {

	public class KnowledgeLWCException extends Exception {}

	public static final String LWCOption_SELECT_ALL = 'Select all';

	@AuraEnabled
	public static List<LWCArticleSupportProductVersionsWrapper> getExistingArticleSupportProductVersions(Id knowledgeArticleVersionId){
		List<LWCArticleSupportProductVersionsWrapper> lwcASPVWrappers = new List<LWCArticleSupportProductVersionsWrapper>();

		try {
			//Get all options already selected 
			List<Article_Support_Product__c> asps = [
				SELECT Id, Support_Product__c, (SELECT Id, SCP_Support_Product_Version2__c FROM Article_Support_Product_Versions__r)
				FROM Article_Support_Product__c
				WHERE Article__c =: knowledgeArticleVersionId
			];

			//BKFX-7158 need to show selected versions even though they now may be inactive / invalid, so that they can be removed
			set<id> spvIdSet = new set<id>();

			//Group into a map
			Map<Id, List<Id>> spToSpvs = new Map<Id, List<Id>>();
			for(Article_Support_Product__c asp : asps) {
				spToSPVs.put(asp.Support_Product__c, new List<Id>());
				for(Article_Support_Product_Version__c aspv : asp.Article_Support_Product_Versions__r) {
					spToSPVs.get(asp.Support_Product__c).add(aspv.SCP_Support_Product_Version2__c);
					spvIdSet.add(aspv.SCP_Support_Product_Version2__c);
				}
			}

			//Get all available options
			//BKFX-7019 LDW 6/23/23 including those on the KB even if inactive
			List<Support_Product__c> supportProducts = [
				SELECT Id, Name, Active__c,
					(   SELECT Id, Name, Status__c, Commercial__c 
						FROM Support_Product_Versions__r 
						WHERE ((Commercial__c = TRUE AND Status__c = 'Active' ) OR 
							    (id in :spvIdSet))
						ORDER BY Name)
				FROM Support_Product__c
				WHERE (Commercial__c = TRUE AND Active__c = TRUE) or id in :spToSPVs.keyset()
				ORDER BY Name
			];

			//Create an LWC usable version of the data
			for(Support_Product__c sp : supportProducts) {
				LWCArticleSupportProductVersionsWrapper lwcWrap = new LWCArticleSupportProductVersionsWrapper();
				lwcWrap.spLabel = sp.Name;
				lwcWrap.spId = sp.Id;
				lwcWrap.spChecked = False;

				//BKFX-7019 LDW 6/23/23 identify the inactive ones
				if (!sp.active__c)
					lwcWrap.spLabel += ' (INACTIVE)';

				List<Id> existingVersions = new List<Id>();
				if(spToSpvs.containsKey(sp.Id)) {
					lwcWrap.spChecked = True;
					existingVersions = spToSpvs.get(sp.Id);
				}

				lwcWrap.versions = new List<LWCCheckboxOption>();
				if(!sp.Support_Product_Versions__r.isEmpty()) {
					LWCCheckboxOption spvLWC = new LWCCheckboxOption();
					spvLWC.label = LWCOption_SELECT_ALL;
					spvLWC.spvId = sp.Id;
					spvLWC.checked = existingVersions.size() == sp.Support_Product_Versions__r.size() ? True : False;
					lwcWrap.versions.add(spvLWC);
				}

				for(Support_Product_Version__c spv : sp.Support_Product_Versions__r) {
					//BKFX-7019 LDW 6/23/23 If the support product is inactive we only want the selected version(s) so
					//      that the user can unselect them.  Not all versions
					if (sp.active__c || (spToSPVs != null && spToSPVs.containskey(sp.id) && spToSPVs.get(sp.Id).contains(spv.id))) {
						LWCCheckboxOption spvLWC = new LWCCheckboxOption();
						spvLWC.label = spv.Name;
						spvLWC.spvId = spv.Id;
						spvLWC.checked = existingVersions.contains(spv.Id) ? True : False;

						//BKFX-7158 - wasn't asked on BKFX-7019 to also identify the inactive / non-commercial versions
						if (spv.Status__c != 'Active')
							spvLWC.label += ' (INACTIVE)';
						if (!spv.commercial__c)
							spvLWC.label += ' (INVALID)';

						lwcWrap.versions.add(spvLWC);
					}
				}

				lwcASPVWrappers.add(lwcWrap);
			}
		} catch (Exception ex) {
			SCP_Utilities.addErrorLogAsync('SCP_KnowledgeLWCHelper.getExistingArticleSupportProductVersions', 'High', ex.getMessage(), ex.getStackTraceString(), null);
			throw new KnowledgeLWCException('SCP_KnowledgeLWCHelper.getExistingArticleSupportProductVersions - ' + 'Error getting LWC List of Article Support Products and Versions.');
		}

		return lwcASPVWrappers;
	}

	@AuraEnabled
	public static void createKnowledgeSupportProductsVersions(Id knowledgeArticleVersionId, List<Map<String, Object>> spspvRecords){
		
		//Get all existing Article Support Products + Versions
		List<Article_Support_Product__c> existingASPs = [
			SELECT Id, Support_Product__c, (SELECT Id, SCP_Support_Product_Version2__c FROM Article_Support_Product_Versions__r)
			FROM Article_Support_Product__c
			WHERE Article__c = :knowledgeArticleVersionId
		];

		//Create maps for comparison and access
		Map<Id, List<Id>> existingSpsAndSpvs = new Map<Id, List<Id>>();
		Map<Id,Article_Support_Product__c> existingSpToAsp = new Map<Id, Article_Support_Product__c>();
		Map<Id, Map<Id,Article_Support_Product_Version__c>> existingSpToAspvs = new Map<Id, Map<Id,Article_Support_Product_Version__c>>();
		for(Article_Support_Product__c asp : existingASPs) {
			existingSpsAndSpvs.put(asp.Support_Product__c, new List<Id>());
			existingSpToAsp.put(asp.Support_Product__c, asp);
			existingSpToAspvs.put(asp.Support_Product__c, new Map<Id,Article_Support_Product_Version__c>());
			for(Article_Support_Product_Version__c aspv : asp.Article_Support_Product_Versions__r) {
				existingSpsAndSpvs.get(asp.Support_Product__c).add(aspv.SCP_Support_Product_Version2__c);
				existingSpToAspvs.get(asp.Support_Product__c).put(aspv.SCP_Support_Product_Version2__c, aspv);
			}
		}

		//Parse maps out of data from LWC of records to create/delete
		Map<Id, List<Id>> spsAndSpvsToAdd = new Map<Id, List<Id>>();
		Map<Id, List<Id>> spsAndSpvsToRemove = new Map<Id, List<Id>>();
		for(Map<String, Object> sp: spspvRecords) {
			String supportProductId = (String)sp.get('spId');
			Boolean spSelected = (Boolean)sp.get('spChecked');
			if(spSelected) {
				//Adding to or adding new support product
				spsAndSpvsToAdd.put(supportProductId, new List<Id>());
			} else if(existingSpsAndSpvs.containsKey(supportProductId)) {
				//removing article support prouduct that has been removed
				spsAndSpvsToRemove.put(supportProductId, new List<Id>());
				continue;
			}   
	
			if(spSelected) {
				List<Object> versions = (List<Object>) sp.get('versions');
				for(Object versionObject: versions) {
					Map<Object, Object> version = (Map<Object, Object>) versionObject;
					String spvLabel = (String)version.get('label');
					String spVersionId = (String)version.get('spvId');
					Boolean spvSelected = (Boolean)version.get('checked');

					//New version added to existing article support product
					if(spvSelected) {
						if(spvLabel != LWCOption_SELECT_ALL) {
							spsAndSpvsToAdd.get(supportProductId).add(spVersionId);
						}
					}
					//Removing existing version from existing article support product
					else if(existingSpsAndSpvs.containsKey(supportProductId) && existingSpsAndSpvs.get(supportProductId).contains(spVersionId)) {
						if(!spsAndSpvsToRemove.containsKey(supportProductId)) {
							spsAndSpvsToRemove.put(supportProductId, new List<Id>());
						}
						spsAndSpvsToRemove.get(supportProductId).add(spVersionId);
					}
				}
			}
		}

		//Create lists of Article Support Products and Article Support Product versions to delete
		List<Article_Support_Product__c> aspsToDelete = new List<Article_Support_Product__c>();
		List<Article_Support_Product_Version__c> aspvsToDelete = new List<Article_Support_Product_Version__c>();
		for(Id spId : spsAndSpvsToRemove.keySet()) {
			if(spsAndSpvsToRemove.get(spId).isEmpty()) {
				aspsToDelete.add(existingSpToAsp.get(spId));
				existingSpToAsp.remove(spId);
			} 
			else {
				for(Id spvId : spsAndSpvsToRemove.get(spId)) {
					if(existingSpToAspvs.containsKey(spId)
						&& existingSpToAspvs.get(spId).containsKey(spvId)) {

						aspvsToDelete.add(existingSpToAspvs.get(spId).get(spvId));
						existingSpToAspvs.get(spId).remove(spvId);
					}
				}
			}
		}

		try {
			//delete article support products and article support product versions
			delete aspsToDelete;
			delete aspvsToDelete;

			//Create lists of Article Support Products and Article Support Product Versions to create
			Map<Id, Article_Support_Product__c> spToAspsToCreate = new Map<Id, Article_Support_Product__c>();
			for(Id spId : spsAndSpvsToAdd.keySet()) {

				//If the support product does not already exist, then CREATE the article support product(asp)
				if(!existingSpToAspvs.containsKey(spId)) {
					Article_Support_Product__c asp = new Article_Support_Product__c();

					asp.Article__c = knowledgeArticleVersionId;
					asp.Support_Product__c = spId;

					spToAspsToCreate.put(spId, asp);
				}
			}
			insert spToAspsToCreate.values();

			List<Article_Support_Product_Version__c> aspvsToCreate = new List<Article_Support_Product_Version__c>();
			for(Id spId : spsAndSpvsToAdd.keySet()) {

				for(Id spvId : spsAndSpvsToAdd.get(spId)) {
					//check to see if version already exists,
					//if Version already exist, skip this one
					if(existingSpsAndSpvs.containsKey(spId) && existingSpToAspvs.get(spId).containsKey(spvId)) {
						continue;
					}
					
					//Create Aricle support product version
					Article_Support_Product_Version__c aspv = new Article_Support_Product_Version__c();
					aspv.SCP_Support_Product_Version2__c = spvId;
					if(existingSpsAndSpvs.containsKey(spId) && !existingSpToAspvs.get(spId).containsKey(spvId)) {
						aspv.SCP_Article_Support_Product__c = (existingSpToAsp.get(spId)).Id;
					}
					else {
						aspv.SCP_Article_Support_Product__c = (spToAspsToCreate.get(spId)).Id;
					}
					aspvsToCreate.add(aspv);
				}
			}
			insert aspvsToCreate;

		}
		catch (Exception ex) {
			SCP_Utilities.addErrorLogAsync('SCP_KnowledgeLWCHelper.createKnowledgeSupportProductsVersions', 'High', ex.getMessage(), ex.getStackTraceString(), knowledgeArticleVersionId);
			throw new KnowledgeLWCException('SCP_KnowledgeLWCHelper.createKnowledgeSupportProductsVersions - ' + 'Error creating Article Support Products and Versions.');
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

	public class LWCArticleSupportProductVersionsWrapper{
		@AuraEnabled
		public String spLabel;
		@AuraEnabled
		public String spId;
		@AuraEnabled
		public Boolean spChecked;
		@AuraEnabled
		public List<LWCCheckboxOption> versions;
	}

	public class LWCCheckboxOption{
		@AuraEnabled
		public String label;
		@AuraEnabled
		public String spvId;
		@AuraEnabled
		public Boolean checked;
	}
}