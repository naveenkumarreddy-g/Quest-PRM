public class Checkbox_Class 
{
    public Lead ldRec{get;set;}
    Public String selectedAcc{get;set;}
    Public String selectCon{get;set;}
    Public String ldInfo{get;set;}
    Public List<Lead>ldList{get;set;}
    Public RecordType rt;
    Public Map<String,String> mapAccCon=new Map<String,String>();
    public Checkbox_Class(ApexPages.StandardController controller) {
      this.ldRec= (Lead)controller.getRecord();
      ldList=new List<Lead>();
      ldList=[Select Id,Name,Email,Company,Phone,Street,City,State,PostalCode,Country from Lead Where Id=:ApexPages.currentPage().getParameters().get('leadId')];
      //ldInfo='Lead Information Company: '+ldList[0].Company+', Name: '+ldList[0].Name+', Email: '+ldList[0].Email+', Phone: '+ldList[0].Phone+', Street: '+ldList[0].Street+', City: '+ldList[0].City+', State: '+ldList[0].State+', Country: '+ldList[0].Country+', PostalCode: '+ldList[0].PostalCode+'.';
      rt=[Select Id,Name from RecordType Where SobjectType='Account' and Name='Partner Account Record Type' LIMIT 1];
    }

    Public String accName{get;set;}
    Public String accEmail{get;set;}
    Public String leadId{get;set;}
    Public String accRecordType{get;set;}
    Public String conEmail{get;set;}
    Public String conFrstNm{get;set;}
    Public String conLstNm{get;set;}
    List<accountwrapper> accountList = new List<accountwrapper>();
    List<contactwrapper> contactList = new List<contactwrapper>();
    List<Account> selectedAccounts=new List<Account>();
    List<Contact> selectedContacts=new List<Contact>();
    List<String> lstId=new List<String>();
    
    public Checkbox_Class()
    {
      
      accName=ApexPages.currentPage().getParameters().get('accName');
      accEmail=ApexPages.currentPage().getParameters().get('accEmail');
      leadId=ApexPages.currentPage().getParameters().get('leadId');
     
    }
    public PageReference validate()
    {
      accountList=new List<accountwrapper>();
      for(Account a : [select Id, Name, AccountNumber, Phone,Street__c,City__c,State__c,Zip_Postal_Code__c,Country__c,Site from Account Where Name=:ApexPages.currentPage().getParameters().get('accName') and RecordTypeId=:rt.Id limit 100])          
      {
       accountList.add(new accountwrapper(a));
       lstId.add(a.Id);
      }
      if(accountList.size()==0)
      {
          try
          {
          System.Debug('leadId'+leadId);
          Database.LeadConvert lc = new database.LeadConvert();
          lc.setLeadId(ApexPages.currentPage().getParameters().get('leadId'));
          
          lc.setConvertedStatus('Converted');
          lc.setDoNotCreateOpportunity(true);
          Database.LeadConvertResult lcr = Database.convertLead(lc);
          System.Debug('lcr'+lcr);
          if(lcr.isSuccess())
          {
             PageReference pageRef = new PageReference('/'+lcr.getLeadId());
             return pageRef ;
          }
          }
          catch(Exception ex)
          {
             ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,ex.getMessage());
             ApexPages.addMessage(myMsg);
             return null;
          }
      }
      return null;
    }
        
    public List<accountwrapper> getAccounts()
    {
        
        return accountList;
    }
    public List<contactwrapper> getContacts()
    {
        return contactList;
    }
    
    public PageReference getSelected()
    {
        selectedAccounts.clear();
        selectCon='';
        for(accountwrapper accwrapper : accountList)
        if(accwrapper.selected == true)
        {
          selectedAccounts.add(accwrapper.acc);
        }

        System.Debug('selectedAccounts.size'+selectedAccounts.size());
        
        if(selectedAccounts.size()>1)
        {
          ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Error: You can select only one Account.');
          ApexPages.addMessage(myMsg);
        }
        if(selectedAccounts.size()>0)
        {
            Contact[] conRec=[Select Id,Name,AccountId from Contact Where AccountId=:selectedAccounts[0].Id and Email=:ApexPages.currentPage().getParameters().get('accEmail')];
            if(conRec.size()>0)
            {
                if(conRec[0].Name!=null)
                {
                 selectCon=conRec[0].Name;
                }
            }
            contactList=new List<contactwrapper>();
            for(Contact c : [select Id, Name,FirstName, LastName, Email,AccountId, Phone from Contact Where Email=:ApexPages.currentPage().getParameters().get('accEmail') and AccountId=:selectedAccounts[0].Id limit 100])
            {
            contactList.add(new contactwrapper(c));
            }
        }
        else
        {
          contactList.clear();
          selectCon='';
        }
        
        
        return null;
    }
    public PageReference getSelectedContact()
    {
        selectedContacts.clear();
        for(contactwrapper conwrapper : contactList)
        if(conwrapper.selected == true)
        {
          selectedContacts.add(conwrapper.con);
        }
        System.Debug('selectedContacts.size'+selectedContacts.size());
        if(selectedContacts.size()>1)
        {
          ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,'Error: You can select only one Contact.');
          ApexPages.addMessage(myMsg);
        }
        return null;
    }
    
    public List<Account> GetSelectedAccounts()
    {
        if(selectedAccounts.size()>0)
        {
        return selectedAccounts;
        }
        else
        {
         return null;
        }
        
    }
    
    public PageReference redirectExistingPartner()
    {
      System.Debug('leadId'+leadId);
      Database.LeadConvert lc = new database.LeadConvert();
      lc.setLeadId(ApexPages.currentPage().getParameters().get('leadId'));
      PageReference pageRef;
      if(selectedAccounts.size()>0)
      {
          if(selectedAccounts.size()>0)
          {
          lc.setAccountId(selectedAccounts[0].Id);
          }
          if(selectedContacts.size()>0)
          {
          lc.setContactId(selectedContacts[0].Id);
          }
          lc.setDoNotCreateOpportunity(true);
          lc.setConvertedStatus('Converted');
          Database.LeadConvertResult lcr = Database.convertLead(lc);
          System.Debug('lcr'+lcr);
          if(selectedAccounts[0].Id!=null)
          {
             pageRef = new PageReference('/'+selectedAccounts[0].Id);
          }
          else
          {
             pageRef = new PageReference('/'+selectedContacts[0].Id);
          }
      }
      else
      {
          try
          {
          System.Debug('leadId'+leadId);
          lc.setLeadId(ApexPages.currentPage().getParameters().get('leadId'));
          lc.setConvertedStatus('Converted');
          lc.setDoNotCreateOpportunity(true);
          Database.LeadConvertResult lcr = Database.convertLead(lc);
          System.Debug('lcr'+lcr);
          if(lcr.isSuccess())
          {
             pageRef = new PageReference('/'+lcr.getLeadId());
             return pageRef ;
          }
          }
          catch(Exception ex)
          {
             ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,ex.getMessage());
             ApexPages.addMessage(myMsg);
          }
      }
      return pageRef ;
    }
    public PageReference cancel()
    {
      PageReference pageRef = new PageReference('/'+ApexPages.currentPage().getParameters().get('leadId'));
      return pageRef ;
    }
    public PageReference redirectNewPartner()
    {
      try
      {
      System.Debug('leadId'+leadId);
      Database.LeadConvert lc = new database.LeadConvert();
      lc.setLeadId(ApexPages.currentPage().getParameters().get('leadId'));
      lc.setConvertedStatus('Converted');
      Database.LeadConvertResult lcr = Database.convertLead(lc);
      System.Debug('lcr'+lcr);
      if(lcr.isSuccess())
      {
         PageReference pageRef = new PageReference('/'+lcr.getLeadId());
         return pageRef ;
      }
      }
      catch(Exception ex)
      {
         ApexPages.Message myMsg = new ApexPages.Message(ApexPages.Severity.ERROR,ex.getMessage());
         ApexPages.addMessage(myMsg);
      }
      return null;
    }
    
    public List<Contact> GetSelectedContacts()
    {
        if(selectedContacts.size()>0)
        return selectedContacts ;
        else
        return null;
        
    }        
    
    public class accountwrapper
    {
        public Account acc{get; set;}
        public Boolean selected {get; set;}
        public accountwrapper(Account a)
        {
            acc = a;
            selected = false;
        }
    }
    
    public class contactwrapper
    {
        public Contact con{get; set;}
        public Boolean selected {get; set;}
        public contactwrapper(Contact c)
        {
            con= c;
            selected = false;
        }
    }
}