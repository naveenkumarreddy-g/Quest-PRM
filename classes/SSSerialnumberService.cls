global class SSSerialnumberService {
    
    global class PRVSerialNumberModel{
        global String serialNumber{set; get;}
        global String productGroup{set; get;}
        global String tenantId{set; get;}
        
        global PRVSerialNumberModel(){}
        
        global PRVSerialNumberModel(String serialNumber, String tenantId, String productGroup){
            this.serialNumber = serialNumber;
            this.tenantId = tenantId;
            this.productGroup = productGroup;
        }
    }
    
    global static String getSerialNumber(String tenantGroup){
        return SSGuidUtils.generateRandomNumber(18);
    }
    
    global static String getTenantId(String tenantGroup){
        return SSGuidUtils.getGUID();
    }

    
    global static PRVSerialNumberModel generateSerialNumberForEvalRequestAndProduct(Eval_Request__c evalReq, Eval_Product__c evalProd, String tenantGroup,
                                                                                   String existingTenantId){
        String serialNumber = getSerialNumber(tenantGroup);
        String tenantId = '';
        if(String.isBlank(existingTenantId)){
            tenantId = getTenantId(tenantGroup);
        }else{
            tenantId = existingTenantId;
        }
        Eval_Serial_Number__c serialNum = new Eval_Serial_Number__c();
        serialNum.Software_Serial_Number__c = serialNumber;
        if(evalReq != null){
            serialNum.Eval_Request__c = evalReq.Id;
        }
        if(evalProd != null){
            serialNum.Eval_Product__c = evalProd.Id;
        }
        insert serialNum;
        PRVSerialNumberModel resp = new PRVSerialNumberModel();
        resp.serialNumber = serialNumber;
        resp.tenantId = tenantId;
        return resp;
    }
    
    /**
     * Update Eval Serial Number Start and Expiry dates.
     * @param evalReq Eval Request
     */
    global static void activateEvalSerialNumbersOfEvalRequest(Eval_Request__c evalReq) {
        try {
            List<Eval_Serial_Number__c> evalSerialNumbers = new List<Eval_Serial_Number__c>();
            for (Eval_Serial_Number__c evalSN : [SELECT Id, Software_Serial_Number__c, 
                                                 License_Activated_Date__c,License_Expiry_Date__c, 
                                                 Eval_Product__c, Eval_Product__r.Product_Category__c,
                                                 //Commented on 18/03/2024 for SSDC-292 
                                                 //Eval_Inventory__r.Name,
                                                 Eval_Product__r.Product__c FROM Eval_Serial_Number__c WHERE Eval_Request__c =: evalReq.Id]) {
                String serialNumber = evalSN.Software_Serial_Number__c;
                //Commented on 18/03/2024 for SSDC-292
                /*if(String.isBlank(serialNumber)){
                    serialNumber = evalSN.Eval_Inventory__r.Name;
                }*/
                System.debug('SSSerialnumberService: SerialNumber: '+serialNumber);
                Date startDate = null;
                Date endDate = null;
                for (Entitlement ent : [SELECT Id, Serial_Number__c, StartDate, EndDate FROM Entitlement WHERE Serial_Number__c =: serialNumber]){
                    System.debug('SSSerialnumberService: Entitlements: '+ent);
                    if(startDate == null || startDate > ent.StartDate){
                        startDate = ent.StartDate;
                    }
                    if(endDate == null || endDate < ent.EndDate){
                        endDate = ent.EndDate;
                    }
                    System.debug('SSSerialnumberService: Entitlements: StartDate: '+startDate);
                    System.debug('SSSerialnumberService: Entitlements: EndDate:  '+endDate);
                    System.debug('SSSerialnumberService: Entitlements: Ent StartDate: '+ ent.StartDate);
                    System.debug('SSSerialnumberService: Entitlements: Ent EndDate:  '+ent.EndDate);
                }
                if(startDate == null){
                    startDate = Date.today();
                }
                if(endDate == null){
                    endDate = startDate;
                }
                evalSN.License_Activated_Date__c = startDate;
                evalSN.License_Expiry_Date__c = endDate;
                System.debug('SSSerialnumberService: Activate Serial Number: '+evalSN);
                evalSerialNumbers.add(evalSN);
            }
            if (!evalSerialNumbers.isEmpty()) {
                update evalSerialNumbers;
            }
        } catch(Exception e) {
            System.debug('SSSerialnumberService: Activate Serial Numbers: '+e.getMessage());
        }
    }
}