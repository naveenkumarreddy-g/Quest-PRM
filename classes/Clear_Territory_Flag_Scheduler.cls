global class Clear_Territory_Flag_Scheduler implements Schedulable {
    
      global void execute(SchedulableContext c){
        Clear_Territory_Flag_Batch cb=new Clear_Territory_Flag_Batch();
        Database.executeBatch(cb,100);
   }
}