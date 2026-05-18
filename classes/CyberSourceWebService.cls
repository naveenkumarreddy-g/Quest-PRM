@RestResource(urlMapping = '/CyberSourceWebService/*')
global without sharing class CyberSourceWebService {
    @HttpPost
    global static TransactionResponse InsertTransaction() {
        Savepoint sp = Database.setSavepoint();

        TransactionResponse res = new TransactionResponse();
        try {

            String requestBody = RestContext.request.requestBody.toString();
            //System.debug('CyberSourceWebService:requestBody ....... ' + requestBody);
            TransactionRequest reqreq = (TransactionRequest) JSON.deserialize(requestBody, TransactionRequest.class);
            TransactionRequest1 req = reqreq.req;
            //System.debug('CyberSourceWebService: requestBody ' + req);

            Id accountId;
            if (req.account == null) {
                for (blng__Invoice__c inv :
                [select Id, blng__Account__c from blng__Invoice__c where id = :req.invoice]) {
                    accountId = inv.blng__Account__c;
                }
            } else {
                accountId = req.account;
            }

            blng__PaymentTransaction__c pt = new blng__PaymentTransaction__c();

            blng__PaymentGateway__c pg =
            [
                    select Id
                    from blng__PaymentGateway__c
                    where blng__GatewayType__c = 'CyberSource'
            and blng__Default__c = True
            ][0];

            Id paymentMethodId;
            if (null != req.paymentMethod && req.paymentMethod.paymentMethodId != null) {
                paymentMethodId = req.paymentMethod.paymentMethodId;
            } else {
                blng__PaymentMethod__c pm = new blng__PaymentMethod__c();
                pm.blng__Account__c = accountId;
                pm.blng__PaymentType__c = 'Credit Card';
                pm.blng__PaymentGateway__c = pg.Id;
                pm.blng__Active__c = True;

                pm.blng__BillingFirstName__c = req.paymentMethod.billTo.firstName;
                pm.blng__BillingLastName__c = req.paymentMethod.billTo.lastName;
                pm.blng__BillingEmail__c = req.paymentMethod.billTo.email;
                pm.blng__BillingPhone__c = req.paymentMethod.billTo.phoneNumber;

                pm.blng__Nameoncard__c = req.paymentMethod.card.nameOnCard;
                pm.blng__CardNumber__c = req.paymentMethod.card.cardNumber;
                pm.blng__CardType__c = req.paymentMethod.card.type;
                pm.blng__CardExpirationMonth__c = req.paymentMethod.card.expirationMonth;
                pm.blng__CardExpirationYear__c = req.paymentMethod.card.expirationYear;
                pm.blng__PaymentGatewayToken__c = req.paymentMethod.card.token;

                pm.blng__BillingCity__c = req.paymentMethod.billTo.locality;
                pm.blng__BillingStreet__c = req.paymentMethod.billTo.address1;
                pm.blng__StreetAddress2__c = req.paymentMethod.billTo.address2;
                pm.blng__BillingStateProvince__c = req.paymentMethod.billTo.administrativeArea;
                pm.blng__BillingZipPostal__c = req.paymentMethod.billTo.postalCode;
                pm.blng__BillingCountry__c = req.paymentMethod.billTo.country;
                pm.blng__BillingCompany__c = req.paymentMethod.billTo.company;

                insert pm;
                paymentMethodId = pm.Id;
            }

            pt.blng__Account__c = accountId;
            pt.blng__RequestInvoice__c = req.invoice;
            pt.blng__PaymentGateway__c = pg.Id;
            pt.blng__PaymentMethod__c = paymentMethodId;
            pt.blng__GatewayDate__c = req.paymentTransaction.gatewayDate;
            pt.blng__Amount__c = req.paymentTransaction.amount;
            pt.blng__Type__c = 'Charge';
            pt.blng__Status__c = 'Processed';
            pt.blng__GatewayStatus__c =  req.paymentTransaction.responseStatus == 'ACCEPT' ? 'Success' : 'Decline';
            pt.blng__Response__c = req.paymentTransaction.gatewayResponse;
            pt.blng__ResponseCode__c = req.paymentTransaction.responseCode;
            pt.blng__ResponseStatus__c = req.paymentTransaction.responseStatus;
            pt.blng__ResponseMessage__c = req.paymentTransaction.responseMessage;
            pt.blng__GatewayID__c = req.paymentTransaction.gatewayId;

            insert pt;

            blng__Payment__c p = new blng__Payment__c();

            p.blng__Account__c = accountId;
            p.blng__PaymentDate__c = Date.today();
            p.blng__Status__c = 'Posted';
            p.blng__PaymentType__c = 'Credit Card';
            p.blng__Amount__c = req.paymentTransaction.amount;
            p.blng__Transaction__c = pt.Id;
            p.blng__Invoice__c = req.invoice;

            insert p;

/*      blng__PaymentAllocationInvoice__c pa = new blng__PaymentAllocationInvoice__c();
        pa.blng__Amount__c = req.paymentTransaction.amount;
        pa.blng__Payment__c = p.Id;
        pa.blng__Invoice__c = req.invoice;

        insert pa;*/

            Double remainder = req.paymentTransaction.amount;
            List<blng__InvoiceLine__c> lines =
            [select Id, blng__Balance__c from blng__InvoiceLine__c where blng__Invoice__c = :req.invoice];

            List<blng__PaymentAllocationInvoiceLine__c> paymentAllocations =
                    new List<blng__PaymentAllocationInvoiceLine__c>();
            for (blng__InvoiceLine__c l : lines) {
                Double allocationSum = l.blng__Balance__c > remainder ? remainder : l.blng__Balance__c;

                blng__PaymentAllocationInvoiceLine__c pa = new blng__PaymentAllocationInvoiceLine__c();
                pa.blng__Amount__c = allocationSum;
                pa.blng__Payment__c = p.Id;
                pa.blng__InvoiceLine__c = l.Id;
                pa.blng__Type__c = 'Allocation';
                paymentAllocations.add(pa);

                remainder = remainder - allocationSum;
                if (remainder == 0) {
                    break;
                }
            }

            insert paymentAllocations;

            res.success = 'true';
        } catch (Exception e) {
            res.success = 'false';
            res.message = 'Error encountered: ' + e.getMessage() + ' @ ' + e.getLineNumber();

            Database.rollback(sp);
        }

        return res;
    }

    global class TransactionResponse {
        global String success {
            get;set;
        }
        global String message {
            get;set;
        }
    }

    global class TransactionRequest {
        global TransactionRequest1 req {
            get;set;
        }
    }

    global class TransactionRequest1 {
        global Id invoice {
            get;set;
        }
        global Id account {
            get;set;
        }
        global Id contact {
            get;set;
        }
        global PaymentMethod paymentMethod {
            get;set;
        }
        global PaymentTransaction paymentTransaction {
            get;set;
        }
    }

    global class PaymentMethod {
        global Id paymentMethodId {
            get;set;
        }
        global PaymentCard card {
            get;set;
        }
        global BillTo billTo {
            get;set;
        }
    }

    global class PaymentTransaction {
        global Double amount {
            get;set;
        }
        global Datetime gatewayDate {
            get;set;
        }
        global String gatewayStatus {
            //Success Decline
            get;set;
        }
        global String gatewayResponse {
            get;set;
        }
        global String responseCode {
            get;set;
        }
        global String responseStatus{
            get;set;
        }
        global String responseMessage{
            get;set;
        }
        global String gatewayId{
            get;set;
        }
    }

    global class PaymentCard{
        global String cardNumber {
            get;set;
        }
        global String expirationMonth {
            get;set;
        }
        global String expirationYear {
            get;set;
        }
        global String nameOnCard {
            get;set;
        }
        global String type {
            get;set;
        }
        global String token {
            get;set;
        }
    }

    global class BillTo{
        global String firstName {
            get;set;
        }
        global String lastName {
            get;set;
        }
        global String company {
            get;set;
        }
        global String address1 {
            get;set;
        }
        global String address2 {
            get;set;
        }
        global String locality {
            get;set;
        }
        global String administrativeArea {
            get;set;
        }
        global String postalCode {
            get;set;
        }
        global String country {
            get;set;
        }
        global String email {
            get;set;
        }
        global String phoneNumber {
            get;set;
        }
    }

}