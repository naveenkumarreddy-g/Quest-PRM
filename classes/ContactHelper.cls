/***************************************************************************************************************
Name : ContactHelper 
Related PR : PR-08164
Created By : Abhishek (Appirio Offshore)
Created Date : 03rd Feb, 2011
Description : Helper class called from Contact trigger.
***************************************************************************************************************/
global class ContactHelper {
    
    
    public static void copyAddressFields(List<Contact> contacts){
        
    String TRIGGERNAME = 'Contact';
    String sourceOfError = ' Trigger : '+ TRIGGERNAME ;
        
        try {
            
            for(Contact con : contacts)  {          
                System.debug('con ' + con);
                con.MailingStreet = con.Street__c ;
                con.MailingCity = con.City__c;
                if(con.State__c == null){
                    con.MailingState = '';
                }
                else if(con.State__c!=null && CountryStateHelper.stateMap.get(con.State__c)!=null){
                    
                    con.MailingState = CountryStateHelper.stateMap.get(con.State__c).VAL__c;
                }
                con.MailingPostalCode = con.Zip_Postal_Code__c;
                
                if(con.Country__c == null){
                    con.MailingCountry = '';
                }
                else if(con.Country__c!=null && CountryStateHelper.countryMap.get(con.Country__c)!=null ){
                    
                    con.MailingCountry = CountryStateHelper.countryMap.get(con.Country__c).Name;
                }
            }
            
        }catch(Exception ex){
            // Adding error on all contact records, preventing write
            for(Contact con : Contacts){
                con.addError(ex.getMessage());
            }
            Utils.addErrorInLogForException(ex, sourceOfError);
            
        }
    }
    
}