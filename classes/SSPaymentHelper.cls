global class SSPaymentHelper {
    
    public static Map<String, String> cardTypeMap = new Map<String, String>();
    /*static {
        cardTypeMap.put('001', 'Visa');
        cardTypeMap.put('002', 'MasterCard');
        
        //cardTypeMap.put('003', 'AmericanExpress');
        cardTypeMap.put('003', 'American Express');
        
        cardTypeMap.put('004', 'Discover');
        cardTypeMap.put('005', 'DinersClub');
        cardTypeMap.put('006', 'Carte Blanche');
        
        cardTypeMap.put('007', 'JCB');
        //cardTypeMap.put('007', 'JCB1');
        
        cardTypeMap.put('014', 'EnRoute');
        cardTypeMap.put('021', 'JAL');
        
        cardTypeMap.put('024', 'maestro');
        //cardTypeMap.put('024', 'Maestro (UK Domestic)');
        
        cardTypeMap.put('027', 'NICOS house card');
        cardTypeMap.put('031', 'Delta');
        cardTypeMap.put('033', 'Visa Electron');
        cardTypeMap.put('034', 'Dankort');        
        cardTypeMap.put('036', 'Cartes Bancaires');
        cardTypeMap.put('037', 'Carta Si');
        cardTypeMap.put('039', 'Encoded account number');
        cardTypeMap.put('040', 'UATP');        
        
        cardTypeMap.put('042', 'maestro');
        //cardTypeMap.put('042', 'Maestro (International)');
        
        cardTypeMap.put('050', 'Hipercard');
        cardTypeMap.put('051', 'Aura');
        cardTypeMap.put('053', 'ORICO house card');        
        cardTypeMap.put('054', 'Elo');
        cardTypeMap.put('061', 'RuPay');
        cardTypeMap.put('062', 'China UnionPay');
    }*/
    
      /*
* @description  Method to update payment details on Order
*
* @param        orderID         Order ID to update payment details 
* @param        paymentModel    Model containing the payment Info
*
* @return       
*/ 
    global static void updatePaymentDetailsOnOrder(string orderId, SSPaymentDetailsModel paymentModel){
        
        try{
            ccrz__E_Order__c ccOrder = SSCartHelper.getCCOrderById(orderId);
            if(ccOrder != null){
                
                ccrz__E_StoredPayment__c storedPayment = new ccrz__E_StoredPayment__c();
                storedPayment.ccrz__Account__c = ccOrder.ccrz__Account__c;
                storedPayment.ccrz__AccountNumber__c = paymentModel.cardNumber;      
                storedPayment.ccrz__AccountType__c = paymentModel.paymentType; //cc or po
                storedPayment.ccrz__PaymentType__c = cardTypeMap.get(paymentModel.cardType); //vi,ma?
                storedPayment.ccrz__Storefront__c = ccOrder.ccrz__Storefront__c;
                storedPayment.ccrz__User__c = ccOrder.ccrz__User__c; 
                storedPayment.ccrz__ExpMonth__c = Decimal.valueOf(paymentModel.expirationMonth); 
                storedPayment.ccrz__ExpYear__c = Decimal.valueOf(paymentModel.expirationYear); 
                storedPayment.ccrz__SubaccountNumber__c = paymentModel.cardNumber; 
                storedPayment.ccrz__Token__c =  paymentModel.paymentId;  
                insert storedPayment;            
                
                ccrz__E_TransactionPayment__c trans = new ccrz__E_TransactionPayment__c();       
                trans.ccrz__AccountNumber__c = paymentModel.cardNumber;      
                trans.ccrz__AccountType__c = paymentModel.paymentType;    //cc or po    
                trans.ccrz__Amount__c = Decimal.valueOf(paymentModel.totalAmount);  
                trans.ccrz__RequestAmount__c = Decimal.valueOf(paymentModel.totalAmount);  
                trans.ccrz__CurrencyISOCode__c = ccOrder.ccrz__CurrencyISOCode__c;   
                trans.ccrz__Storefront__c = ccOrder.ccrz__Storefront__c;     
                trans.ccrz__ExpirationMonth__c = Decimal.valueOf(paymentModel.expirationMonth);      
                trans.ccrz__ExpirationYear__c = Decimal.valueOf(paymentModel.expirationYear); 
                trans.ccrz__PaymentType__c = cardTypeMap.get(paymentModel.cardType); //visa,master  
                trans.ccrz__SubAccountNumber__c = paymentModel.cardNumber;  //encrypted card
                trans.ccrz__Token__c = paymentModel.paymentToken; 
                trans.ccrz__TransactionCode__c = paymentModel.payerId;
                trans.ccrz__TransactionPaymentId__c = paymentModel.paymentId;
                //trans .ccrz__TransactionSubcode__c = paymentModel.;  
                trans.ccrz__Account__c = ccOrder.ccrz__Account__c;                
                trans.ccrz__Contact__c = ccOrder.ccrz__Contact__c;
                trans.ccrz__BillTo__c =  ccOrder.ccrz__Account__c;
                trans.ccrz__SoldTo__c =  ccOrder.ccrz__Account__c;
                trans.ccrz__User__c =  ccOrder.ccrz__User__c; 
                trans.ccrz__CCOrder__c = ccOrder.Id;
                trans.ccrz__StoredPayment__c = storedPayment.Id;
                
                //email
                //address -->cart contact address
                //
                insert trans;

                //Updating payment model for payment method creation
                paymentModel.accountId = ccOrder.ccrz__Account__c;
                paymentModel.city= ccOrder.ccrz__BillTo__r.ccrz__City__c;
                paymentModel.companyName= ccOrder.ccrz__Account__r.Name;
                paymentModel.country= ccOrder.ccrz__BillTo__r.ccrz__Country__c;
                paymentModel.email= ccOrder.ccrz__BillTo__r.ccrz__Email__c;
                paymentModel.phone = ccOrder.ccrz__Contact__r.Phone ;
                paymentModel.postalCode= ccOrder.ccrz__BillTo__r.ccrz__PostalCode__c;
                paymentModel.firstName= ccOrder.ccrz__BillTo__r.ccrz__FirstName__c;
                paymentModel.lastName= ccOrder.ccrz__BillTo__r.ccrz__LastName__c;
                paymentModel.street= ccOrder.ccrz__BillTo__r.ccrz__AddressFirstline__c;
                paymentModel.state= ccOrder.ccrz__BillTo__r.ccrz__State__c;
                if(String.isBlank(paymentModel.paymentGatewayName)){
                    paymentModel.paymentGatewayName = SSCartConstants.CART_PAYMENT_GATEWAY_QUEST;   
                }   

                updateBillingPaymentMethod(paymentModel);
            }
        } catch(Exception ex){
            System.debug('SSPaymentHelper:updatePaymentDetailsOnOrder'+ex.getMessage());    
        }
        
    }
    
    
    public static void updateBillingPaymentMethod(SSPaymentDetailsModel paymentModel) {
        blng__PaymentMethod__c paymentMethod = new blng__PaymentMethod__c();
        paymentMethod.blng__Account__c = paymentModel.accountId;
        paymentMethod.blng__PaymentType__c = 'Credit Card';
        String paymentGatewayName = paymentModel.paymentGatewayName;
        List<blng__PaymentGateway__c> gateways = [SELECT Id FROM blng__PaymentGateway__c WHERE Name =: paymentGatewayName];
        if(gateways.size() > 0){
            paymentMethod.blng__PaymentGateway__c = gateways.get(0).Id;
        }
        system.debug('>>>paymentModel>>>>>>>>>>>>>>>'+paymentModel);
        system.debug('>>>cardTypeMap>>>>>>>>>>>>>>>'+cardTypeMap);
        paymentMethod.blng__CardType__c = cardTypeMap.get(paymentModel.cardType);
        paymentMethod.blng__CardNumber__c = paymentModel.cardNumber;
        paymentMethod.blng__CardExpirationMonth__c = paymentModel.expirationMonth;
        paymentMethod.blng__CardExpirationYear__c = paymentModel.expirationYear;
        paymentMethod.blng__PaymentGatewayToken__c = paymentModel.paymentId;
        paymentMethod.blng__BillingCity__c = paymentModel.city;
        paymentMethod.blng__BillingCompany__c = paymentModel.companyName;
        paymentMethod.blng__BillingCountry__c = paymentModel.country;
        paymentMethod.blng__BillingEmail__c = paymentModel.email;
        paymentMethod.blng__BillingFirstName__c = paymentModel.firstName;
        paymentMethod.blng__BillingLastName__c = paymentModel.lastName;
        paymentMethod.blng__Nameoncard__c = paymentModel.cardHolderName; // Need to be set
        paymentMethod.blng__BillingPhone__c = paymentModel.phone;
        paymentMethod.blng__BillingZipPostal__c = paymentModel.postalCode;
        paymentMethod.blng__BillingStateProvince__c = paymentModel.state;
        paymentMethod.blng__BillingStreet__c = paymentModel.street;
        System.debug(' SSPaymentHelper.updateBillingPaymentMethod paymentMethod  before ' + paymentMethod);
        insert paymentMethod;
        System.debug(' SSPaymentHelper.updateBillingPaymentMethod paymentMethod ' + paymentMethod);

    }

    /*
    
    global static void updateExistingPaymentDetails(String parentOrderId, String newOrderId){
        
        ccrz__E_TransactionPayment__c existingTrans = [SELECT ccrz__AccountNumber__c,ccrz__AccountType__c,ccrz__Amount__c,ccrz__RequestAmount__c, ccrz__CurrencyISOCode__c,
                                                       ccrz__Storefront__c,ccrz__ExpirationMonth__c,ccrz__ExpirationYear__c,ccrz__PaymentType__c,ccrz__SubAccountNumber__c,ccrz__Token__c,
                                                       ccrz__TransactionCode__c,ccrz__TransactionPaymentId__c,ccrz__Account__c,ccrz__Contact__c,ccrz__BillTo__c,ccrz__SoldTo__c,
                                                       ccrz__User__c,ccrz__CCOrder__c,ccrz__StoredPayment__c FROM ccrz__E_TransactionPayment__c WHERE ccrz__CCOrder__c =:parentOrderId];
        if(existingTrans != null){                                          
            ccrz__E_TransactionPayment__c trans = new ccrz__E_TransactionPayment__c();
            trans.ccrz__AccountNumber__c = existingTrans.ccrz__AccountNumber__c;      
            trans.ccrz__AccountType__c = existingTrans.ccrz__AccountType__c;    //cc or po    
            trans.ccrz__Amount__c = existingTrans.ccrz__Amount__c;  
            trans.ccrz__RequestAmount__c = existingTrans.ccrz__RequestAmount__c;  
            trans.ccrz__CurrencyISOCode__c = existingTrans.ccrz__CurrencyISOCode__c;   
            //trans .ccrz__TransactionTS__c = System.Now();  is transaction timestamp sent as part of request??
            trans.ccrz__Storefront__c = existingTrans.ccrz__Storefront__c;     
            trans.ccrz__ExpirationMonth__c = existingTrans.ccrz__ExpirationMonth__c;      
            trans.ccrz__ExpirationYear__c = existingTrans.ccrz__ExpirationMonth__c; 
            trans.ccrz__PaymentType__c = existingTrans.ccrz__PaymentType__c; //visa,master?   
            trans.ccrz__SubAccountNumber__c = existingTrans.ccrz__SubAccountNumber__c;  //encrypted card
            trans.ccrz__Token__c = existingTrans.ccrz__Token__c; 
            trans.ccrz__TransactionCode__c = existingTrans.ccrz__TransactionCode__c;
            trans.ccrz__TransactionPaymentId__c = existingTrans.ccrz__TransactionPaymentId__c;
            //trans .ccrz__TransactionSubcode__c = paymentModel.;  
            trans.ccrz__Account__c = existingTrans.ccrz__Account__c;                
            trans.ccrz__Contact__c = existingTrans.ccrz__Contact__c;
            trans.ccrz__BillTo__c =  existingTrans.ccrz__Account__c;
            trans.ccrz__SoldTo__c =  existingTrans.ccrz__Account__c;
            trans.ccrz__User__c =  existingTrans.ccrz__User__c; 
            trans.ccrz__CCOrder__c = newOrderId;
            trans.ccrz__StoredPayment__c = existingTrans.ccrz__StoredPayment__c;
            insert trans; 
        }
    }*/
    
}