@RestResource(urlMapping='/api/v1/account/create')
global without sharing class SSAccountCreateAPI {
    @HttpPost
    global static void createAccount() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSAccountCreateAPI: createAccount: RequestBody: '+requestBody);
        SSAccountCreateAPIModels.RequestModel request = (SSAccountCreateAPIModels.RequestModel)JSON.deserialize(requestBody, SSAccountCreateAPIModels.RequestModel.class);
        SSAccountCreateAPIModels.ResponseModel response = new SSAccountCreateAPIModels.ResponseModel();
        response.status = true;
        if(String.isNotBlank(request.accountName)){
            SSAccountModel accModel = new SSAccountModel();
            accModel.accountName = request.accountName;
            accModel.industry = request.industry;
            accModel.accountSiebelRowId = request.accountSiebelRowId;
            Account account = SSCCObjectsHelper.getAccountIdCreateIfNeeded(null, accModel, false);
            System.debug('SSAccountCreateAPI: createAccount: account: '+account);
            if(account != null){
                Contact contact = null;
                if(request.suppressCreateContact == true){
                    contact = SSCCObjectsHelper.getExistingContactIdIfAny(request.contact, null);
                }else{
                    contact = SSCCObjectsHelper.getContactIdCreateIfNeeded(request.contact, null);
                }
                System.debug('SSAccountCreateAPI: createAccount: contact: '+contact);
                String shipToLocationId = '';
                Location__c location = null;
                if(request.shipTo != null){
                    shipToLocationId = SSCCObjectsHelper.getOrCreateLocationFromAddress(request.shipTo, account.Id, 'Shipping');
                    try{
                        location = [SELECT Street__c, Country__c, Country__r.Name, State__c, Zip_Postal_Code__c, City__c, State_Province__c,  Id FROM Location__c 
                                                WHERE Id = :shipToLocationId];
                    }catch(Exception e){}
                }
                System.debug('SSAccountCreateAPI: createAccount: shipToLocationId: '+shipToLocationId);
                String billToLocationId = '';
                if(request.billTo != null){
                    billToLocationId = SSCCObjectsHelper.getOrCreateLocationFromAddress(request.billTo, account.Id, 'Billing');
                    try{
                    	location = [SELECT Street__c, Country__c, Country__r.Name, State__c, Zip_Postal_Code__c, State_Province__c, City__c,  Id FROM Location__c 
                                                WHERE Id = :billToLocationId];
                        account.BillingStreet = location.Street__c;
                        account.BillingCity = location.City__c;
                        account.BillingState = location.State__c;
                        account.BillingCountry = location.Country__r.Name;
                        account.BillingPostalCode = location.Zip_Postal_Code__c;
                    }catch(Exception e){}
                }
                System.debug('SSAccountCreateAPI: createAccount: billToLocationId: '+billToLocationId);
                if(String.isNotBlank(billToLocationId)){
                    account.Primary_Bill_To_Location__c = billToLocationId;
                }
                if(String.isNotBlank(shipToLocationId)){
                    account.Primary_Ship_To_Location__c = shipToLocationId;
                }
                if(contact != null && account.blng__BillToContact__c != contact.Id){
                    account.blng__BillToContact__c = contact.Id;
                }
                if(String.isNotBlank(request.userCurrency)){
                    account.CurrencyIsoCode = request.userCurrency;
                }
                if(location != null){
                    account.Street__c = location.Street__c;
                    account.City__c = location.City__c;
                    account.State_Text__c = location.State__c;
                    account.State__c = location.State_Province__c;
                    account.Country__c = location.Country__c;
                    account.Zip_Postal_Code__c = location.Zip_Postal_Code__c;
                }
                
                String defaultNumber = '';
                if(request.shipTo != null && String.isNotBlank(request.shipTo.phoneNumber)){
                    defaultNumber = request.shipTo.phoneNumber;
                }else if(request.billTo != null && String.isNotBlank(request.billTo.phoneNumber)){
                    defaultNumber = request.billTo.phoneNumber;
                }else{
                    defaultNumber = SBSettingsHelper.fetchSBConstantValue('ACCOUNT_CREATION', 'DEFAULT_ACCOUNT_PHONE');
                }
                if(String.isBlank(defaultNumber)){
                    defaultNumber = '(949) 754-8000';
                }
                account.Phone = defaultNumber;
                
                update account;
                
                Account accNew = [SELECT Id, Primary_Bill_To_Location__c, Primary_Ship_To_Location__c, Primary_End_User_Location__c FROM Account WHERE Id = :account.Id];
                if(accNew.Primary_Bill_To_Location__c == accNew.Primary_Ship_To_Location__c && String.isNotBlank(accNew.Primary_End_User_Location__c)){
                    accNew.Primary_Bill_To_Location__c = accNew.Primary_End_User_Location__c; 
                    accNew.Primary_Ship_To_Location__c = accNew.Primary_End_User_Location__c; 
                    billToLocationId = accNew.Primary_Bill_To_Location__c;
                    shipToLocationId = accNew.Primary_Ship_To_Location__c;
                }
                if(contact !=null && contact.AccountId != account.Id){
                    contact.AccountId = account.Id;
                	update contact;
                }
                
                response.userLocale = request.userLocale;
                response.userCurrency = request.userCurrency;
                response.contact = request.contact;
                if(contact != null){
                    response.contact.contactId = contact.Id;
                	response.contact.contactUrl = SSUtil.getSObjectUrl(contact.Id);
                }
                response.billTo = request.billTo;
                response.shipTo = request.shipTo;
                if(response.shipTo != null){
                    response.shipTo.locationId = shipToLocationId;
                }
                if(response.billTo != null){
                    response.billTo.locationId = billToLocationId;
                }
                response.account = new SSAccountModel();
                response.account.accountId = account.Id;
    			response.account.accountName = account.Name;
                response.account.accountURL = SSUtil.getSObjectUrl(account.Id);
            }else{
                response.status = false;
            	response.message = 'Unable to find account';
			}
        }else{
            response.status = false;
            response.message = 'Invalid Account Name';
        }
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        res.statusCode = 200;
        res.addHeader('Content-Type', 'application/json');
    }
}