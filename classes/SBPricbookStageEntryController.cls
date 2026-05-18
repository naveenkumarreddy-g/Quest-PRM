global with sharing class SBPricbookStageEntryController {
    global SBPricbookStageEntryController() {}

    public class SBFailedRecord{
        @AuraEnabled public String recordId;
        @AuraEnabled public String errorMessage;
        @AuraEnabled public Integer index;
    }
    
    public class SBPricebookEntryStageChangeWrapper{
        public String productCode {set; get;}
        public String pricebookName {set; get;}
        public Double price {set; get;}
        public Date effectiveStartDate {set; get;}
        public List<SBPriceBookEntryStageNewRecord.SBPricebookEntryStageChange> duplicates {set; get;}
    }
    
    @AuraEnabled
    public static String getAllListId() {
        List<ListView> lists = [SELECT Id, Name, SobjectType FROM ListView WHERE SobjectType='Pricebook_Entry_Stage__c' AND Name = 'All'];
        if(lists.size() > 0){
            return lists.get(0).Id;
        }
        return '';
    }
    
    @AuraEnabled
    global static String checkForDuplicates(String jsonStr){
        System.debug('SBPricbookStageEntryController: checkForDuplicates: '+jsonStr);
        List<SBPricebookEntryStageChangeWrapper> res = new List<SBPricebookEntryStageChangeWrapper>();
        Map<String,List<SBPriceBookEntryStageNewRecord.SBPricebookEntryStageChange>> resPreData = new Map<String,List<SBPriceBookEntryStageNewRecord.SBPricebookEntryStageChange>>();
        Map<String,Object> jsonMap = (Map<String,Object>) JSON.deserializeUntyped(jsonStr);
        List<Object> pricebookStageEntryList = (List<Object>) jsonMap.get('pricebookStageEntries');
        Set<String> productCodeList = new Set<String>();
        Set<String> pricebookNameList = new Set<String>();
        Set<Date> allDates = new Set<Date>();
        Set<String> allFinalProductIds = new Set<String>();
        Set<String> allFinalPBIds = new Set<String>();
        for(Object prStageEntryObj : pricebookStageEntryList){
            Map<String,Object> pricebookStageEntryObj = (Map<String,Object>) prStageEntryObj;
            System.debug('SBPricbookStageEntryController: pricebookStageEntryObj: '+pricebookStageEntryObj);
            productCodeList.add(String.valueOf(pricebookStageEntryObj.get('Product Code')));
            pricebookNameList.add(String.valueOf(pricebookStageEntryObj.get('Price Book Name')));
            String dateStrVal = String.valueOf(pricebookStageEntryObj.get('Effective Start Date'));
            System.debug('SBPricbookStageEntryController: dateStrVal: '+dateStrVal);
            Date dateObj = Date.today();
            try{
                if(dateStrVal.contains('T')){
                    List<String> dateStr = dateStrVal.split('T')[0].split('-'); 
                    System.debug(dateStr);
                    dateObj = Date.newinstance( Integer.valueOf(dateStr[0]),Integer.valueOf(dateStr[1]), Integer.valueOf(dateStr[2]));
                }else{
                    if(dateStrVal.contains('-')){
                        dateObj = Date.valueOf(dateStrVal);
                    }else{
                        dateObj = Date.parse(dateStrVal);
                    }
                }
            }catch(Exception e){}
            System.debug('SBPricbookStageEntryController: dateObj: '+dateObj);
            allDates.add(dateObj);
        }
        Map<String,Product2> proCodeProObjMap = new Map<String,Product2>();
        List<Product2> productList = [Select Id,ProductCode, IsActive From Product2 Where ProductCode IN: productCodeList ORDER BY LastModifiedDate ASC];
        for(Product2 productObj : productList){
            if(!proCodeProObjMap.containsKey(productObj.ProductCode) || 
               productObj.IsActive){
                   proCodeProObjMap.put(productObj.ProductCode, productObj);
                   allFinalProductIds.add(productObj.Id);
               }
        }
        System.debug('SBPricbookStageEntryController: allFinalProductIds: '+allFinalProductIds);
        Map<String,Pricebook2> pbNamePbObjMap = new Map<String,Pricebook2>();
        List<Pricebook2> pricebookList = [Select Id,Name, IsActive From Pricebook2 Where Name IN: pricebookNameList ORDER BY LastModifiedDate ASC];
        for(Pricebook2 pb: pricebookList){
            if(!pbNamePbObjMap.containsKey(pb.Name) || 
               pb.IsActive){
                   pbNamePbObjMap.put(pb.Name, pb);
                   allFinalPBIds.add(pb.Id);
               }
        }
        System.debug('SBPricbookStageEntryController: allFinalPBIds: '+allFinalPBIds);
        Date todayDate = Date.today();
        Date tomorrowDate = (Date.today()).addDays(1);
        List<Pricebook_Entry_Stage__c> listy = [SELECT Id, Owner.Name, price__c, Status__c, LastModifiedDate, Product__c, Price_Book__c, Effective_Start_Date__c FROM Pricebook_Entry_Stage__c 
                                                        WHERE Effective_Start_Date__c IN :allDates AND Product__c IN :allFinalProductIds AND 
                                                        Price_Book__c IN :allFinalPBIds AND (LastModifiedDate >= :todayDate AND 
                                                                                          LastModifiedDate <= :tomorrowDate) ORDER BY Status__c DESC];
        for(Pricebook_Entry_Stage__c pbe: listy){
            SBPriceBookEntryStageNewRecord.SBPricebookEntryStageChange abc = new SBPriceBookEntryStageNewRecord.SBPricebookEntryStageChange();
            abc.id = pbe.Id;
            abc.changedBy = pbe.Owner.Name;
            abc.toPrice = pbe.price__c;
            abc.status = pbe.Status__c;
            abc.changeDate = pbe.LastModifiedDate;
            String key = pbe.Product__c+'::::'+pbe.Price_Book__c+'::::'+SSUtil.getYYYYMMDDFromdate(pbe.Effective_Start_Date__c);
            System.debug('SBPricbookStageEntryController: key1: '+key);
            if(!resPreData.containsKey(key)){
                resPreData.put(key, new List<SBPriceBookEntryStageNewRecord.SBPricebookEntryStageChange>());
            }
            System.debug('SBPricbookStageEntryController: abc1: '+abc);
            resPreData.get(key).add(abc);
        }
        for(Object prStageEntryObj : pricebookStageEntryList){
            Map<String,Object> pricebookStageEntryObj = (Map<String,Object>) prStageEntryObj;
            String prodCode = String.valueOf(pricebookStageEntryObj.get('Product Code'));
            String pbName = String.valueOf(pricebookStageEntryObj.get('Price Book Name'));
            String dateStrVal = String.valueOf(pricebookStageEntryObj.get('Effective Start Date'));
            Decimal price = Decimal.valueOf((String)pricebookStageEntryObj.get('Price'));
            Date dateObj = Date.today();
            try{
                if(dateStrVal.contains('T')){
                    List<String> dateStr = dateStrVal.split('T')[0].split('-'); 
                    System.debug(dateStr);
                    dateObj = Date.newinstance( Integer.valueOf(dateStr[0]),Integer.valueOf(dateStr[1]), Integer.valueOf(dateStr[2]));
                }else{
                    if(dateStrVal.contains('-')){
                        dateObj = Date.valueOf(dateStrVal);
                    }else{
                        dateObj = Date.parse(dateStrVal);
                    }
                }
            }catch(Exception e){}
            String productId = proCodeProObjMap.containsKey(prodCode) ? proCodeProObjMap.get(prodCode).Id : '';
            String pbId = pbNamePbObjMap.containsKey(pbName) ? pbNamePbObjMap.get(pbName).Id : '';
            String key = productId+'::::'+pbId+'::::'+SSUtil.getYYYYMMDDFromdate(dateObj);
            System.debug('SBPricbookStageEntryController: key2: '+key);
            if(resPreData.containsKey(key)){
                String keyFinal = prodCode+'::::'+pbName+'::::'+SSUtil.getYYYYMMDDFromdate(dateObj);
                SBPricebookEntryStageChangeWrapper resp = new SBPricebookEntryStageChangeWrapper();
                resp.productCode = prodCode;
                resp.pricebookName = pbName;
                resp.price = price;
                resp.effectiveStartDate = dateObj;
                resp.duplicates = resPreData.get(key);
                res.add(resp);
            }
        }
        return JSON.serialize(res);
    }
    
    @AuraEnabled
    global static String createPricebookStageEntry1(String jsonStr){
        Map<String,Object> res = new Map<String,Object>();
        try{
            Savepoint sp = Database.setSavepoint();

            Map<String,Object> jsonMap = (Map<String,Object>) JSON.deserializeUntyped(jsonStr);
            List<Object> pricebookStageEntryList = (List<Object>) jsonMap.get('pricebookStageEntries');
            Set<String> productCodeList = new Set<String>();
            Set<String> pricebookNameList = new Set<String>();
            for(Object prStageEntryObj : pricebookStageEntryList){
                Map<String,Object> pricebookStageEntryObj = (Map<String,Object>) prStageEntryObj;
                productCodeList.add(String.valueOf(pricebookStageEntryObj.get('Product Code')));
                pricebookNameList.add(String.valueOf(pricebookStageEntryObj.get('Price Book Name')));
            }
            
            /*
            Map<String,Pricebook2> pricebookNamePricebookObjMap = new Map<String,Pricebook2>();
            List<Pricebook2> pricebookList = [Select Id,Name From Pricebook2 Where Name IN: pricebookNameList];
            for(Pricebook2 pricebookObj : pricebookList){
                pricebookNamePricebookObjMap.put(pricebookObj.Name, pricebookObj);
            }
            */

            Map<String,Product2> proCodeProObjMap = new Map<String,Product2>();
            List<Product2> productList = [Select Id,ProductCode, IsActive From Product2 Where ProductCode IN: productCodeList ORDER BY LastModifiedDate ASC];
            for(Product2 productObj : productList){
                if(!proCodeProObjMap.containsKey(productObj.ProductCode) || 
                  productObj.IsActive){
                    proCodeProObjMap.put(productObj.ProductCode, productObj);
                }
            }
            
            List<Pricebook_Entry_Stage__c> allExistingPBEs = [SELECT Id, Price_Book__r.Name, Product__r.ProductCode, Effective_Start_Date__c FROM Pricebook_Entry_Stage__c WHERE Price_Job__c  = '' AND Status__c = ''];
            Map<String, String> existingPBNameProddateToId = new Map<String, String>();
            for(Pricebook_Entry_Stage__c extPBE: allExistingPBEs){
                String localKey = extPBE.Price_Book__r.Name+extPBE.Product__r.ProductCode;
                if(extPBE.Effective_Start_Date__c != null){
                    localKey += extPBE.Effective_Start_Date__c.year()+'-'+extPBE.Effective_Start_Date__c.month()+'-'+extPBE.Effective_Start_Date__c.day();
                }
                existingPBNameProddateToId.put(localKey, extPBE.Id);
            }

            List<Pricebook_Entry_Stage__c> pricebookEntyStageObjList = new List<Pricebook_Entry_Stage__c>();
            for(Object prStageEntryObj : pricebookStageEntryList){
                Map<String,Object> pricebookStageEntryObj = (Map<String,Object>) prStageEntryObj;
                String productCode = String.valueOf(pricebookStageEntryObj.get('Product Code'));
                String pricebookName = String.valueOf(pricebookStageEntryObj.get('Price Book Name'));
                String dateStrVal = String.valueOf(pricebookStageEntryObj.get('Effective Start Date'));
                Decimal price = Decimal.valueOf((String)pricebookStageEntryObj.get('Price'));
                
                Pricebook_Entry_Stage__c pricebookEntyStageObj = new Pricebook_Entry_Stage__c();
                if(dateStrVal.contains('T')){
                    List<String> dateStr = dateStrVal.split('T')[0].split('-'); 
                    System.debug(dateStr);
                    pricebookEntyStageObj.Effective_Start_Date__c = Date.newinstance( Integer.valueOf(dateStr[0]),
                        Integer.valueOf(dateStr[1]), Integer.valueOf(dateStr[2]));
                }else{
                    if(dateStrVal.contains('-')){
                        pricebookEntyStageObj.Effective_Start_Date__c = Date.valueOf(dateStrVal);
                    }else{
                        pricebookEntyStageObj.Effective_Start_Date__c = Date.parse(dateStrVal);
                    }
                }
                
                String localKey = pricebookName+productCode;
                if(pricebookEntyStageObj.Effective_Start_Date__c != null){
                    localKey += pricebookEntyStageObj.Effective_Start_Date__c.year()+'-'+pricebookEntyStageObj.Effective_Start_Date__c.month()+'-'+pricebookEntyStageObj.Effective_Start_Date__c.day();
                }
                if(existingPBNameProddateToId.containsKey(localKey)){
                    String localId = existingPBNameProddateToId.get(localKey);
                    pricebookEntyStageObjList.add(new Pricebook_Entry_Stage__c(
                        Id = localId,
                        price__c = price
                    ));
                }else{
                    pricebookEntyStageObj.Is_Uploaded__c = true;
                    pricebookEntyStageObj.price__c = price;
                    pricebookEntyStageObj.Price_Book__r = new PriceBook2(Name = String.valueOf(pricebookStageEntryObj.get('Price Book Name')));
                    /*
                    if(pricebookNamePricebookObjMap.containsKey(pricebookName))
                        pricebookEntyStageObj.Price_Book__c = pricebookNamePricebookObjMap.get(pricebookName).Id; 
                    */
                    //pricebookEntyStageObj.Product__r = new Product2(ProductCode = String.valueOf(pricebookStageEntryObj.get('Product Code')));
                    if(proCodeProObjMap.containsKey(productCode))
                        pricebookEntyStageObj.Product__c = proCodeProObjMap.get(productCode).Id; 
                    pricebookEntyStageObjList.add(pricebookEntyStageObj);
                   
                }
                
                
            }
            String failedMsg = '';
            List<SBFailedRecord> failedRecordList = new List<SBFailedRecord>();
            if(!pricebookEntyStageObjList.isEmpty()){
                Database.UpsertResult[] srList = Database.upsert(pricebookEntyStageObjList, false);
                integer recordIndex = 0;
                for (Database.UpsertResult sr : srList) {
                    System.debug('sr : ' + sr);
                    if (sr.isSuccess()&& !test.isRunningTest()) {
                        System.debug('Successfully inserted Pricebook Staging Entry. ID: ' + sr.getId());
                    }   
                    else {
                        Pricebook_Entry_Stage__c pricebookEntyStageObj = pricebookEntyStageObjList[recordIndex];
                        SBFailedRecord failedRecord = new SBFailedRecord();
                        failedRecord.index = recordIndex;
                        for(Database.Error err : sr.getErrors()) {
                            system.debug('err'+err);
                            System.debug(err.getStatusCode() + ': ' + err.getMessage());
                            failedRecord.errorMessage = err.getStatusCode() + ': ' + err.getMessage();
                        }
                        failedMsg += + '('+ (recordIndex + 1)+') ' + failedRecord.errorMessage+'; ';
                        failedRecordList.add(failedRecord);
                    }
                    recordIndex++;
                }
                //insert pricebookEntyStageHH
            }
            if(!failedRecordList.isEmpty()){
                Database.rollback(sp);
                res.put('status', false);
                res.put('failedRecords', failedRecordList);  
                res.put('failedMsg', failedMsg);  
            }else{
                res.put('status', true);
            }
        }catch(Exception e){
            System.debug('Error..'+e.getMessage());
            res.put('status', false);
        }
        return JSON.serializePretty(res); 
    }
    
    
    
}