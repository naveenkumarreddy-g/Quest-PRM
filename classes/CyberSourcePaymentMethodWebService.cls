@RestResource(urlMapping = '/CyberSourcePaymentMethod/*')
global without sharing class CyberSourcePaymentMethodWebService {
    global static final String PM_GATEWAY_NAME = 'CyberSource Quest';
    global static final String PM_TYPE_CC = 'Credit Card';
    
	@HttpPatch
	global static CyberSourceWebService.TransactionResponse UpdatePaymentMethod() {
		CyberSourceWebService.TransactionResponse res = new CyberSourceWebService.TransactionResponse();
		String requestBody;
		try {
			requestBody = RestContext.request.requestBody.toString();
			PaymentMethodRequestWrapper reqWrapper = (PaymentMethodRequestWrapper) JSON.deserialize(requestBody, PaymentMethodRequestWrapper.class);
			System.debug(reqWrapper);
            PaymentMethodRequest req = reqWrapper.req;
            if (String.isBlank(req.account)) {
                res.success = 'false';
                res.message = 'accountId is required! ';
                return res;
            }
            
            
            if (String.isBlank(req.contact)) {
                res.success = 'false';
                res.message = 'contactId is required!';
                return res;
            }
           
			blng__PaymentMethod__c pmOld = getPaymentMethodById(req.paymentMethodId);
			List<blng__PaymentMethod__c> paymentMethods = new List<blng__PaymentMethod__c>();
			blng__PaymentMethod__c pm = new blng__PaymentMethod__c();
            if (null != pmOld) {
                pm.blng__Account__c = pmOld.blng__Account__c;
                pm.blng__PaymentType__c = pmOld.blng__PaymentType__c;
                pm.blng__PaymentGateway__c = pmOld.blng__PaymentGateway__c;
                pmOld.blng__Active__c = false;
                paymentMethods.add(pmOld);
            } else {
                pm.blng__Account__c = req.account;
                pm.blng__PaymentType__c = PM_TYPE_CC;
                String gatewayName = String.isNotBlank(req.paymentGatewayName) ? req.paymentGatewayName : PM_GATEWAY_NAME;
                blng__PaymentGateway__c paymentGateway = getPaymentGatewayByType(gatewayName);
                if (null != paymentGateway) {
                    pm.blng__PaymentGateway__c = paymentGateway.Id;
                }
            }
			pm.blng__Active__c = True;
			pm.Contact__c = req.contact;
            //Billing Contact Details
			pm.blng__BillingFirstName__c = req.billTo.firstName;
			pm.blng__BillingLastName__c = req.billTo.lastName;
			pm.blng__BillingEmail__c = req.billTo.email;
			pm.blng__BillingPhone__c = req.billTo.phoneNumber;
			pm.blng__BillingCity__c = req.billTo.locality;
			pm.blng__BillingStreet__c = req.billTo.address1;
			pm.blng__StreetAddress2__c = req.billTo.address2;
			pm.blng__BillingStateProvince__c = req.billTo.administrativeArea;
			pm.blng__BillingZipPostal__c = req.billTo.postalCode;
			pm.blng__BillingCountry__c = req.billTo.country;
			pm.blng__BillingCompany__c = req.billTo.company;

            //Billing Card Details
			pm.blng__Nameoncard__c = req.card.nameOnCard;
			pm.blng__CardNumber__c = req.card.cardNumber;
			pm.blng__CardType__c = req.card.type;
			pm.blng__CardExpirationMonth__c = req.card.expirationMonth;
			pm.blng__CardExpirationYear__c = req.card.expirationYear;
			pm.blng__PaymentGatewayToken__c = req.card.token;

            paymentMethods.add(pm);
			upsert paymentMethods;

			res.success = 'true';
            res.message = 'PaymentMethod Id  ' + pm.Id;
		} catch (Exception e) {
			res.success = 'false';
			res.message = 'Error encountered: ' + e.getMessage() + ' @ ' + e.getLineNumber();
		}

		return res;
	}
    
    
    global static blng__PaymentMethod__c getPaymentMethodById(String paymentMethodId) {
        blng__PaymentMethod__c paymentMethod;
        if (String.isNotBlank(paymentMethodId)) {
            List<blng__PaymentMethod__c> paymentMethods = [SELECT Id, blng__Account__c, blng__PaymentType__c, blng__PaymentGateway__c FROM blng__PaymentMethod__c WHERE Id = :paymentMethodId];
            if (!paymentMethods.isEmpty()) {
                paymentMethod = paymentMethods.get(0);
            }
        }
        return paymentMethod;        
    }
    
    global static blng__PaymentGateway__c getPaymentGatewayByType(String gatewayName) {
        blng__PaymentGateway__c paymentGateway;
        List<blng__PaymentGateway__c> paymentGateways = [SELECT Id FROM blng__PaymentGateway__c WHERE Name =: gatewayName];
        if(paymentGateways.isEmpty()){
            paymentGateways = [SELECT Id FROM blng__PaymentGateway__c WHERE blng__Default__c = true];
        }
        if (!paymentGateways.isEmpty()) {
            paymentGateway = paymentGateways.get(0);
        }
        return paymentGateway;
    }

	/*global class PaymentMethodRequest {
		global CyberSourceWebService.TransactionRequest1 req {
			get;set;
		}
	}*/
    
    global class PaymentMethodRequestWrapper {
		global PaymentMethodRequest req {
			get;set;
		}
	}
    
    global class PaymentMethodRequest {
        global Id account {
            get;set;
        }
        global Id contact {
            get;set;
        }
        global Id paymentMethodId {
            get;set;
        }
        global String paymentGatewayName {
            get;set;
        }
        global CyberSourceWebService.PaymentCard card {
            get;set;
        }
        global CyberSourceWebService.BillTo billTo {
            get;set;
        }
        global CyberSourceWebService.PaymentTransaction paymentTransaction {
            get;set;
        }
    }
}