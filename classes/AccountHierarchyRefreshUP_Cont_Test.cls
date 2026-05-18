@istest(SeeAllData=false)
public class AccountHierarchyRefreshUP_Cont_Test {

    public static testmethod void test()
    {
        Account top = TestGenerateData.createAccount();
        Account middle = testGenerateData.createAccount();
        Account bottom = testGenerateData.createAccount();
        
        bottom.parentid = middle.id;
        bottom.name = 'bottom test account';
        middle.parentid = top.id;
        middle.name = 'middle test account';
        update bottom;
        update middle;
        
        List<Account> theList = [select id, insitucah__ultimate_parent__c, insitucah__ultimate_parent_flag__c from account where id = :top.id or id = :middle.id or id = :bottom.id];
        for (Account a : theList)
        {
            system.debug('*** ldw ' + a);
            if (a.id == bottom.id)
            {
                a.InSituCah__Ultimate_Parent__c = null;
                a.InSituCah__Ultimate_Parent_Flag__c = false;
                update a;
            }
        }
        
        test.startTest();
        
        Test.setCurrentPageReference(new PageReference('Page.Account_Hierarchy_RefreshUP'));
        ApexPages.currentpage().getParameters().put('id',top.id);        
        ApexPages.StandardController sc = new ApexPages.StandardController(top); 
     	AccountHierarchyRefreshUP_Controller extensionController = new AccountHierarchyRefreshUP_Controller();   
        extensioncontroller.refreshUP();
        
        test.stopTest();
        
        theList = [select id, insitucah__ultimate_parent__c, insitucah__ultimate_parent_flag__c from account where id = :top.id or id = :middle.id or id = :bottom.id];
        system.assert(theList.size() == 3, 'There should be 3 accounts returned');
        for (Account a : theList)
        {
			system.assert(a.InSituCah__Ultimate_Parent__c != null, 'UP should have a value on account ' + a);
            system.assert(a.InSituCah__Ultimate_Parent_Flag__c == true, 'UP flag should be true on account ' + a);
        }        
    }
}