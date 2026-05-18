public class CountReferenceTasks {
    @InvocableMethod
public static void CountReferenceTasks(List<Id> CurrentAcctn)
{
    try
    {
        integer TaskCount=0;
        for(Task TaskRec :[select Id from Task where whatId in : CurrentAcctn and RecordType.Name='Reference Used'])
        {
            TaskCount++; 
        }
        System.debug('Count: '+TaskCount);
        sObject Ref= CurrentAcctn[0].getSObjectType().newSObject(CurrentAcctn[0]);
        Ref.put('No_of_Tasks__c', TaskCount);
        Update(Ref);
    }    
    catch (DmlException e) 
    {
        System.debug('A DML exception has occurred: ' + e.getMessage());
    }
}
}