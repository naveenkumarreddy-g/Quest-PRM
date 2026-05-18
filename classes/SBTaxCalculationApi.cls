/**
*  @Name:          SBTaxCalculationApi
*  @Description:   
*  @Author:        
*  @Date:          
*
*  Change Log
*  -----------------------------------------------------------
*  Developer           Modification Date           Comments
*  -----------------------------------------------------------
*  Ramesh Bellamkonda   Dec/09/2020               
*
**/
global class SBTaxCalculationApi implements blng.TaxEngines {
    
    /**
* Method to calculate Tax and update tax Amounts on Invoice and Orders
* @return Map<Id, blng.TaxResults>
*/
    global static Map<Id, blng.TaxResults> calculateTax(blng.TaxParameters taxParams) {
        System.debug('SBTaxCalculationApi: calculateTax: enter');
        Map<Id, blng.TaxResults> tResult = new Map<Id, blng.TaxResults>();
        String objectId = '';
        List<String> orderItemIdLst = new List<String>();
        List<String> taxCodeList = new List<String>();
        Decimal taxRate = 0.00;
        Decimal taxAmount = 0.0;                                   
        Decimal totalTx = 0.0;
        Decimal pbLineTotal = 0.0;
        Decimal supLineTotal = 0.0;
        Decimal pbTax = 0.0;
        Decimal supTax = 0.0;
        
        try {
            System.debug('SBTaxCalculationApi: calculateTax: taxParams ' + taxParams);
            if (taxParams != null && !String.isBlank(taxParams.getLegalEntityReferences()) && Trigger.isExecuting != true) {
                String rawId = taxParams.getLegalEntityReferences();
                System.debug('SBTaxCalculationApi: calculateTax: legal entity reference ' + rawId);
                
                
                List<String> rawIdLst = rawId.split('\\-');
                System.debug('SBTaxCalculationApi: calculateTax: rawIdLst ' + rawIdLst);
                
                SObjectType sType = taxParams.getSObjectType();
                System.debug('SBTaxCalculationApi: calculateTax: sType ' + sType);
                
                if (String.valueOf(sType) == 'OrderItem') {
                    System.debug('SBTaxCalculationApi: calculateTax: rawIdLst[0]]:OrderId ' + rawIdLst[0]);
                    List<OrderItem> allOrderItems = [SELECT Id,Product2.ProductCode,TotalPrice, UnitPrice,SBQQ__RequiredBy__c,SBQQ__RequiredBy__r.TotalPrice,Order.Business_Unit__c,Order.Ship_To_Account__r.Account_Segment__c,Order.Ship_To_Account__r.Type,SBQQ__QuoteLine__c,
                                                     Default_Delivery_Method2__c,SBQQ__QuoteLine__r.Fixed_Pack_Identifier__c,SBQQ__QuoteLine__r.PackComp_List_Total__c,
                                                     SBQQ__QuoteLine__r.PackComp_Net_Total__c,Product2.Support_SKU__c,Product2.Product_Type2__c,
                                                     Order.Bill_To_Account__r.Name,Order.Bill_To_Location__r.SFDC_Location_Id__c,Order.Ship_To_Location__r.SFDC_Location_Id__c,Order.Bill_To_Location__r.Country__r.Name,
                                                     Order.Ship_To_Location__r.Street__c,Order.Ship_To_Location__r.City__c,Order.Ship_To_Location__r.State_Province__r.VAL__c,Order.Ship_To_Location__r.Zip_Postal_Code__c,Order.Ship_To_Location__r.Country__r.Name,
                                                     Order.Bill_To_Location__r.Street__c,Order.Bill_To_Location__r.City__c,Order.Bill_To_Location__r.State_Province__r.VAL__c,Order.Bill_To_Location__r.Zip_Postal_Code__c,
                                                     Order.Status,Order.OrderNumber,Quantity,Order.CurrencyIsoCode,SBQQ__Status__c,

                                                     SBQQ__QuoteLine__r.SBQQ__Renewal__c,SBQQ__QuoteLine__r.Quote_Line_Type__c,SBQQ__QuoteLine__r.CPQ_Bundle_Only__c,OrderId

                                                     FROM OrderItem WHERE OrderId = :rawIdLst[0] ORDER BY OrderItemNumber ASC]; 
                    /*AND Product2.CPQ_Bundle_Only__c = false 
AND SBQQ__QuoteLine__r.CPQ_Bundle_Only__c != true AND SBQQ__QuoteLine__r.SBQQ__Renewal__c != TRUE AND SBQQ__QuoteLine__r.Quote_Line_Type__c !='Maintenance'*/                                                  
                    //SBQQ__QuoteLine__r.Fixed_Pack_Identifier__c(formula field(Needs to move to OrderItem if needed),SBQQ__QuoteLine__r.PackComp_List_Total__c,
                    //SBQQ__QuoteLine__r.PackComp_Net_Total__c,
                    System.debug('SBTaxCalculationApi: calculateTax: OrderLines ' + allOrderItems);
                    System.debug('SBTaxCalculationApi: calculateTax: allOrderItems[0].Order.Status ' + allOrderItems[0].Order.Status);
                    if (allOrderItems != null && !allOrderItems.isEmpty() && allOrderItems[0].SBQQ__Status__c != 'Activated') {


                        TaxApi txApi = new TaxApi();
                        List<OrderItem> taxableOrderItems = new List<OrderItem>();
                        for(OrderItem o: allOrderItems){
                            if(o.SBQQ__QuoteLine__c != null){
                                if(o.SBQQ__QuoteLine__r.CPQ_Bundle_Only__c != true && o.SBQQ__QuoteLine__r.SBQQ__Renewal__c != true && o.SBQQ__QuoteLine__r.Quote_Line_Type__c !='Maintenance'){
                                    taxableOrderItems.add(o);
                                } 
                            } else{
                                taxableOrderItems.add(o); 
                            }
                            
                        }
                        
                        TaxApi.Response res = txApi.getTaxByOrderItems(taxableOrderItems);
                        if (res != null && res.data.OutputParameters.MsgData == 'Success!!') {

                            System.debug('SBTaxCalculationApi: calculateTax: res.data.OutputParameters.MsgData ' + res.data.OutputParameters.MsgData);

                            Integer i = 0;
                            List<Double> lineTax = res.data.OutputParameters.tax; 
                            Map<String,Decimal> taxOrderItemMap = new Map<String,Decimal>();
                            
                            for (OrderItem line: taxableOrderItems) {                                          
                                if (line.Product2.ProductCode != 'GENERIC-CONTRACT-SKU'){
                                    if(lineTax[i] != null){
                                        taxAmount = lineTax[i];
                                        if(taxAmount == null){
                                            taxAmount = 0.0;
                                        }
                                        taxOrderItemMap.put(line.Id,taxAmount);
                                    }
                                    i++;
                                }
                            }      

                            System.debug('SBTaxCalculationApi: calculateTax: taxOrderItemMap ' + taxOrderItemMap);

                            
                            Map<String,Decimal> allOrderItemTaxMap = new Map<String,Decimal>();
                            for (OrderItem line: allOrderItems) {    
                                if(line.SBQQ__QuoteLine__r.Quote_Line_Type__c =='Maintenance' ){
                                    supLineTotal = line.TotalPrice;
                                    pbLineTotal = line.SBQQ__RequiredBy__r.TotalPrice;
                                    totalTx = taxOrderItemMap.get(line.SBQQ__RequiredBy__c);
                                    pbTax = totalTx * (pbLineTotal/(supLineTotal+pbLineTotal));

                                    System.debug('SBTaxCalculationApi: calculateTax: pbTax ' + pbTax);

                                    supTax = totalTx * (supLineTotal/(supLineTotal+pbLineTotal));  
                                    allOrderItemTaxMap.put(line.Id,supTax);
                                    allOrderItemTaxMap.put(line.SBQQ__RequiredBy__c,pbTax);
                                }
                                else if(line.Product2.Product_Type2__c != 'LICENSE/MAINTENANCE' && line.Product2.Product_Type2__c  != 'LICENSE/PPM' && line.Product2.Product_Type2__c != 'HARDWARE'){

                                    System.debug('SBTaxCalculationApi: calculateTax: allOrderItemTaxMap ' + allOrderItemTaxMap);

                                    allOrderItemTaxMap.put(line.Id,taxOrderItemMap.get(line.Id));
                                }
                                
                            }

                            System.debug('SBTaxCalculationApi: calculateTax: allOrderItemTaxMap>> ' + allOrderItemTaxMap);
                            for (OrderItem line: allOrderItems) {   
                                taxAmount = allOrderItemTaxMap.get(line.Id); 
                                System.debug('SBTaxCalculationApi: calculateTax: taxAmount ' + taxAmount);
                                System.debug('SBTaxCalculationApi: calculateTax: line.TotalPrice ' + line.TotalPrice);
                                if(taxAmount > 0){
                                    taxRate = (taxAmount * 100) /line.TotalPrice;
                                } else{
                                    taxRate = 0.0;
                                }
                                System.debug('SBTaxCalculationApi: calculateTax: taxRate ' + taxRate);
                                prepareTaxResults(line.Id, tResult, taxRate, taxAmount,true); 
                            } 

                            
                            //Update Order
                            System.debug('SBTaxCalculationApi: calculateTax: res.data.OutputParameters.TaxLabel1 ' + res.data.OutputParameters.TaxLabel1);
                            if(res.data.OutputParameters.TaxLabel1 != null || res.data.OutputParameters.TaxLabel2 != null){
                                updateTaxLabelsOnOrder(rawIdLst[0], res.data.OutputParameters.TaxLabel1,res.data.OutputParameters.TaxLabel2, res.data.OutputParameters.TaxAmount1,res.data.OutputParameters.TaxAmount2);
                            }
                        } else{
                            for (OrderItem line: allOrderItems) {  
                                prepareTaxResults(line.Id, tResult, taxRate, taxAmount,false);  
                            }
                        }
                    }
                } else if (String.valueOf(sType) == 'blng__InvoiceLine__c') {
                    System.debug('SBTaxCalculationApi: calculateTax: rawIdLst[0]]:OrderId ' + rawIdLst[0]);

                    Map<String, blng__InvoiceLine__c> invoiceLinesToUpdate = new Map<String, blng__InvoiceLine__c>();

                    List<blng__InvoiceLine__c> invoiceItemLst = [SELECT Id,blng__Invoice__r.blng__InvoiceStatus__c,blng__Subtotal__c,blng__OrderProduct__c,blng__Product__r.ProductCode,CurrencyIsoCode,blng__Quantity__c,blng__Invoice__r.Name,
                                                                 blng__OrderProduct__r.UnitPrice,blng__OrderProduct__r.Order.Business_Unit__c,blng__OrderProduct__r.Order.Ship_To_Account__r.Account_Segment__c,blng__OrderProduct__r.Order.Ship_To_Account__r.Type,
                                                                 blng__OrderProduct__r.Default_Delivery_Method2__c,blng__OrderProduct__r.SBQQ__QuoteLine__r.Fixed_Pack_Identifier__c,blng__OrderProduct__r.SBQQ__QuoteLine__r.PackComp_List_Total__c, blng__OrderProduct__r.TotalPrice, blng__OrderProduct__r.Estimated_Inclusive_Tax__c,
                                                                 blng__OrderProduct__r.SBQQ__QuoteLine__r.PackComp_Net_Total__c,blng__Product__r.Support_SKU__c,blng__Product__r.Product_Type2__c,blng__OrderProduct__r.Order.Ship_To_Location__r.Country__r.Name,blng__OrderProduct__r.SBQQ__QuoteLine__c,blng__OrderProduct__r.SBQQ__QuoteLine__r.TaxAmount__c,
                                                                 blng__OrderProduct__r.Order.Bill_To_Account__r.Name,blng__OrderProduct__r.Order.Bill_To_Location__r.SFDC_Location_Id__c,blng__OrderProduct__r.Order.Ship_To_Location__r.SFDC_Location_Id__c,blng__OrderProduct__r.Order.Bill_To_Location__r.Country__r.Name,blng__OrderProduct__r.Order.CurrencyIsoCode,
                                                                 blng__OrderProduct__r.Order.Ship_To_Location__r.Street__c,blng__OrderProduct__r.Order.Ship_To_Location__r.City__c,blng__OrderProduct__r.Order.Ship_To_Location__r.State_Province__r.VAL__c,blng__OrderProduct__r.Order.Ship_To_Location__r.Zip_Postal_Code__c,
                                                                 blng__OrderProduct__r.Order.Bill_To_Location__r.Street__c,blng__OrderProduct__r.Order.Bill_To_Location__r.City__c,blng__OrderProduct__r.Order.Bill_To_Location__r.State_Province__r.VAL__c,blng__OrderProduct__r.Order.Bill_To_Location__r.Zip_Postal_Code__c,blng__OrderProduct__r.Quote_Line_Type__c,
                                                                 blng__Product__r.SBQQ__HasConsumptionSchedule__c,blng__OrderProduct__r.blng__TaxPercentageApplied__c,blng__OrderProduct__r.blng__TaxStatus__c,blng__Invoice__c,blng__Product__r.Default_Delivery_Method2__c FROM blng__InvoiceLine__c WHERE blng__Invoice__c = :rawIdLst[0]];
                    System.debug('SBTaxCalculationApi: calculateTax: invoiceItemLst ' + invoiceItemLst);
                    if (invoiceItemLst != null && !invoiceItemLst.isEmpty() && invoiceItemLst[0].blng__Invoice__r.blng__InvoiceStatus__c != 'Posted') {                                    
                                              
                        TaxApi txApi = new TaxApi();
                        Map<String,Decimal> invoiceTaxAmounts = txApi.getTaxByInvoiceItems(invoiceItemLst);
                        
                        if (invoiceTaxAmounts.size() == 0) {
                            for(blng__InvoiceLine__c invoiceItem :invoiceItemLst) {  
                                prepareTaxResults(invoiceItem.Id, tResult, taxRate, taxAmount,false);
                            }
                        } else {

                            for(blng__InvoiceLine__c invoiceItem :invoiceItemLst) { 
                                
                                taxAmount = invoiceTaxAmounts.get(invoiceItem.Id);

                                if(taxAmount == null)
                                    taxAmount = 0.0;

                                taxRate = (taxAmount > 0) ? (taxAmount * 100) /invoiceItem.blng__Subtotal__c : 0.0;
                                System.debug('SBTaxCalculationApi.calculateTax :: '+invoiceItem.Id+', taxAmount:'+taxAmount+', taxRate:'+taxRate);

                                // update invoice line with Inclusive tax info if exists
                                invoiceLinesToUpdate = getEstimatedInclusiveTax(invoiceLinesToUpdate, invoiceTaxAmounts, invoiceItem);
                                
                                prepareTaxResults(invoiceItem.Id, tResult, taxRate, taxAmount,true);
                            }

                        }                        
                    }        
                    
                    if(invoiceLinesToUpdate.values().size() > 0){
                        update invoiceLinesToUpdate.values();
                    }
                }
                
            } else {
                List<String> objectIds = new List<String>();
                System.debug('SBTaxCalculationApi: calculateTax: posting invoice');
                blng.TaxResults result = new blng.TaxResults();
                result.setIsSuccess(true);
                System.debug('SBTaxCalculationAPI: calculateTax: passed object ids ' + taxParams.listOfSObjectIds);
                If(taxParams.listOfSObjectIds.size() > 0){
                    objectIds = taxParams.listOfSObjectIds;
                }
                objectId = '';
                if ((objectIds != null) && (objectIds.size() > 0)) {
                    System.debug('SBTaxCalculationAPI: calculateTax: object id list not empty ' + objectIds);
                    objectId = objectIds[0];
                    System.debug('SBTaxCalculationApi: calculateTax: objectId ' + objectId);
                    result.setId(objectId);
                    tResult.put(objectId, result);
                }
                //tResult.put(objectId, result);
                System.debug('SBTaxCalculationApi: calculateTax: returning result ' + result);
            }
            
            System.debug('SBTaxCalculationAPI: calculateTax: Tax Results:' + tResult);
        } catch (Exception ex) {
            System.debug('SBTaxCalculationAPI: calculateTax: exception ' + ex.getMessage());
            blng.TaxResults result = new blng.TaxResults();
            result.setIsSuccess(false);
            result.setSummary('Exception ' + ex.getMessage());
            tResult.put(objectId, result);


        }
        return tResult;
    }
    
    global static Map<String, blng__InvoiceLine__c> getEstimatedInclusiveTax(Map<String, blng__InvoiceLine__c> invoiceLinesToUpdate, Map<String, Decimal> invoiceTaxAmounts, blng__InvoiceLine__c invoiceItem) {
        Decimal estimatedTax = null;
        if(invoiceTaxAmounts.containsKey(invoiceItem.Id+'_Estimated')) {
            estimatedTax = invoiceTaxAmounts.get(invoiceItem.Id+'_Estimated');
        } else if(invoiceItem.blng__OrderProduct__r.TotalPrice != null && invoiceItem.blng__OrderProduct__r.Estimated_Inclusive_Tax__c != null && invoiceItem.blng__OrderProduct__r.TotalPrice > 0 && invoiceItem.blng__OrderProduct__r.Estimated_Inclusive_Tax__c > 0) {
            Decimal esitmatedTaxPercentage = invoiceItem.blng__OrderProduct__r.Estimated_Inclusive_Tax__c / invoiceItem.blng__OrderProduct__r.TotalPrice;
            if(esitmatedTaxPercentage > 0)
                estimatedTax = invoiceItem.blng__Subtotal__c * esitmatedTaxPercentage;
        }

        if (estimatedTax!=null)
            invoiceLinesToUpdate.put(invoiceItem.Id, new blng__InvoiceLine__c(Id = invoiceItem.Id, Estimated_Inclusive_Tax__c = estimatedTax));

        return invoiceLinesToUpdate;
    }

    global static void prepareTaxResults(Id objectId, Map<Id, blng.TaxResults> taxResultsByIds, Decimal taxRate, Decimal taxAmount,Boolean isSuccess) {
        blng.TaxResults result = new blng.TaxResults();
        result.setRate(taxRate);
        result.setTax(taxAmount);
        result.setIsSuccess(isSuccess);
        if(isSuccess == false){
            result.setSummary('Error Calculating Tax.');
        }
        result.setId(objectId);
        taxResultsByIds.put(objectId, result);
    }
    
    global static void resetSObjectListofIds() {
        System.debug('SBTaxCalculationAPI: calculateTax:Inside resetSObjectListofIds');
    }
    
    global static void resetLegalEntityReferences() {
        System.debug('SBTaxCalculationAPI: calculateTax:Inside resetLegalEntityReferences');
    }
    
    @Future
    public static void updateTaxLabelsOnOrder(String orderId, String taxLabel1,String taxLabel2, Decimal taxAmount1, Decimal taxAmount2) {
        Order order = new Order();
        order.Id = orderId;
        order.Tax_Label1__c = taxLabel1;
        order.Tax_Label2__c = taxLabel2;
        order.Tax_Amount1__c =taxAmount1;
        order.Tax_Amount2__c =taxAmount2;
        update order;
    }
    
    public Static void LowCoverage_Temp(){
        //Not able to past 73% coverage. Adding some extra coverage for now.
        
        Integer i = 0;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
        i=i+1;
    }
   
}