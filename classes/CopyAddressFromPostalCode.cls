public  class CopyAddressFromPostalCode {
    public static Map<String,String> CityMap{get;set;}
    public static Map<String,String>StateMap{get;set;}
    public static Map<String,String>CountryMap{get;set;}
    //public static Map<String,String>PrefixMap{get;set;}
    
    //LDW 8/8/17 DSG427883 - postal prefix no longer comes from the postal code object
    public static void GetAddressData(Set<String> postalcodes){
        
        if(CityMap==null)CityMap=new Map<String,String>();
        if(StateMap==null)StateMap=new Map<String,String>();
        if(CountryMap==null)CountryMap=new Map<String,String>();
        //if(PrefixMap==null)PrefixMap=new Map<String,String>();
        
        //LMR-77 change in where clause from Name = :postalcodes to Name IN :postalcodes
        for(Postal_Code__c pc:[select Name,Country__c,Postal_Prefix__c,State_Province__c,Location_Name__c from Postal_Code__c where Name IN :postalcodes]){
            CityMap.put(pc.Country__c+'_'+pc.name,pc.Location_Name__c);
            StateMap.put(pc.Country__c+'_'+pc.name,pc.State_Province__c);
            CountryMap.put(pc.Country__c+'_'+pc.name,pc.Country__c);
            //PrefixMap.put(pc.Country__c+'_'+pc.name,pc.Postal_Prefix__c);
      
        }
    }
}