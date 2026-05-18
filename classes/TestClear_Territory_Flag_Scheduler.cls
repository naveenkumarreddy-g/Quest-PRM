@isTest (SEEALLDATA=False)
public class TestClear_Territory_Flag_Scheduler {

    public static testMethod void testschedule() {
   Test.StartTest();
  Clear_Territory_Flag_Scheduler testsche = new Clear_Territory_Flag_Scheduler();
  String sch = '0 5 1-23 * * ?';
   system.schedule('Test status Check', sch, testsche );
   Test.stopTest();
}
}