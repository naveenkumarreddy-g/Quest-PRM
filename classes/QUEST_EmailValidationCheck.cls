public with sharing class QUEST_EmailValidationCheck {
    
    public class ApplicationBuffer{
        @AuraEnabled public Boolean IsDomainMatchFound = false;
        @AuraEnabled public Boolean IsEmailMatchFound = false;
    }
    @AuraEnabled
    public static ApplicationBuffer checkEmailExistsOrNot(String inputEmail){
        
        ApplicationBuffer buffer = new ApplicationBuffer();
        if (String.isBlank(inputEmail)) {
            return buffer;
        }
        List<Contact> exactEmailMatchContactList = [
            SELECT Id FROM Contact WHERE Email = :inputEmail LIMIT 1
        ];
        if(exactEmailMatchContactList.size() > 0){
            buffer.IsEmailMatchFound = true;
            buffer.IsDomainMatchFound = true;
            return buffer;  
        }
        Integer index = inputEmail.lastIndexOf('@');
        
        if(index != -1 && index < inputEmail.length() - 1){
            String extractedDomain = inputEmail.substring(index + 1);
            
            String pattern = '%' + extractedDomain;
            
            List<Contact> domainMatchContactList = [
                SELECT Id FROM Contact WHERE Email LIKE :pattern LIMIT 1
            ];
            
            if(domainMatchContactList.size() > 0){
                buffer.IsDomainMatchFound = true;
            }
        }
        return buffer;
    }
}