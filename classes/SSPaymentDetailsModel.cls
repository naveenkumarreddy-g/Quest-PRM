global class SSPaymentDetailsModel {
    
    global SSPaymentDetailsModel() {
    }
    
    @AuraEnabled
    global String paymentType {get; set;}
    @AuraEnabled
    global String paymentId {get; set;}
    @AuraEnabled
    global String paymentToken {get; set;}
    @AuraEnabled
    global String payerId {get; set;}
    @AuraEnabled
    global String cardType {get; set;}
    @AuraEnabled
    global String cardNumber {get; set;}
    @AuraEnabled
    global String expirationMonth {get; set;}
    @AuraEnabled
    global String expirationYear {get; set;}
    @AuraEnabled
    global String securityCode {get; set;}
    @AuraEnabled
    global String cardHolderName {get; set;}
    @AuraEnabled
    global String street {get; set;}
    @AuraEnabled
    global String city {get; set;}
    @AuraEnabled
    global String state {get; set;}
    @AuraEnabled
    global String country {get; set;}
    @AuraEnabled
    global String email {get; set;}
    @AuraEnabled
    global String phone {get; set;}
    @AuraEnabled
    global String postalCode {get;set;}

    
    
    //changes added for cyber source validation
    //@AuraEnabled
    global String firstName {get; set;}
    @AuraEnabled
    global String lastName {get; set;}
    @AuraEnabled
    global String streetAddress {get;set;}
    @AuraEnabled
    global Double totalAmount {get;set;}
    //

    //Added to support payment method creation
    @AuraEnabled
    global String companyName {get;set;}

    @AuraEnabled
    global String paymentGatewayName {get;set;}
    
    @AuraEnabled
    global Boolean defaultCard;
    @AuraEnabled
    global String recordId;
    @AuraEnabled
    global String region = 'INT';
    @AuraEnabled
    global String accountId {get;set;}

}