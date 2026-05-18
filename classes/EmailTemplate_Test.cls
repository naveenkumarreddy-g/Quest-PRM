//Test class for EmailTemplate trigger (advanced approvals)

@isTest(seeAllData=false)
public class EmailTemplate_Test {
    
    public static testMethod void test_valid_approver()
    {
        Folder f = [select id, isreadonly, name, namespaceprefix, type from folder 
                    where accesstype = 'Public' and isreadonly = false and namespaceprefix = '' and type = 'Email'
                    limit 1];
        system.debug(f);
        
        EmailTemplate g = new EmailTemplate(name = 'MyTestTemplate', developername = 'MyTestTemplate', folderid = f.id, templatetype='Text');
        g.IsActive = true;
        insert g;
        
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        System.runAs ( thisUser ) 
        {
            test.starttest();
            
            sbaa__EmailTemplate__c a = new sbaa__EmailTemplate__c();
            a.name = g.name;
            insert a;
            
            test.stoptest();
            
            a = [select id, name, sbaa__templateid__c from sbaa__EmailTemplate__c where id = :a.id limit 1];
            system.assert(a.sbaa__templateid__c == g.id, 'template id should match');
        }
    }
    
    public static testMethod void test_invalid_approver()
    {
        Folder f = [select id, isreadonly, name, namespaceprefix, type from folder 
                    where accesstype = 'Public' and isreadonly = false and namespaceprefix = '' and type = 'Email'
                    limit 1];
        system.debug(f);
        
        EmailTemplate g = new EmailTemplate(name = 'MyTestTemplate', developername = 'MyTestTemplate', folderid = f.id, templatetype='Text');
        g.IsActive = true;
        insert g;
        
        User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
        System.runAs ( thisUser ) 
        {
            
            test.starttest();
            
            sbaa__EmailTemplate__c a = new sbaa__EmailTemplate__c();
            a.Name = g.name + '2';
            insert a;
            
            test.stoptest();
            
            a = [select id, name, sbaa__templateid__c from sbaa__EmailTemplate__c where id = :a.id limit 1];
            system.assert(a.sbaa__templateid__c == 'Template Not Found', 'Template id wasnt found');
        }
    }  
    
}