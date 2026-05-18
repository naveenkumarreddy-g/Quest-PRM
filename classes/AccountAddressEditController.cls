public without sharing class AccountAddressEditController {
    
    public Id accId {get;set;}
    public Account accList {get;set;}
    
    public String selectedBillingCountry {get;set;}
    public String selectedShippingCountry {get;set;}
    public String selectedBillingState {get;set;}
    public String selectedShippingState {get;set;}
    
    
    public AccountAddressEditController (ApexPages.StandardController controller) {
        accId = ApexPages.currentpage().getParameters().get('id');
        accList = [SELECT Name,BillingStreet,BillingCity,BillingCountry,BillingState,BillingPostalCode,ShippingStreet,ShippingCity,ShippingCountry,ShippingState,ShippingPostalCode FROM Account WHERE Id = :accId];
        if(accList != null){
            selectedBillingCountry = accList.BillingCountry ;
            selectedShippingCountry = accList.ShippingCountry;
            selectedBillingState = accList.BillingState;
            selectedShippingState = accList.ShippingState;
        }
    }
    
    public List<SelectOption> getCountries() {
        List<SelectOption> options = new List<SelectOption>(); 
        options.add(new SelectOption('-1','-None-'));
        for(Country__c country : [Select Name from Country__c order by Order_By__c]){
            options.add(new SelectOption(country.Name,country.Name));	
        }
        return options;
    }
    
    public List<SelectOption> getBillingStates () {
        System.debug(':: selectedBillingCountry::'+selectedBillingCountry);
        List<SelectOption> options = new List<SelectOption>(); 
        options.add(new SelectOption('-1','-None-'));
        if(selectedBillingCountry != null){
            String countryId='';	
            for(Country__c country : [Select id  from Country__c where name =:selectedBillingCountry order by Order_By__c]){
                countryId = country.Id;
            }
            for(State__c state : [Select Name from State__c where Country__c =:countryId  order by Order_By__c]){
                options.add(new SelectOption(state.Name,state.Name));	
            }
        }
        return options;   
    }
    
    
    public List<SelectOption> getShippingStates () {
        List<SelectOption> options = new List<SelectOption>(); 
        options.add(new SelectOption('-1','-None-'));
        if(selectedShippingCountry != null){
            String countryId='';	
            for(Country__c country : [Select id  from Country__c where name =:selectedShippingCountry order by Order_By__c]){
                countryId = country.Id;
            }
            for(State__c state : [Select Name from State__c where Country__c =:countryId  order by Order_By__c]){
                options.add(new SelectOption(state.Name,state.Name));	
            }
        }
        return options;   
    }
    
    public pageReference selectRelatedStates() {
        return  null;
    }
    
    public pageReference saveAccAddress() {
        if(selectedBillingCountry != '-1')
            accList.BillingCountry = selectedBillingCountry;
        if(selectedShippingCountry != '-1')  
            accList.ShippingCountry = selectedShippingCountry;
        if(selectedBillingState != '-1')  
            accList.BillingState = selectedBillingState;
        if(selectedShippingState != '-1' )
            accList.ShippingState =  selectedShippingState;
        update accList;
        if (accId != null || accId != '') {  
            return new PageReference('/' + accId); 
        } else { 
            return null; 
        }
    }
    
    /*public pageReference saveAndNewAccount() {
saveAccAddress();
return null;
//return  new pageReference('/001/e?retURL=/001/o');
} */ 
    
    public pageReference copyAddress() {
        accList.ShippingCity = accList.BillingCity;
        accList.ShippingStreet = accList.BillingStreet;
        accList.ShippingPostalCode = accList.BillingPostalCode;  
        selectedShippingCountry = selectedBillingCountry;
        selectedShippingState = selectedBillingState;
        return null;
    }
}