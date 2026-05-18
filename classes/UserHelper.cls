public without sharing class UserHelper {
    
    //Update to API v62 now causes error:  System.SObjectException: Field is not writeable: User.ManagerId
    //Cannot run as "with sharing" has to run in admin mode.
    
    public static void NewUser(List<User> lstUser)
    {
        //SendSingleEmailMessage(lstUser);
        
        
        List<String> lstManagerID = new List<String>();
        for(User u: lstUser)
        {
            if(u.Quest_Manager_Emp_Id__c != null && u.Quest_Manager_Emp_Id__c != '')
                lstManagerID.add(u.Quest_Manager_Emp_Id__c);
            if(u.Quest_VP_Emp_Id__c != null && u.Quest_VP_Emp_Id__c != '')
                lstManagerID.add(u.Quest_VP_Emp_Id__c);
            if(u.Quest_Director_Emp_Id__c != null && u.Quest_Director_Emp_Id__c != '')
                lstManagerID.add(u.Quest_Director_Emp_Id__c);
        }   
        
        if(lstManagerID.size()>0)
            updateManagerNames(lstManagerID, lstUser);
    }
    
    public static void updateManagerNames(List<String> lstManagerID, List<User> lstUser)
    {
        List<User> lstUserInfo = [select id, Quest_Manager_Emp_Id__c, Quest_VP_Emp_Id__c, Name, Quest_Employee_Number__c from User where Quest_Employee_Number__c in : lstManagerID];
        for(User u: lstUser)
        {
            Boolean boolManager = true;
            Boolean boolVP = true;
            Boolean boolDirector = true;
            
            for(User u1: lstUserInfo)
            {
                if(u.Quest_Manager_Emp_Id__c == u1.Quest_Employee_Number__c)
                {
                    u.ManagerId = u1.ID;
                    boolManager=false;
                }
                else if(u.Quest_Manager_Emp_Id__c == null || u.Quest_Manager_Emp_Id__c == '')
                {
                    u.ManagerId = null;
                    boolManager=false;
                }
                if(u.Quest_VP_Emp_Id__c == u1.Quest_Employee_Number__c)
                {
                    u.Quest_VP__c = u1.ID;
                    boolVP = false;
                }
                else if(u.Quest_VP_Emp_Id__c == null || u.Quest_VP_Emp_Id__c == '')
                {
                    u.Quest_VP__c = null;
                    boolVP = false;
                }
                
                if(u.Quest_Director_Emp_Id__c == u1.Quest_Employee_Number__c)
                {
                    u.Quest_Director__c = u1.ID;
                    boolDirector = false;
                }
                else if(u.Quest_Director_Emp_Id__c == null || u.Quest_VP_Emp_Id__c == '')
                {
                    u.Quest_Director__c = null;
                    boolDirector = false;
                }
            }
            
            if(boolManager)
             u.addError('Manager ID does not exist. Please provide the correct Manager ID.');
            if(boolVP)
             u.addError('VP ID does not exist. Please provide the correct VP ID.');
             
            if(boolDirector)
                u.addError('Director ID does not exist. Please provide the correct Director ID.');
        }
    }
    
    public static void Updateduser(Map<Id, User> mapOldUser, List<User> lstNewUser)
    {
        //SendSingleEmailMessage(lstNewUser);
        
        List<String> lstManagerID = new List<String>();
        for(User u: lstNewUser)
        {
            if(u.Quest_Manager_Emp_Id__c != null && u.Quest_Manager_Emp_Id__c != '') //&& u.Quest_Manager_Emp_Id__c != mapOldUser.get(u.id).Quest_Manager_Emp_Id__c)
                lstManagerID.add(u.Quest_Manager_Emp_Id__c);
            if(u.Quest_VP_Emp_Id__c != null && u.Quest_VP_Emp_Id__c != '') //&& u.Quest_VP_Emp_Id__c != mapOldUser.get(u.id).Quest_VP_Emp_Id__c)
                lstManagerID.add(u.Quest_VP_Emp_Id__c);
            if(u.Quest_Director_Emp_Id__c != null && u.Quest_Director_Emp_Id__c != '')
                lstManagerID.add(u.Quest_Director_Emp_Id__c);
        }   
        
        if(lstManagerID.size()>0) {
            updateManagerNames(lstManagerID, lstNewUser);
        }

      
    }
/*public static void UpdateUserTerritory(Map<Id, User> mapNewUser){
    
        
        Map<Id,Id> userTerIds=new Map<Id,Id>();
        Map<Id,String> terName=new Map<Id,String>();
        if(mapNewUser.size()>0){
        for(UserTerritory ut:[Select UserId, TerritoryId,isActive From UserTerritory WHERE Userid IN : mapNewUser.keyset() and isActive=true]){
            userTerIds.put(ut.userid,ut.TerritoryId);
            }
      if(userTerIds.size()>0){
            for(Territory t:[select id,name from Territory where id IN :userTerIds.values()]){
                terName.put(t.id,t.name);
            }
        }
        
      for(User u:mapNewUser.values()){
        
                if(userTerIds.keyset().contains(u.id)){
                    u.Primary_Territory__c= terName.get(userTerIds.get(u.id));
                    system.debug('territoruname--'+terName.get(userTerIds.get(u.id))+'just terrid--'+userTerIds.get(u.id)); 
                }
      }
    
        }

}*/
    
    
   /* public static TestMethod void  inertUserWithException()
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
    
    public static TestMethod void  inertUser()
    {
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
    } */
    
    
    public static void SendSingleEmailMessage(List<User> lstUser)
     {
       Messaging.Singleemailmessage[] messages = new Messaging.Singleemailmessage[lstUser.size()];
       
       string[] strToAddress = new string[lstUser.size()];
       for(integer i=0; i< lstUser.size(); i++)
       {
         strToAddress[0] = 'SiebelDevelopment@quest.com';
         messages[i] = new Messaging.Singleemailmessage(); 
         
         messages[i].setBccSender(false);
         messages[i].setSaveAsActivity(false);
         messages[i].setSubject('User is Modified');
         messages[i].setPlainTextBody('/'+lstUser[i].Id);
         messages[i].setToAddresses(strToAddress);
         
       }
       try
      {
          Messaging.SendEmailResult[] result = Messaging.sendEmail(messages);
          if (result[0].success)
          {
              System.debug('The email was sent successfully');
          }
          else
          {
               System.debug('The email failed to send: ' +
                  result[0].errors[0].message);
          }
      }
      catch (Exception e)
      {
        System.debug('The email errored out');    
      }
    }
}