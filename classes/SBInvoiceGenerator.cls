public with sharing class SBInvoiceGenerator {
    public blng__Invoice__c invoiceRec{get;set;}
    public SB_Invoice_Template__c sbInvoiceTemplateObj{get;set;}
    public SB_Invoice_Template__c invoiceLogo{get;set;}
    public blng__Invoice__c invoiceAccount{get;set;}
    public List<blng__InvoiceLine__c> invoiceLines{get;set;}
    public blng__Invoice__c invoiceOrder{get;set;}

    public Decimal totalSubtotal{get;set;}
    public Decimal totalTax{get;set;}
    public Decimal totalEstimatedTax{get;set;}
    public Decimal totalAmount{get;set;}
    public Boolean isTaxInclusive {get; set;}

    public String filename{get;set;}
    public Boolean isJapanieseTemplate;
    
    public String endUserContact{get;set;}
    public String poNumber{get;set;}

    public Map<String,String> pageLabelsMap{
        get{
            if(isJapanieseTemplate){
                pageLabelsMap = new Map<String,String>{
                    'Invoice' => '請求書',
                    'Bill To' => '請求先',
                    'Ship To' => '納入先',
                    'Invoice Number' => '請求書番号',
                    'Invoice Date' => '発行日',
                    'Customer Number' => '顧客番号',
                    'Page' => 'ページ',
                    'Purchase Order Number' => '貴社注文書番号',
                    'End User' => '販売代理店様／エンドユーザー様',
                    'Reference' => '参照',
                    'Charge Period' => '充電期間',
                    'Item Description' => '商品名',
                    'Qty' => '数量',
                    'Subtotal' => '小計',
                    'VAT / Tax' => '消費税',
                    'TOTAL' => '合計',
                    'Payment Instructions' => 'お振込先',
                    'Payment Terms' => 'お支払期',
                    'Summary' => '概要',
                    'Subtotal' => '小計',
                    'Sales Tax' => '消費税',
                    'Included' => '含まれています',
                    'Total' => '合計',
                    'Client Name' => 'クライアント名',
                    'Client License Type' => 'クライアントライセンスタイプ'
                };
            }else{
                pageLabelsMap = new Map<String,String>{
                    'Invoice' => 'Invoice',
                    'Bill To' => 'Bill To',
                    'Ship To' => 'Ship To',
                    'Invoice Number' => 'Invoice Number',
                    'Invoice Date' => 'Invoice Date',
                    'Customer Number' => 'Customer Number',
                    'Page' => 'Page',
                    'Purchase Order Number' => 'Purchase Order Number',
                    'End User' => 'End User',
                    'Reference' => 'Reference',
                    'Charge Period' => 'Charge Period',
                    'Item Description' => 'Item Description',
                    'Qty' => 'Qty',
                    'Subtotal' => 'Subtotal',
                    'VAT / Tax' => 'VAT / Tax',
                    'TOTAL' => 'TOTAL',
                    'Payment Instructions' => 'Payment Instructions',
                    'Payment Terms' => 'Payment Terms',
                    'Summary' => 'Summary',
                    'Subtotal' => 'Subtotal',
                    'Sales Tax' => 'Sales Tax',
                    'Included' => 'Included',
                    'Total' => 'Total',
                    'Client Name' => 'Client Name',
                    'Client License Type' => 'Client License Type',
                    'VAT Rate' => 'VAT Rate',
                    'VAT' => 'VAT'
                };
            }   
            return pageLabelsMap;
        }
        set;
    }

    public SBInvoiceGenerator() {
        Map<String,Object> params = ApexPages.currentPage().getParameters();
        String invoiceId = (String) params.get('id');
        String sbInvoiceTemplateId = (String) params.get('sbTempId');
        String sbInvLogoId = (String) params.get('sbInvLogoId');
        filename =  (String) params.get('filename');
        System.debug('params..'+params);

        invoiceRec = 
            [
                SELECT  
                    Id,
                    Name,
                    blng__InvoiceDate__c
                FROM blng__Invoice__c
                WHERE Id=: invoiceId
            ];

        sbInvoiceTemplateObj = 
            [
                SELECT 
                    Id, 
                    Country__c, 
                    CurrencyIsoCode, 
                    Company__c, 
                    Header_Company_Address__c, 
                    Footer_Payment_Bank_Info__c, 
                    Footer_Remit_To__c, 
                    Name
                    //Footer_Company_Address__c 
                FROM SB_Invoice_Template__c 
                WHERE Id =: sbInvoiceTemplateId
            ];
        
        if(sbInvoiceTemplateObj.Name =='JAPANESE GENERIC TEMPLATE'){
            isJapanieseTemplate = true;
        }else{
            isJapanieseTemplate = false;
        }

        System.debug('sbInvLogoId..'+sbInvLogoId);
        invoiceLogo =  [
            SELECT 
                Id, 
                Header_Company_Address__c,
                Name
            FROM SB_Invoice_Template__c 
            WHERE Id =: sbInvLogoId
        ];

        System.debug('invoiceId..'+invoiceId);
        invoiceAccount = 
            [
                SELECT 
                    Id,
                    SB_Order__r.Bill_To_Account__r.Name, 
                    SB_Order__r.Bill_To_Account__r.BillingAddress, 
                    SB_Order__r.Bill_To_Account__r.AccountNumber, 
                    SB_Order__r.Bill_To_Account__r.S_BillTo_AccountName__c, 
                    SB_Order__r.Bill_To_Account__r.Payment_Terms__c, 
                    SB_Order__r.Ship_To_Account__r.Name,
                    
                    SB_Order__r.End_User_Contact__r.FirstName, // Contact Fields
                    SB_Order__r.End_User_Contact__r.LastName
                FROM blng__Invoice__c 
                WHERE Id =: invoiceId
            ];

        invoiceLines =
            [
                SELECT 
                    blng__Balance__c,
                    blng__ChargeDate__c, 
                    blng__Credits__c, 
                    blng__DebitsPaymentAllocations__c, 
                    blng__EndDate__c, 
                    blng__Quantity__c, 
                    blng__StartDate__c,
                    blng__UnitPrice__c, 
                    blng__Subtotal__c, 
                    blng__TaxAmount__c , 
                	Estimated_Inclusive_Tax__c ,
                    blng__TotalAmount__c,
                    blng__Product__r.Description, 
                    blng__Product__r.QuantityUnitOfMeasure, 
                    Name, 
                    MSP_Client_Name__c,
                    MSP_License_Type__c, 
                    Quote_Number__c,
                	blng__OrderProduct__r.Order.End_User_Contact__c,
                	blng__OrderProduct__r.Order.End_User_Contact__r.FirstName,
                	blng__OrderProduct__r.Order.End_User_Contact__r.LastName,
                	blng__OrderProduct__r.Order.PO_Number__c                 	
                FROM blng__InvoiceLine__c 
                WHERE blng__Invoice__c =:invoiceId 
                AND (blng__UsageSummary__c != '' OR blng__Product__r.SBQQ__HasConsumptionSchedule__c = false)
            ];
			
        	Set<String> endUsers = new Set<String>();
        	Set<String> poNumbers = new Set<String>();
        	endUserContact = '';
        	poNumber = '';
        	for(blng__InvoiceLine__c invLine: invoiceLines){
                if(String.isNotBlank(invLine.blng__OrderProduct__r.Order.End_User_Contact__c) && 
                   !endUsers.contains(invLine.blng__OrderProduct__r.Order.End_User_Contact__c)){
                       endUsers.add(invLine.blng__OrderProduct__r.Order.End_User_Contact__c);
                       if(String.isNotBlank(invLine.blng__OrderProduct__r.Order.End_User_Contact__r.FirstName) || 
                         String.isNotBlank(invLine.blng__OrderProduct__r.Order.End_User_Contact__r.LastName)){
                             if(String.isNotBlank(endUserContact)){
                                 endUserContact += ', ';
                             }
                             endUserContact += (invLine.blng__OrderProduct__r.Order.End_User_Contact__r.FirstName+' '+
                                                invLine.blng__OrderProduct__r.Order.End_User_Contact__r.LastName);
                       }
                   }
               	if(String.isNotBlank(invLine.blng__OrderProduct__r.Order.PO_Number__c) && 
                   !poNumbers.contains(invLine.blng__OrderProduct__r.Order.PO_Number__c)){
                       poNumbers.add(invLine.blng__OrderProduct__r.Order.PO_Number__c);
                       if(String.isNotBlank(poNumber)){
                           poNumber += ', ';
                       }
                       poNumber += invLine.blng__OrderProduct__r.Order.PO_Number__c;
                   }
            }

            Decimal totalSubtotalTemp = 0;
            Decimal totalTaxTemp = 0;
            Decimal totalEstimatedTaxTemp = 0;
            Decimal totalAmountTemp = 0;

            for(blng__InvoiceLine__c invoiceLineObj : invoiceLines){
                if(invoiceLineObj.blng__TaxAmount__c == null){
                    invoiceLineObj.blng__TaxAmount__c = 0;
                }
                if(invoiceLineObj.Estimated_Inclusive_Tax__c == null){
                    invoiceLineObj.Estimated_Inclusive_Tax__c = 0;
                }
                if(invoiceLineObj.blng__Subtotal__c == null){
                    invoiceLineObj.blng__Subtotal__c = 0;
                }
                totalSubtotalTemp = totalSubtotalTemp +  invoiceLineObj.blng__Subtotal__c;
                totalTaxTemp = totalTaxTemp +  invoiceLineObj.blng__TaxAmount__c;
                totalEstimatedTaxTemp = totalEstimatedTaxTemp +  invoiceLineObj.Estimated_Inclusive_Tax__c;
                totalAmountTemp = totalAmountTemp +  (invoiceLineObj.blng__Subtotal__c + invoiceLineObj.blng__TaxAmount__c);
            }
            totalTax = totalTaxTemp;
        	totalEstimatedTax = totalEstimatedTaxTemp;
            totalAmount = totalAmountTemp;
            totalSubtotal = totalSubtotalTemp;
        	if((totalTax == null || totalTax == 0) && (totalEstimatedTax != null && totalEstimatedTax > 0)) {
                isTaxInclusive = true;
            }else{
                isTaxInclusive = false;
            }

            invoiceOrder = 
            [
                SELECT 
                    Id,
                    SB_Order__r.Bill_To_Location__r.Street__c, 
                    SB_Order__r.Bill_To_Location__r.City__c, 
                    SB_Order__r.Bill_To_Location__r.State_Name__c, 
                    SB_Order__r.Bill_To_Location__r.Zip_Postal_Code__c, 
                    SB_Order__r.Bill_To_Location__r.Country_Name__c, 
                    SB_Order__r.Ship_To_Location__r.Street__c, 
                    SB_Order__r.Ship_To_Location__r.City__c, 
                    SB_Order__r.Ship_To_Location__r.State_Name__c, 
                    SB_Order__r.Ship_To_Location__r.Zip_Postal_Code__c, 
                    SB_Order__r.Ship_To_Location__r.Country_Name__c, 
                    SB_Order__r.PaymentTerms__c, 
                    SB_Order__r.SBQQ__PaymentTerm__c, 
                    SB_Order__r.PoNumber , 
                    SB_Order__r.PO_Number__c, 
                    SB_Order__r.CurrencyIsoCode,
                	SB_Order__r.SBQQ__Quote__r.VAT_Registration_Number__c,
                	SB_Order__r.SBQQ__Quote__r.VAT_Registration__c,
                    SB_Order__r.SBQQ__Quote__r.Quote_Source__c,//GK:CRMEHMT-569
                	Tax_Rate__c,
                	Tax_Label__c
                FROM blng__Invoice__c 
                WHERE Id =:invoiceId
            ];

    }
}