@isTest
public class EmailToCaseUtils_Test {

    
    static testMethod void test_all()
    {
        test.startTest();
        
        E2CP_No_Auto_Replies__c x = new E2CP_No_Auto_Replies__c(name = 'test', email_address__c = 'test', skip_closed__c = true, skip_open__c = true);
        insert x;
        
        set<string> ret = EmailToCaseUtils.getNoAutoRepliesList_Closed();
        set<string> ret2 = EmailToCaseUtils.getNoAutoRepliesList_Open();
        OrgWideEmailAddress owa = EmailToCaseUtils.getFromEmailAddress('noreply@quest.com');
        EmailTemplate et = EmailToCaseUtils.getEmailTemplate('EDQ_Closed_Case');
        EmailToCaseUtils.LogError(null, 'test', 'test');
        string s = 'hi;there;noreply@quest.com;me@me.com;other@other.com';
        EmailToCaseUtils.removeNoReply(s.split(';'));
        
        system.debug('s = ' + s);
        
        set<string> excludeSet = new set<string>();
        excludeSet.add('someone@somewhere.com');
        excludeSet.add('me@me.com');
        system.debug('set = ' + excludeSet);
        system.assert(s.containsignorecase('me@me.com'), 'before - should be there there');
        s = EmailToCaseUtils.removeNoAutoReply(s, excludeSet);
        system.assert(!s.containsignorecase('me@me.com'), 'after - should be there gone');

        system.debug('s = ' + s);

        test.stopTest();
    }
    
}