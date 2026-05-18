global class SSAccountModel {
    global String accountId {set; get;}
    global String accountName {set; get;}
    global String accountURL {set; get;}
    global String country {set; get;}
    global String region {set; get;}
    global String salesOffice {set; get;}
    global String accountSiebelRowId {set; get;}
    global String industry {set; get;}
    global SSAddressModel address {set; get;}
    global List<SSAddressModel> locations {set; get;}
    global SSAddressModel primaryBillTo {set; get;}
    global SSAddressModel primaryShipTo {set; get;}
    
    global SSAccountModel(){
        
    }
    
    global SSAccountModel(Account account){
        
        if(account != null){
            this.accountId = account.Id;
            this.accountName = account.Name;
            this.accountURL = SSUtil.getSObjectUrl(account.Id);
            //Avoiding SOQL field not queried exceptions
            Map<String, Object> m = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(account));
            if (m.containsKey('Industry__c')) {
                this.industry = (String)m.get('Industry__c');
            }
            if (m.containsKey('Siebel_Row_Id__c')) {
                this.accountSiebelRowId = (String)m.get('Siebel_Row_Id__c');
            }
            this.address = new SSAddressModel();	// <-- ldw 10/8/25 this was just creating a new address object but not setting it in the structure, leading to address failures in new lead api.
            if(String.isNotBlank(account.Country__c)){
                address.streetAddress = account.Street__c;
                address.city = account.City__c;
                address.stateProvince = account.State__r.Name;
                address.country = account.Country__r.Name;
                address.postalCode = account.Zip_Postal_Code__c;
            }
        }
    }
}