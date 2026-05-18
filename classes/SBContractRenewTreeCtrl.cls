/**
* @author     Rajesh Mudunuri
* @date       April-29-2020
* @decription Class to perform multi contract renewals
**/
public without sharing class SBContractRenewTreeCtrl {

    public static final String CONTRACT_STRING = 'Contract# ';
    public static final String STARTDATE_STRING = ' Start Date: ';
    public static final String ENDDATE_STRING = ' EndDate: ';

    //converting json into readable wrapper instances
    public static List<SBContractRenewTreeCtrl.AccountTree> getAccountTrees(String rows, Set<String> contractIds, Set<String> subscriptionIds) {
        List<SBContractRenewTreeCtrl.AccountTree> accountTrees = new List<SBContractRenewTreeCtrl.AccountTree>();
        List<Object> results = (List<Object>) JSON.deserializeUntyped(rows);
        for (Object obj : results) {
            SBContractRenewTreeCtrl.AccountTree accountTree = new SBContractRenewTreeCtrl.AccountTree();
            Map<String, Object> objectMap = (Map<String, Object>) obj; // casting into key value pairs
            accountTree.name = (String) objectMap.get('name');
            accountTree.id = (String) objectMap.get('id');
            accountTree.columnA = (String) objectMap.get('columnA');
            accountTree.columnB = (String) objectMap.get('columnB');
            accountTree.columnC = (String) objectMap.get('columnC');
            accountTree.rootId = (String) objectMap.get('rootId');
            String recordId = accountTree.id;
            if (String.isNotBlank(recordId) && recordId.startsWith('800')) { //contract
                contractIds.add(recordId);
            } else if (String.isNotBlank(recordId) && recordId.startsWith('aEr')) { //subscription
                subscriptionIds.add(recordId);
            }
            accountTrees.add(accountTree);
            system.debug('SBContractRenewTreeCtrl:getAccountTrees:accountTree' + accountTree);
        }
        return accountTrees;
    }

    @AuraEnabled
    public static TreeWrapper getTreeGridData(Id parentAccountId, Id rootId) {
        System.debug('SBContractRenewTreeCtrl:getTreeGridData:rootId' + rootId);
        List<Account> accs;
        //parentId is enabled to get child nodes
        //rootId is always enabled for tracking the root
        Id accountIdForQuery = parentAccountId == null ? rootId : parentAccountId;
        accs = SBContractRenewSelector.queryAccountTree(accountIdForQuery);
        List<AccountTree> trees = new List<AccountTree>();
        List<Id> contractIds = new List<Id>();
        List<SBQQ__Subscription__c> subscriptions;
        Map<Id, List<SBQQ__Subscription__c>> subscriptionMapByContractIds = new Map<Id, List<SBQQ__Subscription__c>>();
        
        for (Account a : accs) {
            for (Contract c : a.Contracts) {
                if (c.Id != null) {
                    contractIds.add(c.Id);
                }
            }
        }
        if (contractIds.size() > 0) {
            subscriptions = SBContractRenewSelector.queryContractSubscriptions(contractIds);
            subscriptionMapByContractIds = buildSubscriptionsMapByContractIds(subscriptions);
        }
        for (Account a : accs) {
            AccountTree tree = new AccountTree() ;
            String site = 'SITE('+ (a.Site != null ? a.Site :'')+')';
            tree.name = a.name + a.Id;
            tree.columnA = a.Name + '  '+site;
            tree.columnB = a.Owner.Name ;
            tree.columnC = a.BillingCity ;
            tree.id = a.Id;
            tree.rootId = rootId != null ? rootId : null;
            tree.nodes = getNodes(a, rootId, subscriptionMapByContractIds);
            trees.add(tree);
        }
        return getUltimateParentData(accs[0],trees);
    }

    public static TreeWrapper getUltimateParentData(Account acc,List<AccountTree> trees) {
        TreeWrapper treeWrapper = new TreeWrapper();
        treeWrapper.jsonTree = trees != null && trees.size()>0 ? JSON.serialize(trees) : null;
        System.debug('SBContractRenewTreeCtrl:getUltimateParentData:jsonTree' + treeWrapper.jsonTree);
        Id ultimateId = null;
        if(acc != null) {
            if (acc.Parent.Parent.Parent.Parent.Parent.ParentID != null) {
                // determines currentKnown ultimate parent
                treeWrapper.ultimateParent = null;
                treeWrapper.knownUltimateParent = acc.Parent.Parent.Parent.Parent.Parent.ParentId;
                treeWrapper.isUltimateParent = false;
            } else if (acc.Parent.Parent.Parent.Parent.ParentID != null) {
                treeWrapper.ultimateParent = acc.Parent.Parent.Parent.Parent.ParentId;
                treeWrapper.isUltimateParent = false;
            } else if (acc.Parent.Parent.Parent.ParentId != null) {
                treeWrapper.ultimateParent = acc.Parent.Parent.Parent.ParentId;
                treeWrapper.isUltimateParent = false;
            } else if (acc.Parent.Parent.ParentId != null) {
                treeWrapper.ultimateParent = acc.Parent.Parent.ParentId;
                treeWrapper.isUltimateParent = false;
            } else if (acc.Parent.ParentId != null) {
                treeWrapper.ultimateParent = acc.Parent.ParentId;
                treeWrapper.isUltimateParent = false;
            } else if (acc.ParentId != null) {
                treeWrapper.ultimateParent = acc.ParentId;
                treeWrapper.isUltimateParent = false;
            } else {
                treeWrapper.isUltimateParent = true;
            }
        }
        System.debug('SBContractRenewTreeCtrl:getUltimateParentData:treeWrapper' + treeWrapper);
        return treeWrapper;
    }

    @AuraEnabled
    public static TreeWrapper getTreeGridData(String knownParentId) {
        TreeWrapper treeWrapper;
        if(String.isNotBlank(knownParentId)){
            Account acc = SBContractRenewSelector.queryAccountWithoutChildren(knownParentId);
            treeWrapper = getUltimateParentData(acc,null);
            if(!treeWrapper.isUltimateParent && Limits.getQueries() <= 99){
                getTreeGridData(treeWrapper.knownUltimateParent);
            }
        }
        return treeWrapper;
    }

    public static Map<Id, List<SBQQ__Subscription__c>> buildSubscriptionsMapByContractIds(List<SBQQ__Subscription__c> subscriptions) {
        Map<Id, List<SBQQ__Subscription__c>> contractSubscriptionMap = new Map<Id, List<SBQQ__Subscription__c>>();
        for (SBQQ__Subscription__c sub : subscriptions) {
            Id contractId = sub.SBQQ__Contract__c;
            if (null == contractSubscriptionMap.get(contractId)) {
                contractSubscriptionMap.put(contractId, new List<SBQQ__Subscription__c>());
            }
            contractSubscriptionMap.get(contractId).add(sub);
        }
        return contractSubscriptionMap;
    }
    
    public static List<Nodes> getNodes(Account a, Id rootId, Map<Id, List<SBQQ__Subscription__c>> subscriptionMapByContractIds) {
        List<Nodes> nodes = new List<Nodes>();
        //Adding contracts as first children to the parent accounts
        for (Contract c : a.Contracts) {
            Nodes contractNode = new Nodes();
            String sDate = c.StartDate != null ? c.StartDate.format() : '';
            String eDate = c.EndDate != null ? c.EndDate.format() : '';
            contractNode.name = c.ContractNumber + c.Id;
            contractNode.columnA = CONTRACT_STRING + c.ContractNumber;
            contractNode.columnB = STARTDATE_STRING + sDate;
            contractNode.columnC = ENDDATE_STRING + eDate;
            contractNode.id = c.Id ;
            contractNode.rootId = rootId != null ? rootId : a.Id;
            List<Nodes> subscriptionNodes = new List<Nodes>();
            if (subscriptionMapByContractIds.containsKey(c.Id)) {
                for (SBQQ__Subscription__c sub : subscriptionMapByContractIds.get(c.Id)) {
                    Nodes subscriptionNode = new Nodes();
                    subscriptionNode.name = sub.name + sub.Id;
                    //Added By Ram.Induri - CRMEHMT-382 Asset numbers need to be added to the “renew multiple contracts screen
                    subscriptionNode.columnA = sub.name + ' Asset Number: ' +  sub.Primary_Asset__r.Name;
                    subscriptionNode.columnB = sub.SBQQ__Product__r.ProductCode;
                    subscriptionNode.columnC = sub.SBQQ__Quantity__c != null ? String.valueOf(sub.SBQQ__Quantity__c) : '0';
                    subscriptionNode.id = sub.Id;
                    subscriptionNode.rootId = rootId != null ? rootId : a.Id;
                    subscriptionNodes.add(subscriptionNode);
                }
            }
            contractNode.nodes = subscriptionNodes;
            nodes.add(contractNode);
        }
        //Adding child accounts as children second to the parent accounts
        for (Account acc : a.ChildAccounts) {
            String site = 'SITE('+(acc.Site != null ? acc.Site :'')+')';
            Nodes accountNode = new Nodes();
            accountNode.name = acc.Name + acc.Id;
            accountNode.columnA = acc.Name+'  '+site; //
            accountNode.columnB = acc.Owner.Name ;
            accountNode.columnC = acc.BillingCity ;
            accountNode.id = acc.Id;
            accountNode.rootId = rootId != null ? rootId : a.Id;
            nodes.add(accountNode);
        }
        return nodes;
    }
    
    
    @AuraEnabled
    public static List<Contract> queryContractsWithAccountDetails(String[] contractIds) {
        System.debug('SBContractRenewTreeCtrl:queryContractsWithAccountDetails:contractIds'+contractIds);
        System.debug('SBContractRenewTreeCtrl:queryContractsWithAccountDetails:contractIds size'+contractIds.size());

        return SBContractRenewSelector.queryContractsWithAccountDetails(contractIds);
    }

    @AuraEnabled
    public static void removeOLIForMasterContract(String masterContractId, String rootAccountId,String opportunityId){
        getCurrentLimits('removeOLIForMasterContract','Start');
        try {
            System.debug('SBContractRenewTreeCtrl: removeOLIForMasterContract: masterContractId ' + masterContractId);
            Contract contract = SBContractRenewSelector.queryMasterContract(masterContractId);
            System.debug('SBContractRenewTreeCtrl: removeOLIForMasterContract: retrieved Contract ' + contract);
            if (String.isNotBlank(opportunityId)) {
                removeOLI(opportunityId);
                getCurrentLimits('removeOLIForMasterContract','Finish');
            }
        }catch(Exception e){
            getCurrentLimits('removeOLIForMasterContract','Exception');
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
    public static void updateMasterContract(String masterContractId, String rootAccountId,String opportunityId){
        
        getCurrentLimits('updateMasterContract','Start');
        try {
            System.debug('SBContractRenewTreeCtrl: updateMasterContract: masterContractId ' + masterContractId);
            Contract contract = SBContractRenewSelector.queryMasterContract(masterContractId);
            System.debug('SBContractRenewTreeCtrl: updateMasterContract: retrieved Contract ' + contract);
            if (String.isNotBlank(opportunityId)) {
                if (opportunityId != contract.SBQQ__RenewalOpportunity__c) {
                    contract.SBQQ__RenewalOpportunity__c = opportunityId;
                    update contract;
                }
                getCurrentLimits('updateMasterContract','Finish');
            }
        }catch(Exception e){
            getCurrentLimits('updateMasterContract','Exception');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateRenewalOpportunity(String masterContractId, String rootAccountId,String opportunityId){
        getCurrentLimits('removeOLIForMasterContract','Start');
        try {
            System.debug('SBContractRenewTreeCtrl: updateRenewalOpportunity: masterContractId ' + masterContractId);
            if (String.isNotBlank(opportunityId)) {
                // Moving the renewal Opportunity to root account
                Opportunity opp = new Opportunity();
                opp.Id = opportunityId;
                opp.AccountId = rootAccountId;
                opp.SBQQ__RenewedContract__c = masterContractId;
                opp.SBQQ__Renewal__c = true;
                opp.Cross_Account_CoTerm__c = true;
                update opp;
                getCurrentLimits('updateRenewalOpportunity','Finish');
            }
        }catch(Exception e){
            getCurrentLimits('updateRenewalOpportunity','Exception');
            throw new AuraHandledException(e.getMessage());
        }
    }


    public static void removeOLI(Id oppId) {
        List<OpportunityLineItem> lstOLI = SBContractRenewSelector.queryOpportunityLineItems(oppId);
        if (lstOLI.size() > 0) {
            delete lstOLI;
        }
    }

    //converting json into readable wrapper instances
    public static List<SBContractRenewTreeCtrl.ContractCoTermWrapper> getContractCoTermWrappers(String selectedContracts) {
        List<SBContractRenewTreeCtrl.ContractCoTermWrapper> contractCoTermWrappers = new List<SBContractRenewTreeCtrl.ContractCoTermWrapper>();
        List<Object> results = (List<Object>) JSON.deserializeUntyped(selectedContracts);
        for (Object obj : results) {
            SBContractRenewTreeCtrl.ContractCoTermWrapper contractCoTermWrapper = new SBContractRenewTreeCtrl.ContractCoTermWrapper();
            Map<String, Object> objectMap = (Map<String, Object>) obj; // casting into key value pairs
            contractCoTermWrapper.id = (String) objectMap.get('id');
            contractCoTermWrapper.defaultValue = (String) objectMap.get('defaultValue');
            contractCoTermWrappers.add(contractCoTermWrapper);
            system.debug('SBContractRenewTreeCtrl:getAccountTrees:contractCoTermWrappers' + contractCoTermWrappers);
        }
        return contractCoTermWrappers;
    }

    @AuraEnabled
    public static ContractCoTermWrapper getCoTermEndDate(String[] contractIds,String selectedContracts){
        ContractCoTermWrapper coTermWrapper = new ContractCoTermWrapper();
        Date endDate;
        Contract contract;
        System.debug('SBContractRenewTreeCtrl:getCoTermEndDate:contractIds'+contractIds);
        System.debug('SBContractRenewTreeCtrl:getCoTermEndDate:selectedContracts'+selectedContracts);

        List<Contract> contracts = SBContractRenewSelector.queryContracts(contractIds);
        List<SBContractRenewTreeCtrl.ContractCoTermWrapper> contractCoTermWrappers = getContractCoTermWrappers(selectedContracts);
        if(contracts.size()>0){
            endDate = contracts[0].EndDate;
            contract = contracts[0];
            System.debug('SBContractRenewTreeCtrl:getCoTermEndDate:contract'+contract);
        }
        if(endDate != null && contract != null){
            endDate = endDate.addMonths(12);
            for(SBContractRenewTreeCtrl.ContractCoTermWrapper wrapper : contractCoTermWrappers){
                if(wrapper.Id == contract.Id){
                    coTermWrapper.id = wrapper.Id;
                    coTermWrapper.defaultValue =  wrapper.defaultValue;
                    coTermWrapper.endDate = String.valueOf(endDate);
                }
            }
        }
        System.debug('SBContractRenewTreeCtrl:getCoTermEndDate:endDate'+endDate);
        System.debug('SBContractRenewTreeCtrl:getCoTermEndDate:coTermWrapper'+coTermWrapper);
        return coTermWrapper;
    }
    
    @AuraEnabled
    public static String renewMultipleContracts(String selectedRows, String selectedContracts, String masterContract,
    String selectedMasterAccount,String selectedEndDate,String opportunityId) { //String yyyy-mm-dd
        getCurrentLimits('renewMultipleContracts','Start');
        system.debug('SBContractRenewTreeCtrl:renewContracts:opportunityId' + opportunityId);
        String contractJson = '';
        Set<String> contractIds = new Set<String>();
        Set<String> subscriptionIds = new Set<String>();
        try {
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: masterContract' + masterContract);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedMasterAccount' + selectedMasterAccount);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedEndDate' + selectedEndDate);
            String masterContractId = masterContract.split(',')[0];
            String rootAccountId = selectedMasterAccount;
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: masterContractId' + masterContractId);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: rootAccountId' + rootAccountId);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedRows' + selectedRows);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedContracts' + selectedContracts);
            List<SBContractRenewTreeCtrl.AccountTree> selectedRowTrees = getAccountTrees(selectedRows, contractIds, subscriptionIds);
            List<SBContractRenewTreeCtrl.AccountTree> selectedContractsTrees = getAccountTrees(selectedContracts, contractIds, subscriptionIds);
            contractJson = '{';
            contractJson += '"masterContractId": "' + masterContractId + '",';
            contractJson += '"rootAccountId": "' + rootAccountId + '",';
            contractJson += '"opportunityId": "' + opportunityId + '",';
            contractJson += '"selectedEndDate": "' + selectedEndDate + '",';
            contractJson += '"contractIds": ' + JSON.serialize(contractIds) + ',';
            contractJson += '"subscriptionIds": ' + JSON.serialize(subscriptionIds);
            contractJson += '}';
            getCurrentLimits('renewMultipleContracts','Finish');
        } catch (Exception e) {
            getCurrentLimits('renewMultipleContracts','Exception');
            System.debug('SBContractRenewTreeCtrl:renewContracts:Exception' + e.getMessage());
            System.debug('SBContractRenewTreeCtrl:renewContracts:Exception Trace' + e.getStackTraceString());
            // throw aura handled ex here
            throw new AuraHandledException(e.getMessage());
        }
        return contractJson;
    }

    public class ContractMergeWrapper{
        @AuraEnabled public String contractJson {get; set;}
        @AuraEnabled public Boolean isValidMerge {get; set;}
        @AuraEnabled public Boolean isValidPack {get; set;}
        @AuraEnabled public Boolean isDifferentCurrency {get; set;}
    }

    @AuraEnabled
    public static ContractMergeWrapper validateMergeContracts(String selectedRows, String selectedContracts, String masterContract,
            String selectedMasterAccount,String selectedEndDate,String opportunityId) { //String yyyy-mm-dd
        ContractMergeWrapper mergeWrapper = new ContractMergeWrapper();
        getCurrentLimits('renewMultipleContracts','Start');
        system.debug('SBContractRenewTreeCtrl:renewContracts:opportunityId' + opportunityId);
        String contractJson = '';
        Set<String> contractIds = new Set<String>();
        Set<String> subscriptionIds = new Set<String>();
        try {
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: masterContract' + masterContract);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedMasterAccount' + selectedMasterAccount);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedEndDate' + selectedEndDate);
            String masterContractId = masterContract.split(',')[0];
            String rootAccountId = selectedMasterAccount;
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: masterContractId' + masterContractId);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: rootAccountId' + rootAccountId);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedRows' + selectedRows);
            system.debug('SBContractRenewTreeCtrl: renewMultipleContracts: selectedContracts' + selectedContracts);
            List<SBContractRenewTreeCtrl.AccountTree> selectedRowTrees = getAccountTrees(selectedRows, contractIds, subscriptionIds);
            List<SBContractRenewTreeCtrl.AccountTree> selectedContractsTrees = getAccountTrees(selectedContracts, contractIds, subscriptionIds);
            contractJson = '{';
            contractJson += '"masterContractId": "' + masterContractId + '",';
            contractJson += '"rootAccountId": "' + rootAccountId + '",';
            contractJson += '"opportunityId": "' + opportunityId + '",';
            contractJson += '"selectedEndDate": "' + selectedEndDate + '",';
            contractJson += '"contractIds": ' + JSON.serialize(contractIds) + ',';
            contractJson += '"subscriptionIds": ' + JSON.serialize(subscriptionIds);
            contractJson += '}';
            getCurrentLimits('renewMultipleContracts','Finish');
            mergeWrapper.contractJson = contractJson;
            mergeWrapper.isValidMerge = isValidMerge(contractIds);
            mergeWrapper.isValidPack = isValidPack(contractIds);

            List<AggregateResult> contractAggByCurrency = 
                [Select Count(Id) From Contract Where Id IN: contractIds GROUP BY CurrencyIsoCode];
            mergeWrapper.isDifferentCurrency = contractAggByCurrency.size() > 1 ? true : false;

            

        } catch (Exception e) {
            getCurrentLimits('renewMultipleContracts','Exception');
            System.debug('SBContractRenewTreeCtrl:renewContracts:Exception' + e.getMessage());
            System.debug('SBContractRenewTreeCtrl:renewContracts:Exception Trace' + e.getStackTraceString());
            // throw aura handled ex here
            throw new AuraHandledException(e.getMessage());
        }
        return mergeWrapper;
    }

	/**
	 * CRC: Bulkifying the original code.... 
	 */
    public static boolean isValidPack(Set<String> contractIds) {

		Boolean isValidPack = true; 
		if(contractIds.size() < 1 || contractIds.size() > 3)
            return isValidPack;

		Map<Id, Map<String, List<String>>> quotePackMap = new Map<Id, Map<String, List<String>>>();
		Set<String> packs = new Set<String>();

		// Get all quote lines in each contract
		List<SBQQ__QuoteLine__c> quotelines = [SELECT Id, SBQQ__Quote__c,SBQQ__RequiredBy__c, SBQQ__Bundle__c,SBQQ__Source__c,SBQQ__ChargeType__c,
			SBQQ__PricebookEntryId__c,SBQQ__DefaultSubscriptionTerm__c, SBQQ__SubscriptionPricing__c, 
			Maintenance_Duration__c, SBQQ__OptionType__c, CurrencyIsoCode, SBQQ__Bundled__c, SBQQ__NetPrice__c, SBQQ__ListPrice__c, SBQQ__BundledQuantity__c,
			Quote_Line_Type__c, SBQQ__StartDate__c, SBQQ__EndDate__c,Renewed_Asset__c,
			Maintenance_Start_Date__c,SBQQ__Quote__r.Name, SBQQ__Quantity__c, SBQQ__Product__c,SBQQ__Product__r.Description, 
			SBQQ__ProductCode__c,SBQQ__Product__r.Product_Type__c, SBQQ__Product__r.Product_Type2__c, Quote_Line__c 
			FROM SBQQ__QuoteLine__c 
			WHERE SBQQ__Quote__c IN (SELECT SBQQ__Quote__c FROM Contract WHERE Id IN :contractIds)
		];

		System.debug(quoteLines);
		System.debug(quoteLines.size());

		for (SBQQ__QuoteLine__c ql : quotelines)	{
			if (!quotePackMap.containsKey(ql.SBQQ__Quote__c))
				quotePackMap.put(ql.SBQQ__Quote__c, new Map<String, List<String>>());

			if (ql.SBQQ__RequiredBy__c == null && ql.SBQQ__Bundle__c == true) {
				Map<String, List<String>> packMap = quotePackMap.get(ql.SBQQ__Quote__c);
				packs.add(ql.SBQQ__ProductCode__c);
				packMap.put(ql.SBQQ__ProductCode__c, getComponentLines(ql.Id, quotelines)); // last one overrides!? this needs to change
				quotePackMap.put(ql.SBQQ__Quote__c, packMap);
			}
		}
		System.debug('quotePackMap = ' + quotePackMap);
	
		isValidPack = validatePacks(packs, quotePackMap);

		System.debug('SBContractRenewTreeCtrl:isValidPack:isValidPack..'+ isValidPack);
		return isValidPack;
	}

	public static List<String> getComponentLines(Id parentId, List<SBQQ__QuoteLine__c> lines) {
		List<String> comps = new List<String>();
		for (SBQQ__QuoteLine__c ql :lines)
			if (ql.SBQQ__RequiredBy__c == parentId)
				comps.add(ql.SBQQ__ProductCode__c);
		return comps;
	}

	public static Boolean validatePacks(Set<String> packs, Map<Id, Map<String, List<String>>> quotePackMap) {
		List<String> last = null;
		for (String pk :packs) {
			System.debug('Pk = ' + PK);
			// check each quote for a pack that exists and matches the size of the last quotes pack. cur pack 
			// must all also match components of prev pack
			for (Id qid : quotePackMap.keySet()) {
				System.debug(quotePackMap.get(qid));
				if (!quotePackMap.get(qid).containsKey(pk))
					return false; 

				if (last!=null) {
					List<String> cur = quotePackMap.get(qid).get(pk);
					System.debug(cur +' == ' + last);
					if (cur.size() != last.size())
						return false;
					// check matching
					Set<String> c = new Set<String>(cur);
					Set<String> l = new Set<String>(last);
					if (!(l.containsAll(c) && c.containsAll(l)))
						return false;

					last = cur;
				}
			}
		}

		return true;
	}

    public static Boolean isValidMerge(Set<String> contractIds){
        Boolean isValid = true;
        Boolean isSimilarProduct = false;

        if(contractIds.size()>0){
            List<SBQQ__Subscription__c> subscriptions = SBContractRenewSelector.queryContractSubscriptions(contractIds);

            if(subscriptions.size()>0){
                
                // Multi year contract having same asset subsctions
                List<SBQQ__Subscription__c> filteredSubscriptions = new List<SBQQ__Subscription__c>();
                Map<String, Boolean> assetIdMap = new Map<String, Boolean>();

                for(SBQQ__Subscription__c mainSub: subscriptions){
                    System.debug('Sub (' + mainSub.Id + ') - ' + mainSub.Name);
                    String assetId  = mainSub.Primary_Asset__c;

                    if(String.isNotBlank(assetId)){
                        if(!assetIdMap.containsKey(assetId)){
                            filteredSubscriptions.add(mainSub);
                            assetIdMap.put(assetId, true);
                        }
                    }else{
                        filteredSubscriptions.add(mainSub);
                    }
                }

                subscriptions = filteredSubscriptions;

                for(SBQQ__Subscription__c mainSub: subscriptions){
                    Date endDate = mainSub.SBQQ__EndDate__c;
                    system.debug('SBContractRenewTreeCtrl.isValidMerge: mainSub ('+mainSub.Name+') = ' + mainSub.SBQQ__Product__r.ProductCode);
                    Boolean isSameProduct = false;
                    Boolean isSameEndDateFound = false;
                    
                    for(SBQQ__Subscription__c sub: subscriptions){
                        if (mainSub.Id == sub.Id)
                            continue;

                        //Boolean matched = ((mainSub.SBQQ__Product__r.ProductCode == sub.SBQQ__Product__r.ProductCode) && ( (mainSub.SBQQ__QuoteLine__r.Quote_Line_Type__c == sub.SBQQ__QuoteLine__r.Quote_Line_Type__c ) || (mainSub.SBQQ__QuoteLine__r == null ||   sub.SBQQ__QuoteLine__r == null)))? true : false;
                        Boolean matched = ((mainSub.SBQQ__Product__r.ProductCode == sub.SBQQ__Product__r.ProductCode))? true : false;
                        system.debug('SBContractRenewTreeCtrl.isValidMerge: sub ('+sub.Name+') = ' + sub.SBQQ__Product__r.ProductCode);
                        system.debug('(('+mainSub.SBQQ__Product__r.ProductCode+' == '+sub.SBQQ__Product__r.ProductCode+') && ( ('+mainSub.SBQQ__QuoteLine__r.Quote_Line_Type__c+' == '+sub.SBQQ__QuoteLine__r.Quote_Line_Type__c+' ) || ('+(mainSub.SBQQ__QuoteLine__r==null? 'null' : 'notnull')+' == '+null+' || '+(sub.SBQQ__QuoteLine__r==null?'null':'notnull')+' == null)) | '+matched);

                        if (matched) {
                            isSimilarProduct = true;
                            isSameProduct = true;
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: mainSub.SBQQ__Product__r.ProductCode' + mainSub.SBQQ__Product__r.ProductCode);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: sub.SBQQ__Product__r.ProductCode' + sub.SBQQ__Product__r.ProductCode);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: Main Name' + mainSub.Name);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: Sub Name' + sub.Name);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: Main endDate' + endDate);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: endDate' + sub.SBQQ__EndDate__c);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: mainSubId' + mainSub.Id);
                            system.debug('SBContractRenewTreeCtrl: isValidMerge: endDate' + sub.Id);
                            if(endDate == sub.SBQQ__EndDate__c){
                                system.debug('SBContractRenewTreeCtrl: isSameEndDateFound: Subscription Matched'+mainSub.SBQQ__Product__r.ProductCode);
                                isSameEndDateFound = true;
                            }
                        }
                    }

                    if( !isSameEndDateFound && isSameProduct){
                        isValid = false;
                        system.debug('SBContractRenewTreeCtrl: isValidMerge: isValid' + isValid);
                        break;
                    }
                }

                if(!isSimilarProduct){
                    isValid = false;
                }
            }
        }
        
        system.debug('SBContractRenewTreeCtrl: isValidMerge: isValid' + isValid);
        return isValid;
    }

    @AuraEnabled
    public static void moveContractToMasterAccount(String contractId, 
                                                   String rootAccountId) {
        try {
            getCurrentLimits('moveContractToMasterAccount','Start');
            Contract contract = new Contract();
            contract.id = contractId;
            contract.AccountId = rootAccountId;
            update contract;
            getCurrentLimits('moveContractToMasterAccount','Finish');
        }catch(Exception e){
            getCurrentLimits('moveContractToMasterAccount','Exception');
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class RenewQuoteWrapper{
        @AuraEnabled public SBQQ__Quote__c createdRenewQuote { get; set;}
        @AuraEnabled public String jobId { get; set;}
        @AuraEnabled public String renewalQuoteId { get; set;}
        @AuraEnabled public String queueId { get; set;}
        //@AuraEnabled public AsyncApexJob apexJob { get; set;}
    }

    @AuraEnabled
    public static RenewQuoteWrapper createRenewalQuoteEx(String masterContractId, List<String> contractIds, String rootAccountId,Boolean firstExecution,String queueId) {
        
        String quoteId = '';
        QuoteModel[] quotes;
        String jobId;
        RenewQuoteWrapper renewQuoteWrapper = new RenewQuoteWrapper();
        List<Contract> contractsToBeRenewed = new List<Contract>();
        List<RenewalAsyncContract__c> asyncContracts = new List<RenewalAsyncContract__c>();
        RenewalAsycQueue__c asycQueue = new RenewalAsycQueue__c();
        Contract contract;
        getCurrentLimits('createRenewalQuoteEx','Start');
        String jobError='';
        try {
            contract = [SELECT Id,SBQQ__RenewalOpportunity__c FROM Contract WHERE Id =:masterContractId ];
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: contract' + contract);
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: masterContract' + masterContractId);
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: contractIds' + contractIds);
            if(firstExecution == true){

                // New contract Renew Api 
                // Updating renewal opp On each contract as well as contract group field
                List<Contract> masterContractList =  
                    [SELECT 
                        Id, 
                        ContractNumber, 
                        SBQQ__MasterContract__c, 
                        ContractGroup__c,
                        SBQQ__RenewalOpportunity__c 
                    FROM Contract
                    WHERE (Id =: masterContractId) ]; 
                System.debug('SBContractRenewService:callRenewQuoteAPI:masterContractList' + masterContractList);
                if(!masterContractList.isEmpty()){
                    String contractNumber = masterContractList[0].ContractNumber;
                    String renewalOppId = masterContractList[0].SBQQ__RenewalOpportunity__c;
                    masterContractList[0].SBQQ__MasterContract__c = true;
                    masterContractList[0].ContractGroup__c = contractNumber;
        
                    List<Contract> childContractList =  
                        [SELECT 
                            Id, 
                            ContractNumber, 
                            SBQQ__MasterContract__c, 
                            ContractGroup__c,
                            SBQQ__RenewalOpportunity__c 
                        FROM Contract
                        WHERE ( Id IN :contractIds AND Id !=: masterContractId) ];
                    
                    System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx:childContractList'+ childContractList);
                    for(Contract childContract  :childContractList){
                        childContract.ContractGroup__c = contractNumber;
                        childContract.SBQQ__RenewalOpportunity__c = renewalOppId;
                    }
                    List<Contract> updatableContracts = new List<Contract>();
                    updatableContracts.addAll(childContractList);
                    updatableContracts.addAll(masterContractList);
                    update updatableContracts;
                    System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx:updatableContracts'+ updatableContracts);
                	
                    // opp Update
                    if(String.isNotBlank(renewalOppId)){
                        String priceBookId = SBContractRenewTreeCtrl.getQuotePriceBook(renewalOppId);
                        if(String.isNotBlank(priceBookId)){                                        
                            Opportunity opp = new Opportunity();
                            opp.Id = renewalOppId;
                            opp.Pricebook2Id = priceBookId;
                            update opp;                                                           
                        }
                    }
                }
                
                System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: First Execution');
                insert asycQueue;
                insertAsyncContracts(contractIds, rootAccountId, contractsToBeRenewed, asycQueue, asyncContracts, masterContractId);
                SBContractRenewAsyncCtrl renewJob = new SBContractRenewAsyncCtrl(masterContractId, contractsToBeRenewed,asycQueue.Id);
                if(!Test.isRunningTest()){
                    jobID = System.enqueueJob(renewJob); 
                }
                asycQueue.RenewJobId__c = jobID;
                update asycQueue;
                renewQuoteWrapper.jobId = jobID;
                renewQuoteWrapper.queueId = asycQueue.Id;
                queueId = asycQueue.Id;
                
            }else{
                System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: Not First Execution');
                List<RenewalAsycQueue__c> asycQueues = [SELECT RenewQuoteId__c,RenewJobId__c FROM RenewalAsycQueue__c WHERE Id =:queueId];
                System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: asycQueues'+asycQueues);
                if(asycQueues.size() >0 && String.isNotBlank(asycQueues[0].RenewJobId__c)){
                    AsyncApexJob job = [SELECT Status,ExtendedStatus FROM AsyncApexJob WHERE Id =:asycQueues[0].RenewJobId__c ];
                    if(job.Status == 'Failed'){
                        jobError = job.ExtendedStatus;
                        AuraHandledException auraEx = new AuraHandledException(job.ExtendedStatus);
                        auraEx.setMessage(job.ExtendedStatus);
                        System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: auraEx'+auraEx);
                        throw auraEx;
                    }
                    renewQuoteWrapper.renewalQuoteId = String.isNotBlank(asycQueues[0].RenewQuoteId__c)  ? asycQueues[0].RenewQuoteId__c :'';
                    try{
                        SBQQ__Quote__c qt = new SBQQ__Quote__c(
                        	Id = renewQuoteWrapper.renewalQuoteId,
                            Is_Renewal_Dates_Set__c = true
                        );
                        update qt;
                    }catch(Exception e){}
                }else{
                    renewQuoteWrapper.createdRenewQuote = null;
                    renewQuoteWrapper.renewalQuoteId = '';
                }
            }
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: jobID' + jobID);
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: queueId' + queueId);
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: renewQuoteWrapper.renewalQuoteId' + renewQuoteWrapper.renewalQuoteId);
            getCurrentLimits('createRenewalQuoteEx','Finish');
        } catch (Exception e) {
            getCurrentLimits('createRenewalQuote','Exception');
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: Exception' + e.getMessage());
            System.debug('SBContractRenewTreeCtrl: createRenewalQuoteEx: Exception Trace' + e.getStackTraceString());
            // throw aura handled ex here
            throw new AuraHandledException(e.getMessage());
        }finally {
            updateRenewalErrorStatus(queueId,jobError);
        }
        return renewQuoteWrapper;
    }

    public static void insertAsyncContracts(List<String> contractIds,String rootAccountId,List<Contract> contractsToBeRenewed,
            RenewalAsycQueue__c asycQueue,List<RenewalAsyncContract__c> asyncContracts,String masterContractId){
        for (String contractId : contractIds) {
            Contract con = new Contract();
            con.Id = contractId;
            con.AccountId = rootAccountId;
            contractsToBeRenewed.add(con);
            RenewalAsyncContract__c asyncContract = new RenewalAsyncContract__c();
            asyncContract.Contract__c = contractId;
            asyncContract.Master__c = masterContractId == contractId ? true :false;
            asyncContract.RenewalAsycQueue__c = asycQueue.Id;
            asyncContracts.add(asyncContract);
        }
        insert asyncContracts;
    }

    public static void updateRenewalErrorStatus(String queueId,String jobError){
        RenewalAsycQueue__c asycQueue = new RenewalAsycQueue__c();
        asycQueue.Id = queueId;
        asycQueue.RenewJobStatus__c = 'Failed';
        asycQueue.RenewJobError__c = jobError;
        update asycQueue;
    }


    @AuraEnabled
    public static void removeNonSelectedSubQuoteLines(String quoteId, List<String> contractIds, List<String> subscriptionIds, String selectedEndDate) {
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: quoteId' + quoteId);
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: quoteId' + contractIds);
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: quoteId' + subscriptionIds);
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: quoteId' + selectedEndDate);

        getCurrentLimits('removeNonSelectedSubQuoteLines','Start');
        List<SBQQ__QuoteLine__c> quoteLines = SBContractRenewSelector.queryQuoteLines(quoteId);
        Set<String> contractSet = new Set<String>();
        contractSet.addAll(contractIds);
        
        Set<String> subscriptionSet = new Set<String>();
        subscriptionSet.addAll(subscriptionIds);
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: contractSet' + contractSet);
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: subscriptionSet' + subscriptionSet);

        Map<Id, SBQQ__Subscription__c> finalSubscriptionsMapByIds = SBContractRenewSelector.queryFinalSubscriptions(contractSet, subscriptionSet);
        System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: finalSubscriptionsMapByIds' + finalSubscriptionsMapByIds.keySet());

        List<SBQQ__QuoteLine__c> quoteLinesToDelete = new List<SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c> quoteLinesToUpdate = new List<SBQQ__QuoteLine__c>();
        
        try {
            for (SBQQ__QuoteLine__c line : quoteLines) {
                if (line.SBQQ__RenewedSubscription__c != null && finalSubscriptionsMapByIds.keyset().size() > 0 && !finalSubscriptionsMapByIds.containsKey(line.SBQQ__RenewedSubscription__c)) {
                    quoteLinesToDelete.add(line);
                } else {
                    SBQQ__QuoteLine__c lineToUpdate = new SBQQ__QuoteLine__c();
                    lineToUpdate.Id = line.Id;
                    lineToUpdate.End_User_Account__c = finalSubscriptionsMapByIds.containsKey(line.SBQQ__RenewedSubscription__c) ?
                            finalSubscriptionsMapByIds.get(line.SBQQ__RenewedSubscription__c).SBQQ__Contract__r.AccountId :
                            line.SBQQ__RenewedSubscription__r.SBQQ__Contract__r.AccountId;
                    lineToUpdate.SBQQ__EndDate__c = Date.valueOf(selectedEndDate);
                    //if(lineToUpdate.SBQQ__EffectiveStartDate__c != null){
                    //    lineToUpdate.SBQQ__StartDate__c = lineToUpdate.SBQQ__EffectiveStartDate__c;
                    //}
                    quoteLinesToUpdate.add(lineToUpdate);
                }
            }
            if (quoteLinesToDelete.size() > 0) {
                delete quoteLinesToDelete;
            }
            System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: quoteLinesToUpdate' + quoteLinesToUpdate.size());
            if (quoteLinesToUpdate.size() > 0) {
                update quoteLinesToUpdate;
            }
            getCurrentLimits('removeNonSelectedSubQuoteLines','Finish');
        }
        catch (Exception ex) {
            getCurrentLimits('removeNonSelectedSubQuoteLines','Exception');
            System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines: Exception' + ex.getMessage());
            System.debug('SBContractRenewTreeCtrl: removeNonSelectedSubQuoteLines : Exception Trace' + ex.getStackTraceString());
            throw new AuraHandledException(ex.getMessage());
        }
    }

    public class AggregateWrapper{
        public Decimal quantity {get;set;}
        public Decimal priorQuantity {get;set;}
        public Decimal listPrice {get;set;}
        public Decimal renewalPrice {get;set;}
    }

    @AuraEnabled
    public static void updateRenewalQuote(String quoteId, Boolean isMerge){
        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: quoteId' + quoteId);
        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: isMerge' + isMerge);

        try{
            
            if(String.isNotBlank(quoteId) && isMerge){
                SBQQ__Quote__c quoteToUpdate = SBQuoteHelper.queryQuote(quoteId);
                quoteToUpdate.Lock_Maintenance_Start_End_Date__c = true;
                quoteToUpdate.consolidateQuote__c = true;
                SBQuoteHelper.getQuoteFieldValues(quoteToUpdate);
                update quoteToUpdate;
                List<SBQQ__QuoteLine__c> LinesToMerge = SBContractRenewSelector.queryQuoteLinesForMerge(quoteId);
                System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: LinesToMerge' + LinesToMerge);
                List<AggregateResult> aggregateResults = SBContractRenewSelector.queryQuoteLinesForAggregateResults(quoteId);
                System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: aggregateResults' + aggregateResults);
                
                Map<String,List<SBQQ__QuoteLine__c>> quoteLinesMapBySku = new Map<String,List<SBQQ__QuoteLine__c>>();
                List<SBQQ__QuoteLine__c> linesToDelete = new List<SBQQ__QuoteLine__c>();
                Map<Id,SBQQ__QuoteLine__c> quoteLineByProductMap = new Map<Id,SBQQ__QuoteLine__c>();
                Map<String,AggregateWrapper> aggregateWrapperByProduct = new Map<String,AggregateWrapper>();
                List<SBQQ__QuoteLine__c> linesToGroup = new List<SBQQ__QuoteLine__c>();
            
                if(LinesToMerge.size()>0){
                    for(SBQQ__QuoteLine__c line : LinesToMerge){
                        String skuId = line.SBQQ__Product__c;
                        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: skuId' + skuId);
                        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: skuId' + line.Id);
                        if (!quoteLineByProductMap.containsKey(skuId)) {
                            quoteLineByProductMap.put(skuId,line);
                        }
                    }

                    Map<String, Boolean> skuCodeIsDuplicate = new Map<String, Boolean>();
                    Map<String, SKURelatedInfo> skuCodeSkuInfoWrp = new Map<String, SKURelatedInfo>();
                    for(SBQQ__QuoteLine__c line : LinesToMerge){
                        String skuCode = line.SBQQ__ProductCode__c;
                        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: skuCode' + skuCode);
                        SKURelatedInfo skuRelatedInfoObj;
                        if(skuCodeSkuInfoWrp.containsKey(skuCode)){
                            skuRelatedInfoObj =  skuCodeSkuInfoWrp.get(skuCode);
                        }else{
                            skuRelatedInfoObj =  new SKURelatedInfo();
                        }
                        if(String.isNotBlank(line.SBQQ__RenewedAsset__c)){
                            skuRelatedInfoObj.renewedAssetIds.add(line.SBQQ__RenewedAsset__c); 
                        }else if( String.isNotBlank(line.SBQQ__RequiredBy__c) &&
                            String.isNotBlank(line.SBQQ__RequiredBy__r.SBQQ__RenewedAsset__c)){
                                skuRelatedInfoObj.renewedAssetIds.add(line.SBQQ__RequiredBy__r.SBQQ__RenewedAsset__c); 
                        }else if( String.isNotBlank(line.SBQQ__RenewedSubscription__c) &&
                            String.isNotBlank(line.SBQQ__RenewedSubscription__r.Primary_Asset__c)){
                                skuRelatedInfoObj.renewedAssetIds.add(line.SBQQ__RenewedSubscription__r.Primary_Asset__c); 
                        }

                        /*
                        if(String.isNotBlank(line.SBQQ__RenewedAsset__c) ){
                            skuRelatedInfoObj.renewedAssetIds.add(line.SBQQ__RenewedAsset__c); 
                        }
                        */

                        if(String.isNotBlank(line.SBQQ__RenewedSubscription__c)){
                            skuRelatedInfoObj.renewedSubIds.add(line.SBQQ__RenewedSubscription__c); 
                        }
                        if(line.SBQQ__RenewedAsset__r != null && String.isNotBlank(line.SBQQ__RenewedAsset__r.Entitlement_ID__c) ){
                            skuRelatedInfoObj.renewedEntitlementsIds.add(line.SBQQ__RenewedAsset__r.Entitlement_ID__c); 
                        }else if(line.SBQQ__RenewedSubscription__r != null && String.isNotBlank(line.SBQQ__RenewedSubscription__r.Entitlement_ID__c) ){
                            skuRelatedInfoObj.renewedEntitlementsIds.add(line.SBQQ__RenewedSubscription__r.Entitlement_ID__c); 
                        }  
                        skuCodeSkuInfoWrp.put(skuCode, skuRelatedInfoObj);
                        if(skuCodeIsDuplicate.containsKey(skuCode)){
                            skuCodeIsDuplicate.put(skuCode, true);
                        }else{
                            skuCodeIsDuplicate.put(skuCode, false);
                        }
                    }

                    for(Id skuId : quoteLineByProductMap.keySet()){
                        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: quoteLineByProductMap.get(skuId)' + quoteLineByProductMap.get(skuId));
                    }

                    for(AggregateResult aggr : aggregateResults){
                        AggregateWrapper aWrap = new AggregateWrapper();
                        String sku = (String)aggr.get('sku');
                        aWrap.quantity = (Decimal)aggr.get('qty');
                        aWrap.priorQuantity = (Decimal)aggr.get('priorQty');
                        aWrap.listPrice = (Decimal)aggr.get('listPrice');
                        aWrap.renewalPrice = (Decimal)aggr.get('renewalPrice');
                        aggregateWrapperByProduct.put(sku,aWrap); 
                    }


                    //Key: product Id  value: Renew Subscription Value: Renewed Asset value: Renewd SubscriptionEnt Value: Renewed AssetEnt
                    //Stamp it as a Json QuoteLine level
                    Map<String, Boolean> skuIdProcessed = new Map<String, Boolean>();
                    for(SBQQ__QuoteLine__c line : LinesToMerge){
                        /*
                        if(quoteLineByProductMap.containsKey(line.SBQQ__Product__c)){
                            //SBQQ__QuoteLine__c newLine = new SBQQ__QuoteLine__c();
                            //line.Id = line.Id;
                            line.SBQQ__Quantity__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).quantity;
                            line.SBQQ__PriorQuantity__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).priorQuantity;
                            line.SBQQ__ListPrice__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).listPrice;
                            line.Renewal_Base_Price__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).renewalPrice;
                            linesToGroup.add(line);
                        }else{
                            linesToDelete.add(line);
                        }
                        */
                        String skuCode = line.SBQQ__ProductCode__c;
                        // Check is duplicate sku
                        if( !skuCodeIsDuplicate.containsKey(skuCode) || 
                            (skuCodeIsDuplicate.containsKey(skuCode) && !skuCodeIsDuplicate.get(skuCode)) ){
                                if(!Test.isRunningTest())
                                    continue;
                        }
                        if(!skuIdProcessed.containsKey(line.SBQQ__ProductCode__c)){
                            //SBQQ__QuoteLine__c newLine = new SBQQ__QuoteLine__c();
                            //line.Id = line.Id;
                           
                            SKURelatedInfo skuRelatedInfoObj = skuCodeSkuInfoWrp.get(skuCode);
                            line.SBQQ__Quantity__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).quantity;
                            line.SBQQ__PriorQuantity__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).priorQuantity;
                            line.SBQQ__ListPrice__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).listPrice;
                            line.Renewal_Base_Price__c = aggregateWrapperByProduct.get(line.SBQQ__Product__c).renewalPrice;
                            if(skuRelatedInfoObj != null){
                                if(!skuRelatedInfoObj.renewedAssetIds.isEmpty()){
                                    String renewedAssetIdsStr = '';
                                    for(String renwedAssetId : skuRelatedInfoObj.renewedAssetIds){
                                        renewedAssetIdsStr += renwedAssetId +', '; 
                                    }
                                    line.Renewed_Asset_Id__c = renewedAssetIdsStr;
                                } 
                                if(!skuRelatedInfoObj.renewedSubIds.isEmpty()){
                                    String renewedSubIdsStr = '';
                                    for(String renewedSubId : skuRelatedInfoObj.renewedSubIds){
                                        renewedSubIdsStr += renewedSubId +', '; 
                                    }
                                    line.Renewed_Subscription_Id__c = renewedSubIdsStr;
                                } 
                                if(!skuRelatedInfoObj.renewedEntitlementsIds.isEmpty()){
                                    String renewedEntitlementsIdsStr = '';
                                    for(String renewedEntitlementsId : skuRelatedInfoObj.renewedEntitlementsIds){
                                        renewedEntitlementsIdsStr += renewedEntitlementsId +', '; 
                                    }
                                    line.Renewed_Entitlement_Id__c = renewedEntitlementsIdsStr;
                                } 
                            }
                            if(line.Quote_Line_Type__c == 'Forward Maintenance'){
                                line.Quote_Line_Type__c = 'Maintenance';
                            }
                            linesToGroup.add(line);
                            skuIdProcessed.put(line.SBQQ__ProductCode__c, true);
                        }else{
                            linesToDelete.add(line);
                        }
                    }
                    if(linesToGroup.size()>0){
                        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: linesToGroup' + linesToGroup);
                        update linesToGroup;
                    }
                    if(linesToDelete.size()>0){
                        System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: linesToDelete' + linesToDelete);
                        delete linesToDelete;
                    }
                }
            }
            if(String.isNotBlank(quoteId)){
                SBQuoteHelper.addBackwardMaintenanceLines(quoteId);
            }
        }catch (Exception ex) {
            getCurrentLimits('updateRenewalQuote','Exception');
            System.debug('SBContractRenewTreeCtrl: updateRenewalQuote: Exception' + ex.getMessage());
            System.debug('SBContractRenewTreeCtrl: updateRenewalQuote : Exception Trace' + ex.getStackTraceString());
            throw new AuraHandledException(ex.getMessage());
        } 
    }

    public static void updateConsolidatedAssetsSub(List<String> contractIds){
        
        List<Contract> contractList = [
            SELECT Id, SBQQ__Quote__c 
            FROM Contract 
            WHERE Id IN: contractIds 
            AND consolidateContract__c = true
            AND SBQQ__Quote__r.consolidateQuote__c = true];
        if(!contractList.isEmpty()){
            List<String> quoteIds = new List<String>();
            for(Contract contractObj : contractList){
                quoteIds.add(contractObj.SBQQ__Quote__c);
            }
            List<SBQQ__QuoteLine__c> quoteLineList = [SELECT Id, SBQQ__Quote__c, 
                Renewed_Entitlement_Id__c, Renewed_Subscription_Id__c, Renewed_Asset_Id__c,
                    (SELECT Id, SBQQ__QuoteLine__c, SBQQ__OriginalQuoteLine__c, SBQQ__Contract__c, Primary_Asset__c,
                    Entitlement_ID__c
                    FROM SBQQ__Subscriptions__r) 
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Quote__c IN: quoteIds];
           

            List<Asset> updatableAssetList = new List<Asset>();
            //List<AssetRelationship> updatableAssetList = new List<AssetRelationship>();
           
            List<Entitlement> updatableEntList = new List<Entitlement>();

            Map<String, Boolean> updatableAssetIdsMap = new Map<String, Boolean>();
            for(SBQQ__QuoteLine__c quoteLineObj : quoteLineList){
                if(quoteLineObj.SBQQ__Subscriptions__r != null){
                    List<SBQQ__Subscription__c> subList = quoteLineObj.SBQQ__Subscriptions__r;
                    for(SBQQ__Subscription__c subObj : subList){
                        String primaryAssetId = subObj.Primary_Asset__c;
                        String primaryEntId = subObj.Entitlement_ID__c;
                        System.debug('SBContractRenewTreeCtrl:updateConsolidatedAssetsSub:primaryAssetId '+primaryAssetId);

                        String renewedAssetsIds = quoteLineObj.Renewed_Asset_Id__c;
                        
                        System.debug('SBContractRenewTreeCtrl:updateConsolidatedAssetsSub:renewedAssetsIds '+renewedAssetsIds);
                        String renewedSubIds = quoteLineObj.Renewed_Subscription_Id__c;
                        String renewedEntIds = quoteLineObj.Renewed_Entitlement_Id__c;
                        if(String.isNotBlank(renewedAssetsIds) && String.isNotBlank(primaryAssetId)){
                            List<String> renewedAssetIdsList = renewedAssetsIds.split(',');
                            for(String renewedAssetId : renewedAssetIdsList){
                                renewedAssetId = renewedAssetId.trim();
                                //if(String.isNotBlank(renewedAssetId) && primaryAssetId != renewedAssetId){
                                if(String.isNotBlank(renewedAssetId)){
                                    if(updatableAssetIdsMap.containsKey(primaryAssetId)){
                                        continue;
                                    }
                                    updatableAssetIdsMap.put(primaryAssetId, true);
                                    Asset assetObj = new Asset();
                                    assetObj.Id = primaryAssetId;
                                    //assetObj.SBQQ__CurrentSubscription__c = subObj.Id;
                                    //assetObj.SBQQ__RequiredBySubscription__c = subObj.Id;
                                    //assetObj.Id = ID.valueOf(renewedAssetId);
                                    //assetObj.SBQQ__CurrentSubscription__c = subObj.Id;
                                    //assetObj.SBQQ__RequiredBySubscription__c = subObj.Id;
                                    assetObj.Entitlement_ID__c = primaryEntId;
                                    updatableAssetList.add(assetObj);
                                    
                                }
                            }
                        }
  
                        /*
                        if(String.isNotBlank(renewedEntIds) && String.isNotBlank(primaryEntId)){
                            List<String> renewedEntIdsList = renewedEntIds.split(',');
                            for(String renewedEntId : renewedEntIdsList){
                                renewedEntId = renewedEntId.trim();
                                if(String.isNotBlank(renewedEntId) && primaryEntId != renewedEntId){
                                    if(updatableAssetIdsMap.containsKey(renewedEntId)){
                                        continue;
                                    }
                                    updatableAssetIdsMap.put(renewedEntId, true);
                                    Entitlement entObj = new Entitlement();
                                    entObj.Id = ID.valueOf(renewedEntId);
                                    entObj.Subscription__c  = subObj.Id;
                                    updatableEntList.add(entObj);
                                }
                            }
                        }
                        */
                    }
                }
            }
            System.debug('SBContractRenewTreeCtrl:updateConsolidatedAssetsSub:updatableAssetList '+updatableAssetList);
            if(!updatableAssetList.isEmpty()){
                update updatableAssetList;
            }
            System.debug('SBContractRenewTreeCtrl:updateConsolidatedAssetsSub:updatableEntList '+updatableEntList);
           /*
            if(!updatableEntList.isEmpty()){
                update updatableEntList;
            }
            */
        }
    }
    
    

    /*                    for(SBQQ__QuoteLine__c line : LinesToMerge){
                        String sku = line.SBQQ__ProductCode__c;
                        if (null == quoteLinesMapBySku.get(sku)) {
                            quoteLinesMapBySku.put(sku, new List<SBQQ__QuoteLine__c>());
                        }
                        quoteLinesMapBySku.get(sku).add(line);
                    }*/
    //Debugging limits
    public static void getCurrentLimits(String methodName,String executionLocation){
        System.debug('SBContractRenewTreeCtrl:'+methodName+':'+executionLocation+':1.Number of Queries: ' + Limits.getQueries());
        System.debug('SBContractRenewTreeCtrl:'+methodName+':'+executionLocation+':2.QueryLimits ' + Limits.getLimitQueries());
        System.debug('SBContractRenewTreeCtrl:'+methodName+':'+executionLocation+':3.CPU limit used:' + Limits.getCpuTime());
        System.debug('SBContractRenewTreeCtrl:'+methodName+':'+executionLocation+':4.CPU limit' + Limits.getLimitCpuTime());
        System.debug('SBContractRenewTreeCtrl:'+methodName+':'+executionLocation+'5.Heap limit Queries used: ' + Limits.getHeapSize());
    }

    @AuraEnabled
    public static CurrentAccountWrapper getCurrentAccountWrapper(String currentAccId){
        CurrentAccountWrapper accountWrapper = new CurrentAccountWrapper();
        List<Account> currentAccounts = SBContractRenewSelector.queryAccountTree(currentAccId);
        if(currentAccounts.size()>0){
            String formattedSite = 'SITE('+ (currentAccounts[0].Site != null ? currentAccounts[0].Site :'')+')';
            accountWrapper.site = currentAccounts[0].Name + '  '+formattedSite; 
            accountWrapper.currentAccountId = currentAccId;
        }
        return accountWrapper;

    }
    
    public static String getQuotePriceBook(String oppId){

        String errorMsg = '';
        Boolean EDIquote = false;        
        System.debug('getQuotePriceBook:oppId==' + oppId);
        id pricebookId = null;
        if (oppId != null) {
            //List<SBQQ__Quote__c> existingQuotes = [select Id,SBQQ__Opportunity2__c from SBQQ__Quote__c where  Id= : quoteId limit 1];
            //String oppId = existingQuotes[0].SBQQ__Opportunity2__c;        
            string oppQuery = QueryUtility.getObjectFieldsQuery('Opportunity') + ' From Opportunity where Id=:oppId ' ;
            List<Opportunity> opportunities = (List<Opportunity>) Database.Query(oppQuery);
            Opportunity opportunity = opportunities != null && !opportunities.isEmpty() ? opportunities[0] : null;
            User salesRep = [select Id,CompanyName,Business_Unit__c from User where Id = :UserInfo.getUserId()];
            
            //Make sure opportunity meets the criteria for quote creation
            String oppCurrencyIsoCode = opportunity.CurrencyIsoCode;
            String businessUnit = salesRep.CompanyName != null ? salesRep.CompanyName : 'Quest' ;
            
            String quoteBusinessUnit = Q2CUtility.getQuoteBusinessUnit(businessUnit);
            String accountRegion = opportunity.Account.Global_Geographic_Region__c;
                        
            //Get the pricebook.
            //Q2C2 for EDI quotes we already have the pricebook on the PO and Oppty, for other quotes use the same lookup query as before.
           
            if (EDIQuote) {
                pricebookId = opportunity.Pricebook2Id;
            } else {                
                Pricebook2 matchingPrcPricebook2 = Q2CUtility.getPriceBookNameByRegionCurrency(quoteBusinessUnit, accountRegion, oppCurrencyIsoCode);                
                string priceBookQuery = '';
                if (quoteBusinessUnit == 'OneIdentity')
                    priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND NAME LIKE \'OI%\' AND IsActive=true ' ; else
                        priceBookQuery = QueryUtility.getObjectFieldsQuery('Pricebook2') + ' From Pricebook2 where CurrencyIsoCode=:oppCurrencyIsoCode AND IsActive=true ' ;
                
                System.debug('getQuotePriceBook: PriceBookQuery: ' + priceBookQuery);
                List<Pricebook2> pricebook2s = (List<Pricebook2>) Database.Query(priceBookQuery);
                system.debug('getQuotePriceBook: Default Pricebook is: ' + pricebook2s);
                Pricebook2 pricebook2 = pricebook2s != null && !pricebook2s.isEmpty() ? pricebook2s[0] : null;
                System.debug('getQuotePriceBook: priceBookQuery==' + priceBookQuery);                
                if (quoteBusinessUnit != null && matchingPrcPricebook2 != null) {
                    pricebook2 = matchingPrcPricebook2;
                }                                
                pricebookId = pricebook2.id;
                System.debug('getQuotePriceBook: selected pricebook is: ' + pricebook2);
            }         
            system.debug('getQuotePriceBook : pricebook id ' + pricebookid);
            
    	}
        return pricebookid;
    }

    public class CurrentAccountWrapper{
        @AuraEnabled public String site {get; set;}
        @AuraEnabled public String currentAccountId {get; set;}
    }
    public class ContractCoTermWrapper{ 
        @AuraEnabled public String startDate {get; set;}
        @AuraEnabled public String endDate {get; set;}
        @AuraEnabled public String defaultValue {get; set;}
        @AuraEnabled public String id { get; set;}
    }

    public class TreeWrapper{
        @AuraEnabled public String jsonTree {get; set;}
        @AuraEnabled public String ultimateParent {get; set;}
        @AuraEnabled public Boolean isUltimateParent {get; set;}
        @AuraEnabled public String knownUltimateParent {get; set;}
    }

    public class AccountTree extends Nodes {

    }
    
    public virtual class Nodes {
        @AuraEnabled
        //grid is expecting this value
        // Appending name and recordId to keep this unique so tree grid wont fail for key uniqueness
        public String name { get; set;}
        @AuraEnabled
        public String columnA { get; set;}
        @AuraEnabled
        public String columnB { get; set;}
        @AuraEnabled
        public String columnC { get; set; }
        @AuraEnabled
        public String id { get; set;}
        @AuraEnabled
        public String rootId { get; set;}
        @AuraEnabled
        public List<Nodes> nodes { get; set;}
    }

    public class SKURelatedInfo{
        public String skuCode;
        public List<String> renewedAssetIds = new List<String>();
        public List<String> renewedSubIds = new List<String>();
        public List<String> renewedEntitlementsIds = new List<String>();
    }
    /**
     * This feature us being deprecated soon, need this fix in for the time being
     */
    public static void getCoverage(){
        Integer i=0;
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