public class EmailToCaseUtils {
        
    public static String[] removeNoReply(String[] emails)
    {
        Integer j = 0;
        while (j < emails.size())
        {
            system.debug('*** ldw email is ' + emails[j]);
            
            if(emails[j].toLowerCase().containsignorecase('noreply@quest.com'))
                emails.remove(j);
            else if(emails[j].toLowerCase().containsignorecase('noreply@oneidentity.com'))
                emails.remove(j);
            else if (emails[j].toLowerCase().containsignorecase('daemon'))
                emails.remove(j);
            else
                j++;
        }
        
        return emails;
    }
    
    public static void LogError(Exception ex, string source, string msg)
    {
        ErrorLog__c err = new ErrorLog__c();
        string exMsg = '';
        if (ex != null) exMsg = '\r\n\r\n' + ex.getMessage() + '\r\n\r\n' + ex.getStackTraceString();
        
        err.Description__c = msg + exMsg;
        err.Source__c = source;
        err.Severity__c = 'High';
        insert err;   
    }
    
    public static EmailTemplate getEmailTemplate(string name)
    {
        List<EmailTemplate> t = [select id, developername from emailtemplate where developername = :name];
        system.debug('*** ldw found email template ' + t);
        
        if (t == null || t.size() == 0)
            throw new applicationException('EmailToCaseUtils - EmailTemplate - cannot find template with the name "' + name + '"');
        
        return t[0];
    }
    
    public static OrgWideEmailAddress getFromEmailAddress(string name)
    {
        List<OrgWideEmailAddress> e = [select id, DisplayName from OrgWideEmailAddress where Address = :name limit 1];
        system.debug('*** ldw found email address ' + e);
        
        if (e == null || e.size() == 0)
            throw new applicationException('EmailToCaseUtils - OrgWideEmailAddress - cannot find email address with the name "' + name + '"');
        
        return e[0];
    }    
     
    public static set<string> getNoAutoRepliesList_Open()
    {
        set<string> ret = new set<string>();
        
        for (E2CP_No_Auto_Replies__c c : [select email_address__c from E2CP_No_Auto_Replies__c where skip_open__c = true])
        {
            ret.add(c.email_address__c.tolowercase().trim());
		}
        
        return ret;
    }
    public static set<string> getNoAutoRepliesList_Closed()
    {
        set<string> ret = new set<string>();
        
        for (E2CP_No_Auto_Replies__c c : [select email_address__c from E2CP_No_Auto_Replies__c where skip_closed__c = true])
        {
            ret.add(c.email_address__c.tolowercase().trim());
		}
        
        return ret;
    }

    public static string removeNoAutoReply(string emailString, set<string> excludeSet)
    {
        String[] emailList = emailString.split(';');
        
        Integer j = 0;
        while (j < emailList.size())
        {
            string e = emailList[j]?.trim();
            system.debug('*** ldw email is ' + e);
            
            if (excludeSet.contains(e.toLowerCase()))
            {
                system.debug('EmailToCaseUtils.removeNoAutoReply removing ' + j);
                emailList.remove(j);
            }
            else
                j++;
        }
        
        return String.join(emailList, '; ');
    }
}