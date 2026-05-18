public class ConvertLead {
    public  String baseurl = 'https://' + System.URL.getOrgDomainUrl().getHost() + '/';
        public Pagereference oppOPER()
        {    
        LeadAccountContact LAC = new LeadAccountContact();
        string uRLid = Apexpages.currentPage().getUrl();
        Pagereference pageref = new Pagereference(uRLid);
        string AccountId = Apexpages.currentPage().getParameters().get('AccountID');
        string Contactid = Apexpages.currentPage().getParameters().get('ContactId');
      //  string OpportunityID = Apexpages.currentPage().getParameters().get('OpportunityID');
            
        string LeadId = Apexpages.currentPage().getParameters().get('ID');
        string opt = Apexpages.currentPage().getParameters().get('opt');
        string OwnerId = Apexpages.currentPage().getParameters().get('LeadOwnerid');
        
        if(opt=='1')
        {
            Database.LeadConvert[] leadsToConvert = new Database.LeadConvert[0];
                Database.LeadConvert converter = new Database.LeadConvert();
                if(LeadID != null && LeadID !=''){
                for (Lead l : [select id, status, Ownerid from lead where id =: leadid and isconverted=false] ){
                converter.setLeadId(l.id);
                converter.setAccountId(AccountId);
                converter.setConvertedStatus('Converted');
                converter.setContactId(Contactid);
                converter.setLeadId(LeadId);
                converter.setOwnerId(l.Ownerid);
               // converter.setOpportunityID(OpportunityID);   
                
                
                converter.setDoNotCreateOpportunity(false);
                
                leadsToConvert.add(converter);
                }
                }
                try
                {
                    Database.LeadConvertResult[] LCR = Database.ConvertLead( leadsToConvert, true );
                    if(lcr[0].isSuccess())
                    {
                        pageref = new Pagereference('/' + AccountId);
                        pageRef.setRedirect(true);
                        return pageref;
                    }
                    else
                    {
                        Database.Error[] dt = lcr[0].getErrors();
                        string errMessage = '';
                        for(Database.Error de: dt)
                        {
                            errmessage = errmessage + de.getMessage();
                        }
                        ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.FATAL,errmessage);
                         
                        ApexPages.addMessage(myMsg);                             
                    }
                }catch(Exception e)
                {
                    string errMessage = e.getMessage();
                    ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.FATAL,errMessage);                       
                    ApexPages.addMessage(myMsg); 
                }
        }
        else
        {
            Database.LeadConvert[] leadsToConvert = new Database.LeadConvert[0];
                Database.LeadConvert converter = new Database.LeadConvert();
                if(LeadID != null && LeadID !=''){
                for (Lead l : [select id, status, Ownerid from lead where id =: leadid and isconverted=false] ){
                converter.setLeadId(l.id);
                converter.setAccountId(AccountId);
                converter.setConvertedStatus('Converted');
                converter.setContactId(Contactid);
                converter.setLeadId(LeadId);
                converter.setOwnerId(l.Ownerid);
                
                converter.setDoNotCreateOpportunity(true);
                
                leadsToConvert.add(converter);
                }
                }
                try
                {
                    Database.LeadConvertResult[] LCR = Database.ConvertLead( leadsToConvert, true );
                    if(lcr[0].isSuccess())
                    {
                        pageref = new Pagereference('/' + AccountId);
                        pageRef.setRedirect(true);
                        return pageref;
                    }
                    else
                    {
                        Database.Error[] dt = lcr[0].getErrors();
                        string errMessage = '';
                        for(Database.Error de: dt)
                        {
                            errmessage = errmessage + de.getMessage();
                        }
                        ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.FATAL,errmessage);
                        ApexPages.addMessage(myMsg);                             
                    }
                }catch(Exception e)
                {
                    string errMessage = e.getMessage();
                    ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.FATAL,errMessage);                       
                    ApexPages.addMessage(myMsg);  
                }             
                
        }        
        return pageref;
    }
    
       public Pagereference getopp2()
        {
        string uRLid = Apexpages.currentPage().getUrl();
        Pagereference pageref = new Pagereference(uRLid);
        string LeadId = Apexpages.currentPage().getParameters().get('ID');
        if(LeadId!=null)
        {
                 pageref = new Pagereference('/' + LeadId);
                 pageRef.setRedirect(true);
                 
        }
        return pageref;
        }
        
           public String getConvStat() {

        String returnvalue = ApexPages.currentPage().getParameters().get('constat');
        if(returnvalue =='OpptyCreated')
            returnvalue = 'Oppty Created';
        else
            returnvalue = 'Converted';
        return returnvalue;
    }
    
    public String getDynamicText() {

        String returnvalue = ApexPages.currentPage().getParameters().get('constat');
        if(returnvalue =='OpptyCreated')
            returnvalue = 'with Opportunity.';
        else
            returnvalue = 'to Contact.';
        return returnvalue;
    }
        public convertLeaD(){
                
                string Leadid = Apexpages.currentPage().getParameters().get('ID');
                string AccountId = Apexpages.currentPage().getParameters().get('AccountID');
                string ContactID = Apexpages.currentPage().getParameters().get('ContactID'); 
                
        }
        
            public Account getAccount() {

        return [SELECT id, name, Site FROM Account

                WHERE id = :ApexPages.currentPage().getParameters().get('AccountID')];

    }
    
    public class LeadAccountContact
    {
        public string Leadid;
        public string ContactId;
        public string accountid;
    }
    
     public Contact getContact() {

        return [SELECT id, name FROM contact

                WHERE id = :ApexPages.currentPage().getParameters().get('ContactID')];

    }
    
    public Lead getLead() {

        return [SELECT id, name, ownerid FROM Lead

                WHERE id = :ApexPages.currentPage().getParameters().get('ID')];

    }
    
