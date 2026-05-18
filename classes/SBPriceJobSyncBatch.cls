global class SBPriceJobSyncBatch implements Database.Batchable<sObject>, Database.Stateful {
    global List<String> priceJobIds;
    global Set<String> failedRecordIds = new Set<String>();
    global String statusPublished = 'Published';
    public SBPriceJobSyncBatch(List<String> priceJobIds) {
        this.priceJobIds = priceJobIds;
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        Date todayDate = Date.today();
        String query = 'SELECT Id, Price_Book__c,Product__r.IsActive, Effective_Start_Date__c, Effective_End_Date__c,'+ 
            'Action__c, Status__c, price__c, Product__c, Pricebook_Entry__c, Price_Job__c, Price_Book__r.Currency__c '+ 
            'FROM Pricebook_Entry_Stage__c ';
        query += ' WHERE ((Price_Job__c IN :priceJobIds)) AND Status__c !=: statusPublished';
        return Database.getQueryLocator(query);
    }
     
    global void execute(Database.BatchableContext BC, List<Pricebook_Entry_Stage__c> priceEntryStageList){
		System.debug('@@@@@'+priceEntryStageList);
        List<String> priceEntryStageIds = new List<String>();
        Savepoint sp = Database.setSavepoint();
        try{
            
            //If there are inactive products, activate them too
            List<Pricebook_Entry_Stage__c> inActiveProducts = [SELECT Product__c, Product__r.ProductCode, Product__r.IsActive FROM Pricebook_Entry_Stage__c 
                                               WHERE ID IN: priceEntryStageList AND Product__r.IsActive = false];
            Set<String> inactiveProductCodes = new Set<String>();
            system.debug('inActiveProducts'+inActiveProducts);
            for(Pricebook_Entry_Stage__c pbes: inActiveProducts){
                if(String.isNotBlank(pbes.Product__r.ProductCode)){
                    inactiveProductCodes.add(pbes.Product__r.ProductCode);
                }
            }
            System.debug('inactiveProductCodes: '+inactiveProductCodes);
            Map<String, String> inactiveProdCodeToActiveId = new Map<String, String>();
            if(inactiveProductCodes.size() > 0){
                List<Product2> activeProductsforTheAboveCodes = [SELECT Id, ProductCode FROM Product2 WHERE ProductCode IN :inactiveProductCodes 
                                                                 AND IsActive = true ORDER BY LastModifiedDate ASC];
                if(activeProductsforTheAboveCodes.size() > 0){
                    for(Product2 prod: activeProductsforTheAboveCodes){
                        inactiveProdCodeToActiveId.put(prod.ProductCode, prod.Id);
                    }
                }
            }
            System.debug('inactiveProdCodeToActiveId: '+inactiveProdCodeToActiveId);
            Map<String, Product2> productsTobeActivated = new Map<String, Product2>();
            Map<String, String> pbeIdToProdId = new Map<String, String>();
            if(inActiveProducts.size() > 0){
                for(Pricebook_Entry_Stage__c pbes: inActiveProducts){
                    if(String.isNotBlank(pbes.Product__r.ProductCode) && 
                       inactiveProdCodeToActiveId.containsKey(pbes.Product__r.ProductCode)){
            			System.debug('pbesToBeUpdatedWithActiveProd: '+inactiveProdCodeToActiveId.get(pbes.Product__r.ProductCode));
                        pbeIdToProdId.put(pbes.Id, inactiveProdCodeToActiveId.get(pbes.Product__r.ProductCode));
                    }else{
                    	productsTobeActivated.put(pbes.Product__c, new Product2(
                            Id = pbes.Product__c,
                            IsActive = true
                        ));
                    }
                }
                if(productsTobeActivated.values().size() > 0){
                    update productsTobeActivated.values();
                }
            }
            
            //If there are inactive Pricebooks, activate them too
            List<Pricebook_Entry_Stage__c> inActivePbs = [SELECT Price_Book__c, Price_Book__r.Name, Price_Book__r.IsActive FROM Pricebook_Entry_Stage__c 
                                               WHERE ID IN: priceEntryStageList AND Price_Book__r.IsActive = false];
            Set<String> inactivePBNames = new Set<String>();
            system.debug('inactivePBNames'+inactivePBNames);
            for(Pricebook_Entry_Stage__c pbes: inActivePbs){
                if(String.isNotBlank(pbes.Price_Book__r.Name)){
                    inactivePBNames.add(pbes.Price_Book__r.Name);
                }
            }
            System.debug('inactivePBNames: '+inactivePBNames);
            Map<String, String> inactivePBNameToActiveId = new Map<String, String>();
            if(inactivePBNames.size() > 0){
                List<Pricebook2> activePBsforTheAboveNames = [SELECT Id, Name FROM Pricebook2 WHERE Name IN :inactivePBNames AND IsActive = true];
                if(activePBsforTheAboveNames.size() > 0){
                    for(Pricebook2 pb: activePBsforTheAboveNames){
                        inactivePBNameToActiveId.put(pb.Name, pb.Id);
                    }
                }
            }
            System.debug('inactivePBNameToActiveId: '+inactivePBNameToActiveId);
            Map<String, Pricebook2> pbsTobeActivated = new Map<String, Pricebook2>();
            Map<String, String> pbeIdToPBId = new Map<String, String>();
            if(inActivePbs.size() > 0){
                for(Pricebook_Entry_Stage__c pbes: inActivePbs){
                    if(String.isNotBlank(pbes.Price_Book__r.Name) && 
                       inactivePBNameToActiveId.containsKey(pbes.Price_Book__r.Name)){
            			System.debug('pbesToBeUpdatedWithActiveProd: '+inactivePBNameToActiveId.get(pbes.Price_Book__r.Name));
                        pbeIdToPBId.put(pbes.Id, inactivePBNameToActiveId.get(pbes.Price_Book__r.Name));
                    }else{
                    	pbsTobeActivated.put(pbes.Price_Book__c, new Pricebook2(
                            Id = pbes.Price_Book__c,
                            IsActive = true
                        ));
                    }
                }
                if(pbsTobeActivated.values().size() > 0){
                    update pbsTobeActivated.values();
                }
            }
            
            Boolean shouldUpdate = false;
            for(Pricebook_Entry_Stage__c pEStage : priceEntryStageList ){
                if(pbeIdToPBId.containsKey(pEStage.Id)){
                    pEStage.Price_Book__c = pbeIdToPBId.get(pEStage.Id);
                    shouldUpdate = true;
                }
                if(pbeIdToProdId.containsKey(pEStage.Id)){
                    pEStage.Product__c = pbeIdToProdId.get(pEStage.Id);
                    shouldUpdate = true;
                }
            }
            if(shouldUpdate){
                update priceEntryStageList;
            }
            
            List<PricebookEntry> existingPEList = 
                [SELECT id,Product2Id,Pricebook2Id, Product2.IsActive  
                FROM PricebookEntry 
                WHERE 
                Product2Id IN (SELECT Product__c FROM Pricebook_Entry_Stage__c WHERE ID IN: priceEntryStageList) AND 
                Pricebook2Id IN (SELECT Price_Book__c FROM Pricebook_Entry_Stage__c WHERE  ID IN: priceEntryStageList) ];
        
            Map<String,String> proPricebookIdPEIdMap = new Map<String,String>();
            for(PricebookEntry existingPE : existingPEList){
                proPricebookIdPEIdMap.put(existingPE.Product2Id +','+ existingPE.Pricebook2Id , existingPE.Id);
            }
            List<PricebookEntry> pEObjList = new List<PricebookEntry>();
            for(Pricebook_Entry_Stage__c pEStage : priceEntryStageList ){
                priceEntryStageIds.add(pEStage.Id);
                pEStage.Status__c = 'Published';
                PricebookEntry pEObj = new PricebookEntry();
                pEObj.Pricebook2Id = pEStage.Price_Book__c;
                pEObj.Product2Id = pEStage.Product__c;
                pEObj.UnitPrice = pEStage.price__c;
                pEObj.IsActive = true;
                
                String productPricebookIdStr = pEStage.Product__c +','+ pEStage.Price_Book__c;
                String pricebookEntryId = pEStage.Pricebook_Entry__c; 
                if(String.isNotBlank(pricebookEntryId) || proPricebookIdPEIdMap.containsKey(productPricebookIdStr)){
                    pEObj.Id = String.isNotBlank(pricebookEntryId) ? pricebookEntryId : proPricebookIdPEIdMap.get(productPricebookIdStr);
                }else{
                    pEObj.Effective_From__c = pEStage.Effective_Start_Date__c;
                    pEObj.Effective_To__c = Date.newInstance(2099, 1, 1);
                	pEObj.CurrencyIsoCode = pEStage.Price_Book__r.Currency__c;
                }
                pEObjList.add(pEObj);
            }
            if(!pEObjList.isEmpty()){
                upsert pEObjList;
                for(Integer i=0;i<priceEntryStageList.size();i++){
                    PricebookEntry pEObj = pEObjList[i];
                    Pricebook_Entry_Stage__c pEStage = priceEntryStageList[i];
                    pEStage.Pricebook_Entry__c = pEObj.Id; 
                }
            }

            if(!priceEntryStageList.isEmpty()){
                update priceEntryStageList;
            }
        }catch(Exception e){
            Database.rollback(sp);
            SBException.Log(e, 'Price Job Sync', 'Price Job Sync',
                '', 'Price Job Sync',
                 String.join(priceEntryStageIds,','));
            try{
                for(Pricebook_Entry_Stage__c stg: priceEntryStageList){
                    stg.Status__c = 'Error';
                    stg.Error_Message__c = e.getLineNumber() + '::::' +e.getMessage() + '::::' + e.getStackTraceString();
                }
                update priceEntryStageList;
            }catch(Exception er){
            }
            System.debug('Exception occured in Price Job Sync : '+e);
        }
        
    }
   
    global void finish(Database.BatchableContext BC){
        List<Price_Job__c> priceJobs = 
        [SELECT Id, Name, Effective_Start_Date__c , Effective_End_Date__c,
            Source_Price_Book__c,Status__c, Price_Book_Status__c, Ready_For_Published__c 
            FROM Price_Job__c 
            WHERE ID IN: priceJobIds];
        List<Pricebook_Entry_Stage__c> failedPBEs = [SELECT Price_Job__c, Status__c FROM Pricebook_Entry_Stage__c 
                                               WHERE Price_Job__c IN: priceJobIds AND Status__c != :statusPublished];
        Map<String, String> erroredPJs = new Map<String, String>();
        for(Pricebook_Entry_Stage__c pbe: failedPBEs){
            erroredPJs.put(pbe.Price_Job__c, pbe.Status__c);
        }
        if(!priceJobs.isEmpty()){
            for(Price_Job__c pj: priceJobs){
                if(erroredPJs.containsKey(pj.Id)){
                    pj.Status__c = 'ERROR';
                }else{
                    pj.Status__c = 'PUBLISHED';
                }
            }
            update priceJobs;    
        } 
    }
}