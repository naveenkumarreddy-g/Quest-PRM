public class checkDuplicates {
    Public String accName{get;set;}
    Public String accRecordType{get;set;}
    Public String conEmail{get;set;}
    Public String conFrstNm{get;set;}
    Public String conLstNm{get;set;}
    public Boolean showTable{get;set;}
    public Boolean showTable1{get;set;}
    List<aAccount> lstAccounts=new List<aAccount>();
    List<cContact> lstContacts=new List<cContact>();
    List<Account> selectedAccounts{get;set;}
    List<Contact> selectedContacts = new List<Contact>();
    public checkDuplicates()
    {
        accName=ApexPages.currentPage().getParameters().get('accName');
        conEmail=ApexPages.currentPage().getParameters().get('conEmail');
        conFrstNm=ApexPages.currentPage().getParameters().get('conFrstNm');
        conLstNm=ApexPages.currentPage().getParameters().get('conLstNm');
        accRecordType=ApexPages.currentPage().getParameters().get('rType');
    }
    public List<aAccount> getAccounts()
    {
        lstAccounts=new List<aAccount>();
        for(Account accsObject:[Select Id,Name,RecordTypeId from Account Where Name=:accName LIMIT 1])
        {
            lstAccounts.add(new aAccount(accsObject));
        }
        return lstAccounts;
    }
    public List<cContact> getContacts()
    {
        lstContacts=new List<cContact>();
        for(Contact consObject:[Select Id,Name,FirstName,LastName,Email from Contact Where Email=:conEmail LIMIT 1])
        {
            lstContacts.add(new cContact(consObject));
        }
        return lstContacts;
    }
    public PageReference processSelectedContact() {
        selectedContacts = new List<Contact>();
        for(cContact cCon : getContacts()) 
        {
            if(cCon.selected == true) 
            {
                selectedContacts.add(cCon.con);
            }
        }
        return null;
    }
    public PageReference processSelectedAccount() {
        selectedAccounts = new List<Account>();
        for(aAccount aAcc : getAccounts()) 
        {
            if(aAcc.selected == true) 
            {
                selectedAccounts.add(aAcc.acc);
            }
        }
        return null;
    }
    public PageReference processWithExistingData()
    {
        processSelectedAccount();
        System.Debug('selectedAccounts'+selectedAccounts);
        for(Account acc:selectedAccounts)
        {
            System.Debug('acc'+acc);
            PageReference pageRef = new PageReference('/'+acc.Id);
            return pageRef ;
        }
        return null;
    }
    public PageReference processWithNewData()
    {
        return null;
    }
    
    public class cContact {
        public Contact con {get; set;}
        public Boolean selected {get; set;}
        public cContact(Contact c) {
            con = c;
            selected = false;
        }
    }
    public class aAccount {
        public Account acc {get; set;}
        public Boolean selected {get; set;}
        public aAccount(Account a) {
            acc = a;
            selected = false;
        }
    }
}