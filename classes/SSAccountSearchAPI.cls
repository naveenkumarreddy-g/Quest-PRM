@RestResource(urlMapping='/api/v1/account/search')
global without sharing class SSAccountSearchAPI {
    
    global class SSAccountSearchAPIResponse extends SSBaseModel{
        global List<SSAccountModel> accounts {set; get;}
    }
    
	@HttpGet
    global static void searchAccount() {
        RestResponse res = RestContext.response;
        if (res == null)
            res = new RestResponse();
        RestRequest req = RestContext.request;
        String requestBody = RestContext.request.requestBody.toString();
        System.debug('SSAccountSearchAPI: searchAccount: RequestBody: '+requestBody);
        String accountId = req.params.get('accountId');
        System.debug('SSAccountSearchAPI: searchAccount: accountId: '+accountId);
        String filter = req.params.get('filter');
        System.debug('SSAccountSearchAPI: searchAccount: filter: '+filter);
        SSAccountSearchAPIResponse response = new SSAccountSearchAPIResponse();
        response.accounts = new List<SSAccountModel>();
        response.status = true;
        if(String.isNotBlank(accountId) || String.isNotBlank(filter)){
            List<Account> accounts;
            if(String.isNotBlank(accountId)){
                accounts = [SELECT Id, Name, Primary_Bill_To_Location__c, Primary_Ship_To_Location__c,
                            Street__c, City__c, State__r.Name, Country__r.Name, Country__c, Zip_Postal_Code__c FROM Account WHERE Id =: accountId];
            }else if(String.isNotBlank(filter)){
                String searchFilter = '%'+filter+'%';
                accounts = [SELECT Id, Name, Primary_Bill_To_Location__c, Primary_Ship_To_Location__c,
                            Street__c, City__c, State__r.Name, Country__r.Name, Country__c, Zip_Postal_Code__c FROM Account WHERE Name LIKE :searchFilter];
            }
            Set<String> accountIds = new Set<String>();
            for(Account account: accounts){
                accountIds.add(account.Id);
            }
            List<Location__c> locations = [SELECT Id, Name, Account__c, Street__c, City__c, State__c, Country__c, Zip_Postal_Code__c FROM Location__c WHERE Account__c IN :accountIds];
			Map<String, List<Location__c>> accountToLocations = new Map<String, List<Location__c>>();
            for(Location__c location: locations){
                if(!accountToLocations.containsKey(location.Account__c)){
                    accountToLocations.put(location.Account__c, new List<Location__c>());
                }
                accountToLocations.get(location.Account__c).add(location);
            }
			for(Account account: accounts){
                SSAccountModel acc = new SSAccountModel(account);
                acc.locations = new List<SSAddressModel>();
                List<Location__c> locationsLocal = accountToLocations.get(account.Id);
                if(locationsLocal != null){
                    for(Location__c location: locationsLocal){
                        SSAddressModel addr = locationToModel(location);
                        acc.locations.add(addr);
                        if(location.Id == account.Primary_Bill_To_Location__c){
                            acc.primaryBillTo = addr;
                        }
                        if(location.Id == account.Primary_Ship_To_Location__c){
                            acc.primaryShipTo = addr;
                        }
                    }
                }
                response.accounts.add(acc);
            }           
        }else{
            response.message = 'No Account Id or Search Filter Found';
            response.status = false;
        }
        res.responseBody = Blob.valueOf(JSON.serialize(response, true));
        res.statusCode = 200;
        res.addHeader('Content-Type', 'application/json');
    }
    
    global static SSAddressModel locationToModel(Location__c location){
        SSAddressModel address = new SSAddressModel();
        address.locationId = location.Id;
        address.city = location.City__c;
        address.streetAddress = location.Street__c;
        address.stateProvince = location.State__c;
        address.country = location.Country__c;
        address.postalCode = location.Zip_Postal_Code__c;
        address.name = location.Name;
        return address;
    }
}