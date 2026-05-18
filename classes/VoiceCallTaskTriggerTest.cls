@isTest
public class VoiceCallTaskTriggerTest {
public static TestMethod void testVoiceTaskUpdate(){
	Task testTask = new Task(Subject='Test Subject 2', OwnerId = UserInfo.getUserId(),CallType='Outbound', TaskSubtype='Call', RecordTypeId=schema.sObjectType.Task.getRecordTypeInfosByName().get('Default Task Record Type').getRecordTypeId());
	insert testTask;
	List<CallCenter> TestCenter=[select id,InternalName, CustomSettings, AdapterUrl, Name, Version  from CallCenter] ;   
	VoiceCall TestVoice= new VoiceCall(ActivityId=testTask.id, OwnerId = UserInfo.getUserId(), VendorType= 'ContactCenter', CallCenterId= TestCenter[0].id,
                                  CallStartDateTime=DateTime.now(), CallEndDateTime=DateTime.now().addMinutes(1), FromPhoneNumber='+19999999999', ToPhoneNumber='+11111111111', CallType='Outbound');
	insert TestVoice;
	Test.startTest();
	VoiceCall UpdVoice = new VoiceCall(id=TestVoice.id, CallResolution='Left Voicemail', Description='Test Call') ;
	update UpdVoice;
	Test.stopTest();   
    }
 }