global class InactivateQuoteSched  implements Schedulable{
    global void execute(SchedulableContext SC)
        {
            InactivateQuoteBatch cb=new InactivateQuoteBatch();
            Database.executeBatch(cb,100);
        }
}