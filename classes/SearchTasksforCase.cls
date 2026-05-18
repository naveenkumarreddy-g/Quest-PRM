public class SearchTasksforCase 
{
    @InvocableMethod(label='Search for Tasks')
  public static void Search_Create(list<Id> CaseId)
    {
        for(Id j: CaseId)
        {
            
            list<task> tasks = [select Id from Task where WhatId =:j and Subject like '%Project Audit – Confirm%'];
            if(tasks.size() >0)
              system.debug('Already tasks are present. Hence new tasks are not created');
            else if(tasks.size() == 0)
            {  integer i=0;
                list<task> newtasks = new list<task>();
                case currentcase = [select Id,CreatedById,LastModifiedById,OwnerId,Owner.Name,CreatedDate from Case where Id =:j];
                list<string> subjects = new list<string> 
                {
                 'Project Audit – Confirm All timecards in',
                 'Project Audit – Confirm All Oracle time in',
                 'Project Audit – Confirm All Expenses In',
                 'Project Audit – Confirm All PSR’s in',
                 'Project Audit – Confirm All Sub invoices in'+' ('+'if pertinent'+')',
                 'Contact ESM'+'/'+'PM to Determine amendment or closure'    
                };
                for(i=0;i<6;i++)
                {
                    task t = new task (
                                       Subject = subjects[i],
                                       ActivityDate = currentcase.CreatedDate.date(),
                                       Status = 'Not Started',
                                       Priority = 'Normal',
                                       IsReminderSet = false,
                                       WhatId = currentcase.Id
                                      );
                    system.debug(currentcase.Owner.Name);
               /*   if(currentcase.Owner.Name != 'PSO Ops Queue')  
                   {
                        t.OwnerId = currentcase.OwnerId;
                   }
                   else
                   {
                       t.OwnerId = currentcase.CreatedById;
                   }*/
                    
                   t.OwnerId = currentcase.LastModifiedById; // adding this line to make sure the task owner is the one who updated the Case type to Expiring Projects.
                   newtasks.add(t);
                   system.debug(t);
                }// end for
              insert newtasks;
              
            }// end else if
            
        }// end for j    
    
    }// end function search create    
}// end class