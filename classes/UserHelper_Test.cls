@istest
Public class UserHelper_Test {

    public static TestMethod void  inertUserWithException()
    {
        List<User> lstuser = new List<User>();
                
        User u = new User();
        u.Alias = 'Test';
        u.LastName = 'Test';
        u.FirstName = 'Test';
        u.Email = 'SiebelDevelopment@quest.com';
        u.Username = 'TestUSer@quest.com';
        u.CommunityNickname='Test';
        u.ProfileId = '00e30000001HX7V';
        u.UserRoleId = '00E300000019ea3';
        u.TimeZoneSidKey = 'America/Los_Angeles';
        u.LocaleSidKey = 'en_US';
        u.EmailEncodingKey = 'UTF-8';
        u.LanguageLocaleKey = 'en_US'; 
        u.Primary_Territory__c='D40';
        
        //Bad ids entered
        u.Quest_Manager_Emp_Id__c = '57408x';
        u.Quest_VP_Emp_Id__c = '8064x'; 
        u.Quest_Director_Emp_Id__c = '60353x'; 
        
        lstUser.add(u);
        
        try
        {
            insert lstUser;
        }
        
        catch(Exception e)
        {
            
        }
    }
    public static TestMethod void  inertUser(){
        List<User> lstuser = new List<User>();
                
        User u = new User();
        u.Alias = 'Test';
        u.LastName = 'Test';
        u.FirstName = 'Test';
        u.Email = 'SiebelDevelopment@quest.com';
        u.Username = 'TestUSert1@quest.com';
        u.CommunityNickname='Test';
        u.ProfileId = '00e30000001HX7V';
        u.UserRoleId = '00E300000019ea3';
        u.TimeZoneSidKey = 'America/Los_Angeles';
        u.LocaleSidKey = 'en_US';
        u.EmailEncodingKey = 'UTF-8';
        u.LanguageLocaleKey = 'en_US'; 
        u.Quest_Manager_Emp_Id__c = '57408';
        u.Quest_VP_Emp_Id__c = '8064'; 
        u.Quest_Director_Emp_Id__c = '60353'; 
        lstUser.add(u);
        insert lstUser;
        
        //UserHelper UH = new UserHelper();
        UserHelper.NewUser(lstUser);
        
        List<User> lstuser1 = [select id, Primary_Territory__c,CommunityNickname from user where LastName=: 'Test'];
        lstuser1[0].Primary_Territory__c='D40';
        update lstUser1;
        userHelper.SendSingleEmailMessage(lstUser);
    }
    
    public static testmethod void updateUser_asSalesOpsAdmin()
    {
        //Update to API v62 now causes error:  System.SObjectException: Field is not writeable: User.ManagerId
        //verify that user can still update company name to do quest vs. oi quotes.
        user u = [select id, companyname from user where isactive = true and profile.name = 'Quest Sales Ops Admin' limit 1];
        system.runas(u)
        {
            string newCo = 'Quest';
            if (u.companyname == 'Quest') newCo = 'One Identity';
            
            u.companyName = newCo;
            update u;
        }
    }
    
}