trigger TaskDelete on Task (before delete) {
    /*List<Task> lstTaskNottoDelete = new List<Task>();
    List<Task> lstTasktoDelete = new List<Task>(); 
    for (Task t: Trigger.old)
    {
        
        string recordid = t.RecordTypeId;
        
        if(recordid.startsWith('01230000000v9sY'))
        { 
            if(Userinfo.getProfileId()=='00e30000001bAPj' || Userinfo.getProfileID()=='00e30000001HX7V'||Userinfo.getProfileId()=='00e30000001HX7VAAW' || Userinfo.getProfileID()=='00e30000001HX7VAAW')
            {           
                lstTasktodelete.add(t);         
            }
            else
            {
                t.addError('Insufficient rights to delete "Lead for Contacts" Task record.');
                lstTaskNottoDelete.add(t);          
            }
        }
    }*/
}