/*    public Pagereference oppOPER2()
    {    
        LeadAccountContact LAC = new LeadAccountContact();
        string uRLid = Apexpages.currentPage().getUrl();
        Pagereference pageref = new Pagereference(uRLid);
        string AccountId = Apexpages.currentPage().getParameters().get('AccountID');
        string Contactid = Apexpages.currentPage().getParameters().get('ContactId');
        string LeadId = Apexpages.currentPage().getParameters().get('ID');
        string OwnerId = Apexpages.currentPage().getParameters().get('LeadOwnerid');
        if(AccountID!=null)
        {
                // pageref = new Pagereference('https://quest--uat.cs0.my.salesforce.com/' + AccountId);
            	pageref = new Pagereference(baseurl + AccountId);
                 pageRef.setRedirect(true);
                 string url = pageref.getUrl();                 
        }
        updateLead(AccountId,Contactid, LeadId, OwnerId);
        return null;
    }
    public static void updateLead(string AccountId, string Contactid, string LeadId, string OwnerId){
            try{
                Database.LeadConvert[] leadsToConvert = new Database.LeadConvert[0];
                Database.LeadConvert converter = new Database.LeadConvert();
                if(LeadID != null && LeadID !=''){
                for (Lead l : [select id, status, Ownerid from lead where id =: leadid and isconverted=false] ){
                converter.setLeadId(l.id);
                //account account = new account(name='test');
                //insert account;
                //Id accountid = AccountId;
                converter.setAccountId(AccountId);
                //contact contact = new contact(firstname='test', lastname='test',accountid=account.id);
                //insert contact;
                //converter.setContactId(contact.id);
                //converter.setOwnerId('00570000000oflK');
                converter.setConvertedStatus('Oppty Created');
                //Id Contactid = Contactid;
                //converter.setAccountId(Contactid);
                converter.setContactId(Contactid);
                converter.setLeadId(LeadId);
                converter.setOwnerId(l.Ownerid);
                
                converter.setDoNotCreateOpportunity(false);
                
                leadsToConvert.add(converter);
                }
                }
                Database.ConvertLead( leadsToConvert, true );                
                }
                
           
            catch(Exception ex){
            }
        }
        
        public Pagereference oppOPER1()
        {    
        LeadAccountContact LAC = new LeadAccountContact();
        string uRLid = Apexpages.currentPage().getUrl();
        Pagereference pageref = new Pagereference(uRLid);
        string AccountId = Apexpages.currentPage().getParameters().get('AccountID');
        string Contactid = Apexpages.currentPage().getParameters().get('ContactId');
        string LeadId = Apexpages.currentPage().getParameters().get('ID');
        string OwnerId = Apexpages.currentPage().getParameters().get('LeadOwnerid');
        if(AccountID!=null)
        {
                // pageref = new Pagereference('https://quest--uat.cs0.my.salesforce.com/' + AccountId);
                pageref = new Pagereference(baseurl + AccountId);
                 pageRef.setRedirect(true);
                 string url = pageref.getUrl();
                
        }
        updateLead1(AccountId,Contactid, LeadId);
        return null;
    }
    public static void updateLead1(string AccountId, string Contactid, string LeadId){
            try{
                Database.LeadConvert[] leadsToConvert = new Database.LeadConvert[0];
                Database.LeadConvert converter = new Database.LeadConvert();
                if(LeadID != null && LeadID !=''){
                for (Lead l : [select id, status, Ownerid from lead where id =: leadid and isconverted=false] ){
                converter.setLeadId(l.id);
                //account account = new account(name='test');
                //insert account;
                //Id accountid = AccountId;
                converter.setAccountId(AccountId);
                //contact contact = new contact(firstname='test', lastname='test',accountid=account.id);
                //insert contact;
                //converter.setContactId(contact.id);
                //converter.setOwnerId('00570000000oflK');
                converter.setConvertedStatus('Converted');
                //Id Contactid = Contactid;
                //converter.setAccountId(Contactid);
                converter.setContactId(Contactid);
                converter.setLeadId(LeadId);
                converter.setOwnerId(l.Ownerid);
                
                converter.setDoNotCreateOpportunity(true);
                
                leadsToConvert.add(converter);
                }
                }
                Database.ConvertLead( leadsToConvert, true );                
                }
                
           
            catch(Exception ex){
            }
        }
*/    
    public Pagereference getopp3() 
    {
        string uRLid = Apexpages.currentPage().getUrl();
        Pagereference pageref = new Pagereference(uRLid);
        string AccountId = Apexpages.currentPage().getParameters().get('AccountID');
        if(AccountID!=null)
        {
                // pageref = new Pagereference('https://quest--uat.cs0.my.salesforce.com/' + AccountId);
            	pageref = new Pagereference(baseurl + AccountId);
                 pageRef.setRedirect(true);
                 string url = pageref.getUrl();
                 
        }
        return pageref;
    }
   
}