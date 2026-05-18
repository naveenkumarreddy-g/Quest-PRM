@IsTest
Public class testCheckDuplicates
{
    static testMethod void validateCheckDuplicates() {
        Account acc=new Account(Name='Test Account');
        insert acc;
        Contact con=new Contact(AccountId=acc.Id,FirstName='ABC',LastName='BDC',Email='abc@aol.com');
        insert con;
        ApexPages.currentPage().getParameters().put('accName',acc.Name);
        ApexPages.currentPage().getParameters().put('conEmail',con.Email);
        ApexPages.currentPage().getParameters().put('conFrstNm',con.FirstName);
        ApexPages.currentPage().getParameters().put('conLstNm',con.LastName);
        ApexPages.currentPage().getParameters().put('rType','');
        checkDuplicates chk=new checkDuplicates ();
        checkDuplicates.cContact cc=new checkDuplicates.cContact(con);
        checkDuplicates.aAccount aa=new checkDuplicates.aAccount(acc);
        chk.processWithNewData();
        chk.getAccounts();
        chk.getContacts();
        chk.processSelectedContact();
        chk.processSelectedAccount(); 
        chk.processWithExistingData();
    }
}