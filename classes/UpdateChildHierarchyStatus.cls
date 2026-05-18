/***************************************************************************************************************
Name : UpdateChildHierarchyStatus 
Created By : CSETHI
Created Date : 19 th January, 2018
Description : Apex class called from Account Trigger when Hierarchy Status changes. The trigger calls class AccountHierarchyHelper which inturn calls it.
Test class : UpdateChildHierarchyStatus_Test 
***************************************************************************************************************/

public class UpdateChildHierarchyStatus {
    public static void UpdateAccountHierarchyStatus(List<Id> CurrentAcctn)
    {
		List<Id> acc_ids = new List<Id>();
        Set<Id> Final_acc_ids=new Set<Id>();
        Account ListToUpdate= new Account();
        Map<Id, Account> ToApproved= new Map<Id, Account>();
        Map<Id, Account> ToNeedApproval= new Map<Id, Account>();
        for(Account acct: [Select id, hierarchy_status__c, (select id, Name from childaccounts) from account where id in : CurrentAcctn])
        {
           if(acct.childaccounts!=null)
           {
                for(Account ChildAcc: acct.childaccounts)
                {
                    acc_ids.add(ChildAcc.id);
                    Final_acc_ids.add(ChildAcc.id);
					if(acct.hierarchy_status__c=='Approved')
                    {
                        ToApproved.put(ChildAcc.Id, ChildAcc);
                    }
                  	else
                        ToNeedApproval.put(ChildAcc.Id, ChildAcc);
                }
           }
            else
            {
                system.debug('No Children Found: ');
            }
            
        }
        system.debug('Root Children: ' + Final_acc_ids.size());
        while(acc_ids.size()>0)
        {
            List <Account> Child_Accts=([select id, parentid, Name, (select id, parentid, Name from childaccounts) from account where parentId in : acc_ids]);
        	system.debug('Child Accts: ' + acc_ids);
        	acc_ids=new List<Id>();
            for (Account acc: Child_Accts)   
            {
             if(ToApproved.containsKey(acc.ParentId))
               {
                   ToApproved.put(acc.Id, acc);
                  
               }
               else
                   ToNeedApproval.put(acc.Id, acc);
             
                for (Account gchildacc: acc.childaccounts)   
                {
                   Final_acc_ids.add(acc.Id); 
                   acc_ids.add(acc.Id);
                   if(ToApproved.containsKey(gchildacc.ParentId))
                   {
                       ToApproved.put(gchildacc.Id, gchildacc);
                   }
                   else
                       ToNeedApproval.put(gchildacc.Id, gchildacc);
                }
                
            }
         }
        if(Final_acc_ids.size()>0)
        {
         	system.debug('Accounts To Approved: ' + ToApproved.values());
            system.debug('Accounts To Need Approval: ' + ToNeedApproval.values());
            Map<Id, Account> FinalUpdate =new Map<Id, Account>();
            for(Account FinalAcctn: ToApproved.values())
            {
             	if(!FinalUpdate.containsKey(FinalAcctn.Id)) 
                    FinalUpdate.put(FinalAcctn.Id, new Account(id=FinalAcctn.id, hierarchy_status__c='Approved'));
            }
            for(Account FinalAcctn1: ToNeedApproval.values())
            {
             	if(!FinalUpdate.containsKey(FinalAcctn1.Id)) 
                    FinalUpdate.put(FinalAcctn1.Id, new Account(id=FinalAcctn1.id, hierarchy_status__c='Needs Approval'));
            }
            for(Integer i=0; i<CurrentAcctn.size(); i++)
            {
                FinalUpdate.put(CurrentAcctn.get(i), new Account(id=CurrentAcctn.get(i), Apply_to_children_too__c=false));
            }
            system.debug('Final Accounts to Update: ' + FinalUpdate.size());
            system.debug('Final Accounts/Values to Update: ' + FinalUpdate);
      		update(FinalUpdate.values());
        } 
       
    }
}