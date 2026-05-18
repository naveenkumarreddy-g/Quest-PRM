global class SBQuotePaymentScheduleController {
    
    global final String BILLING_FREQUENCY_ANNUAL = 'Annual';
    global final String BILLING_FREQUENCY_SEMI_ANNUAL = 'Semiannual';
    global final String BILLING_FREQUENCY_QUARTERLY = 'Quarterly';
    global final String BILLING_FREQUENCY_MONTHLY = 'Monthly';
    global final String BILLING_FREQUENCY_UPFRONT = 'Upfront/One-Time';
    
    global final String BILLING_CHARGETYPE_ONETIME = 'One-Time';
    global final String BILLING_CHARGETYPE_RECURRING = 'Recurring';
    global final String BILLING_CHARGETYPE_USAGE = 'Usage';
    
    global final String BILLING_TYPE_ADVANCE = 'Advance';
    global final String BILLING_TYPE_ARREARS = 'Arrears';

    global final String SUBSCRIPTION_TYPE_RENEWABLE = 'Renewable';
    global final String SUBSCRIPTION_TYPE_ONETIME = 'One-Time';
    global final String SUBSCRIPTION_TYPE_RENEWABLEEVERGREEN = 'Renewable/Evergreen';
    global final String SUBSCRIPTION_TYPE_EVERGREEN = 'Evergreen';
    
    global final String ORDER_FULFILLMENT_TYPE_SAAS = 'SAAS Only';
    global final String ORDER_FULFILLMENT_TYPE_SUBSCRIPTION = 'Subscription Only';
	global final String ORDER_FULFILLMENT_TYPE_HYBRID = 'SHO';
        

    global List<SBQuotePaymentSchedule> quotePaymentScheduleList {get; set;}
    global String quoteId {get; set;}
    global SBQQ__Quote__c quote {get; set;}
    
    global List<SBQQ__QuoteLine__c> quoteLineList {get; set;}
    global List<SBQQ__QuoteLine__c> usageSKUList {get; set;}
    global List<SBQQ__QuoteLine__c> oneTimeSKUList {get; set;}
    global List<SBQQ__QuoteLine__c> subscriptionSKUList {get; set;}
    global Boolean showPaymentSchedules {get; set;}
    
    
    global String usageSKUMessage {get; set;}
    
    //payments
    global Double initialPaymentTotal {get; set;}
    
    global Map<Date, Double> paymentScheduleAmountMap {get; set;}
        
    global SBQuotePaymentScheduleController() {
    }
    
    global String validateQuote() {
        String msg = '';
        try {
            quoteId = (Id)ApexPages.currentPage().getParameters().get('qid');
            System.debug('SBQuotePaymentScheduleController: validateQuote: quoteId ' + quoteId);            
        }
        catch (Exception ex) {
            msg = 'Invalid Quote Id passed';
        }
        
        if ((String.isBlank(quoteId)) && (String.isBlank(msg)))
            msg = 'Invalid Quote Id';
        else {
            try {
	            getQuoteLines(quoteId);
    	        if ((quoteLineList == null) || (quoteLineList.size() == 0)) {
	            	msg = 'No Quote Lines found for Quote with Id ' + quoteId;
	            }
                else {
	                getQuote(quoteId);
                    String orderType = quote.Order_Fulfillment_Type__c;
                    if ((orderType == null) || (
                        (!orderType.equals(ORDER_FULFILLMENT_TYPE_SAAS)) 
                        && (!orderType.equals(ORDER_FULFILLMENT_TYPE_SUBSCRIPTION)) 
                        && (!orderType.equals(ORDER_FULFILLMENT_TYPE_HYBRID)) 
                    )) {
                        msg = 'Payment Schedule cannot be generated for this Order Type';
                    }
                }
            } catch (Exception ex) {
                System.debug('SBQuotePaymentScheduleController: validateQuote ' + ex.getMessage());
                msg = 'Unable to fetch Payment schedule for the given Quote ' + quoteId;
            }
        }

       	System.debug('SBQuotePaymentScheduleController: validateQuote: msg ' + msg);            
        if (!String.isBlank(msg)) {
        	ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, msg));
        	System.debug('SBQuotePaymentScheduleController: validateQuote: error set ' + msg);            
        }
		return msg;        
    }
    
    global void getQuoteLines(String sQuoteId) {
        quoteLineList = [SELECT Id, Name, SBQQ__ProductCode__c, SBQQ__Quantity__c, Quote_Line_Type__c, 
                                 SBQQ__EffectiveStartDate__c, SBQQ__EffectiveEndDate__c, SBQQ__BillingFrequency__c, 
                                 SBQQ__NetTotal__c, TotalAmount__c, SBQQ__ChargeType__c, SBQQ__BillingType__c, 
                         		 SBQQ__Bundle__c, SBQQ__Bundled__c, SBQQ__SubscriptionType__c, 
                         		 SBQQ__HasConsumptionSchedule__c 
                                 FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c =: sQuoteId 
                         	/*	 AND (TotalAmount__c > 0 OR SBQQ__NetTotal__c > 0) */ ];
    }
    
    global void getQuote(String sQuoteId) {
        quote = [SELECT Id, Name, Order_Fulfillment_Type__c, SBQQ__StartDate__c, CurrencyIsoCode  
                 FROM SBQQ__Quote__c WHERE Id =: sQuoteId];
    }
    
    global Boolean isUsageChargeSKU(SBQQ__QuoteLine__c ql) {
        if ((ql.SBQQ__HasConsumptionSchedule__c == true) || 
            (ql.SBQQ__ChargeType__c.equalsIgnoreCase(BILLING_CHARGETYPE_USAGE)))
            return true;
        
        return false;
    }

    global Boolean isSubscriptionChargeSKU(SBQQ__QuoteLine__c ql) {
        if (ql.SBQQ__ChargeType__c.equalsIgnoreCase(BILLING_CHARGETYPE_RECURRING))
            return true;
        
        return false;
    }

    global Boolean isOneTimeChargeSKU(SBQQ__QuoteLine__c ql) {
        if ((ql.SBQQ__ChargeType__c == null) || 
            (ql.SBQQ__ChargeType__c.equalsIgnoreCase(BILLING_CHARGETYPE_ONETIME)))
            return true;
        
        return false;
    }

    global PageReference loadPaymentSchedule() {
       	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: start input validation ');            
        String msg = validateQuote();
        if (String.isNotBlank(msg))
            return null;
        
       	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: processing started ' + msg);            
        paymentScheduleAmountMap = new Map<Date, Double>();
        quotePaymentScheduleList = new List<SBQuotePaymentSchedule>();
    
     	usageSKUList = new List<SBQQ__QuoteLine__c>();
        oneTimeSKUList = new List<SBQQ__QuoteLine__c>();
        subscriptionSKUList = new List<SBQQ__QuoteLine__c>();
        initialPaymentTotal = 0;
		usageSKUMessage = '';        
        
        for (SBQQ__QuoteLine__c ql : quoteLineList) {
            if (isOneTimeChargeSKU(ql)) {
		       	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: quote line ' + ql.Name + ' One-Time SKU');            
                oneTimeSKUList.add(ql);
                initialPaymentTotal += ((ql.TotalAmount__c != null && 
                               (ql.SBQQ__NetTotal__c == null || ql.TotalAmount__c > ql.SBQQ__NetTotal__c)
                              ) ? ql.TotalAmount__c : ql.SBQQ__NetTotal__c);
            }
            else if (isUsageChargeSKU(ql)) {
               	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: quote line ' + ql.Name + ' Usage SKU');            
                usageSKUList.add(ql);
                usageSKUMessage += '\'' + ql.SBQQ__ProductCode__c + '\',';
            }
            else if (isSubscriptionChargeSKU(ql)) {
               	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: quote line ' + ql.Name + ' Subscription SKU');            
                subscriptionSKUList.add(ql);
                getQuoteLinePayments(ql);
            }
        }
        if (initialPaymentTotal > 0) {
            paymentScheduleAmountMap.put(quote.SBQQ__StartDate__c, initialPaymentTotal);
        }
        
        if (usageSKUMessage.length() > 0)
            usageSKUMessage = usageSKUMessage.substring(0, usageSKUMessage.length() - 2) + ' will be billed on a monthly basis based on Usage';
            
       	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: initialPaymentTotal ' + initialPaymentTotal);            
       	System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: paymentScheduleAmountMap ' + paymentScheduleAmountMap);            

        for (Date paymentDate : paymentScheduleAmountMap.keySet()){
            Double paymentAmount = (Double)paymentScheduleAmountMap.get(paymentDate);
           	SBQuotePaymentSchedule ps = new SBQuotePaymentSchedule(paymentDate, paymentAmount, quote.CurrencyIsoCode);
            quotePaymentScheduleList.add(ps);
			System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: paymentDate ' + paymentDate + ' - '+  paymentAmount);            
		}
        if (quotePaymentScheduleList.size() > 0) {
            quotePaymentScheduleList.sort();
            showPaymentSchedules = true;
        }
		
        System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: ***********');            
        for (SBQuotePaymentSchedule ps: quotePaymentScheduleList) {
			System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: paymentDate ' + ps.paymentDate + ' - '+  ps.paymentAmount);            
        }
        System.debug('SBQuotePaymentScheduleController: loadPaymentSchedule: ***********');            
        return null;
    }
    
    global void getQuoteLinePayments(SBQQ__QuoteLine__c ql) {
       	System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: enter ');            
        Decimal monthDiff = Math.abs(ql.SBQQ__EffectiveStartDate__c.monthsBetween(ql.SBQQ__EffectiveEndDate__c));
        Date lastMonthBillingForMonthCheck = ql.SBQQ__EffectiveStartDate__c.addMonths(Integer.valueOf(monthDiff.round(System.RoundingMode.FLOOR)));
        if(Math.abs(lastMonthBillingForMonthCheck.daysBetween(ql.SBQQ__EffectiveEndDate__c)) > 3){
            if (ql.SBQQ__EffectiveEndDate__c.day() > ql.SBQQ__EffectiveStartDate__c.day()){
                //Means it's a date in same month so we need to add the difference days
                monthDiff += (Double.valueOf((ql.SBQQ__EffectiveEndDate__c.day() - ql.SBQQ__EffectiveStartDate__c.day())*12)/365);
            }else{
                //Means it's a date in next month so we need to substract one month add the difference days
                monthDiff -= 1;
                Integer integerMonthDiff = Integer.valueOf(monthDiff.round(System.RoundingMode.FLOOR));
                Date lastMonthBilling = ql.SBQQ__EffectiveStartDate__c.addMonths(integerMonthDiff);
                Integer daysToAdd = (lastMonthBilling.daysBetween(ql.SBQQ__EffectiveEndDate__c))+1;
                monthDiff += (Double.valueOf(daysToAdd * 12)/365);
            }
        }
        
        
       	System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: monthDiff ' + monthDiff + ' for quote line ' + ql.Name); 
        Decimal totalAmount = (ql.TotalAmount__c != null && 
                               (ql.SBQQ__NetTotal__c == null || ql.TotalAmount__c > ql.SBQQ__NetTotal__c)
                              ) ? ql.TotalAmount__c : ql.SBQQ__NetTotal__c;
        Double monthlyPrice = 0;
        monthlyPrice = totalAmount / monthDiff;
       	System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: monthlyPrice ' + monthlyPrice);            

        Map<String, Map<String, Object>> paymentMap = new Map<String, Map<String, Object>>();
		List<Map<String, Object>> qlPaymentSchedule = new List<Map<String, Object>>();
        if (ql.SBQQ__BillingFrequency__c.equalsIgnoreCase(BILLING_FREQUENCY_ANNUAL))   {
            if (monthDiff <= 12) {
            	initialPaymentTotal += totalAmount;
            } else {
                Double initialPaymentTotalLocal = monthlyPrice * 12;
                initialPaymentTotal += initialPaymentTotalLocal;
				getPaymentScheduleForQuoteLine(monthDiff, monthlyPrice, 12, ql.SBQQ__EffectiveStartDate__c,
                                              ql.SBQQ__EffectiveEndDate__c, totalAmount - initialPaymentTotalLocal);                
            }
        }      
        else if (ql.SBQQ__BillingFrequency__c.equalsIgnoreCase(BILLING_FREQUENCY_SEMI_ANNUAL))   {
            if (monthDiff <= 6) {
                initialPaymentTotal += totalAmount;
            } else {
                Double initialPaymentTotalLocal = monthlyPrice * 6;
                initialPaymentTotal += initialPaymentTotalLocal;
				getPaymentScheduleForQuoteLine(monthDiff, monthlyPrice, 6, ql.SBQQ__EffectiveStartDate__c,
                                              ql.SBQQ__EffectiveEndDate__c, totalAmount - initialPaymentTotalLocal);                
            }
        }      
        else if (ql.SBQQ__BillingFrequency__c.equalsIgnoreCase(BILLING_FREQUENCY_QUARTERLY))   {
            if (monthDiff <= 3) {
                initialPaymentTotal += totalAmount;
            } else {
                Double initialPaymentTotalLocal = monthlyPrice * 3;
                initialPaymentTotal += initialPaymentTotalLocal;
                getPaymentScheduleForQuoteLine(monthDiff, monthlyPrice, 3, ql.SBQQ__EffectiveStartDate__c,
                                              ql.SBQQ__EffectiveEndDate__c, totalAmount - initialPaymentTotalLocal);                
            }
        }      
        else if (ql.SBQQ__BillingFrequency__c.equalsIgnoreCase(BILLING_FREQUENCY_MONTHLY))   {
            if (monthDiff <= 1) {
                initialPaymentTotal += totalAmount;
            } else {
                Double initialPaymentTotalLocal = monthlyPrice * 1;
                initialPaymentTotal += initialPaymentTotalLocal;
                getPaymentScheduleForQuoteLine(monthDiff, monthlyPrice, 1, ql.SBQQ__EffectiveStartDate__c,
                                              ql.SBQQ__EffectiveEndDate__c, totalAmount - initialPaymentTotalLocal);                
            }
        }  
        else 
            initialPaymentTotal += totalAmount;
        
       	System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: quote line processed ' + ql.Name);            
    }
    
    global void getPaymentScheduleForQuoteLine(Decimal monthDiff, Double monthlyPrice, Integer billingFrequency, 
                                               Date qlStartDate, Date qlEndDate, Decimal pendingAmount) {
        Decimal payments = 0;
        payments = monthDiff/billingFrequency;                
        Integer qlPaymentCount = Integer.valueOf(payments.round(System.RoundingMode.CEILING));
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + monthDiff); 
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + monthlyPrice); 
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + billingFrequency); 
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + pendingAmount); 
        
        for (Integer i=1;i<=qlPaymentCount;i++) {
        	Map<String, Object> pmDetail = new Map<String, Object>();
            Integer paymentMonth = (i*billingFrequency);
            Date nextBillingDate = qlStartDate.addMonths(paymentMonth);
            if(nextBillingDate <= qlEndDate){
                date nextNextBillingDate = qlStartDate.addMonths(((i+1)*billingFrequency));
                Double paymentAmount = 0;
                if(nextNextBillingDate > qlEndDate){
                    paymentAmount = pendingAmount;
                }else if ((monthDiff - (i*billingFrequency)) > billingFrequency){
                    paymentAmount = monthlyPrice * billingFrequency;
                }else{
                    paymentAmount = monthlyPrice * (monthDiff - (i*billingFrequency));
                }
                pendingAmount -= paymentAmount;
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + paymentScheduleAmountMap); 
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + nextBillingDate); 
       			System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + paymentScheduleAmountMap.containsKey(nextBillingDate)); 
                if (paymentScheduleAmountMap.containsKey(nextBillingDate)) {
                    Double currentPaymentAmount = (Double)paymentScheduleAmountMap.get(nextBillingDate);
                    System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + currentPaymentAmount); 
                    System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + paymentAmount); 
                    paymentAmount = currentPaymentAmount + paymentAmount;
                    System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule1 ' + paymentAmount); 
                }
                paymentScheduleAmountMap.put(nextBillingDate, paymentAmount);
            }
      	}
       	System.debug('SBQuotePaymentScheduleController: getQuoteLinePayments: payment schedule ' + paymentScheduleAmountMap);            
    }
    
    global class SBQuotePaymentSchedule implements Comparable {
        global Date paymentDate {get; set;}
        global Decimal paymentAmount {get; set;}
        global String paymentCurrency {get; set;}
        global Boolean showDecimals {get; set;}
        global SBQuotePaymentSchedule(Date paymentDate, Decimal paymentAmount, String paymentCurrency) {
            this.paymentDate = paymentDate;
            this.paymentAmount = paymentAmount;
            this.paymentCurrency = paymentCurrency;
            this.showDecimals = true;
            if (String.isNotBlank(paymentCurrency) && (paymentCurrency == 'JPY' || paymentCurrency == 'KRW')) {
                this.showDecimals = false;
            }
        }
		
        global Integer compareTo(Object cTo) {
	        SBQuotePaymentSchedule compareToPS = (SBQuotePaymentSchedule)cTo;

	        // The return value of 0 indicates that both elements are equal.
    	    Integer returnValue = 0;
        	if (paymentDate > compareToPS.paymentDate) {
            	// Set return value to a positive value.
            	returnValue = 1;
        	} else if (paymentDate < compareToPS.paymentDate) {
            	// Set return value to a negative value.
            	returnValue = -1;
        	}

        	return returnValue;       
    	}        
    }
}