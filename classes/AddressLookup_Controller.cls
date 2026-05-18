Public Class AddressLookup_Controller{
   public Account acc{get;set;}
   Public String selecadd{get;set;}
   public map<id,Account>AddresResult{get;set;}
   public Id forAddId{get;set;}
   public Lead ld{get;set;}
   public List<Lead>DellAddress=new List<Lead>();
   public string fromDell{get;set;}
   public boolean dis{get;set;}
   
  public AddressLookup_Controller(){
   DellAddress=[select id,Street,city,state,country,postalcode,Partner_Account__c from lead where id=:ApexPages.currentPage().getParameters().get('id') limit 1];
   fromDell=DellAddress[0].street+',\n'+DellAddress[0].city+' '+DellAddress[0].Country+''+DellAddress[0].PostalCode;
   if(ApexPages.currentPage().getParameters().get('Affitype')=='customer'){
   dis=true;
        }
   }
   
 public map<id,Account> getAddressResults(){
 
 AddresResult=new Map<Id,Account>([select id,name,status__c,street__c,city__c,Phone,site,Dell_Affinity_Id__c,country__r.Name,state__r.name,Zip_Postal_Code__c from account where Dell_Affinity_Id__c=:ApexPages.currentPage().getParameters().get('AffId')]);
 
 return AddresResult;
 
 }

 public void UpdateAddress(){
 ld=new lead(Id=ApexPages.currentPage().getParameters().get('Id'));
 if(ApexPages.currentPage().getParameters().get('Affitype')=='customer'){
 ld.Street__c=AddresResult.get(forAddId).street__c;
 ld.City__c=AddresResult.get(forAddId).City__c;
 ld.Country__c=AddresResult.get(forAddId).country__c;
 ld.State__c=AddresResult.get(forAddId).state__c;
 ld.Zip_Postal_Code__c=AddresResult.get(forAddId).Zip_Postal_Code__c;
 }else if(ApexPages.currentPage().getParameters().get('Affitype')=='Partner'){
 ld.Partner_Account__c=AddresResult.get(forAddId).id;
 }
 try{
 
 update ld;
 }Catch(Exception e){}
 }

}