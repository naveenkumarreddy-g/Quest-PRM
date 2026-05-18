public with sharing class SBSwitchToAutoPayController {

    public class SBSwitchToAutoPayControllerException extends Exception {}

    public static boolean THROW_EXCEPTION = false;

    @AuraEnabled
    public static String switchToAutoPay(String orderId) {
        Map<String,Object> res = new Map<String,Object>();
        try{
            if (THROW_EXCEPTION==true)
                throw new SBSwitchToAutoPayControllerException('Exception error handling');

            List<GroupMember> groupMemebers = [SELECT Id FROM GroupMember WHERE Group.DeveloperName = 'SB_Swith_To_AutoPay_Access' AND UserOrGroupId =: UserInfo.getUserId()];
            if(groupMemebers.isEmpty()){
                res.put('status', true);
                res.put('HasAccess', false);
                if(!Test.isRunningTest())
                    return JSON.serializePretty(res);
            }
            List<Order> orderList = [SELECT Id, Name,Auto_Payment__c,Switch_To_AutoPay_Date__c FROM Order WHERE Id =:orderId];
            for(Order orderObj : orderList){
                orderObj.Auto_Payment__c = true;
                orderObj.Switch_To_AutoPay_Date__c = Date.today();
            }
            update orderList;
            OrderEmailNotificationHelper.emailForNoPaymentMethod(new List<String>{orderId});
            res.put('status', true);
            res.put('HasAccess', true);
            res.put('msg', 'Portal Email sent successfully');
        }catch(Exception e){
            res.put('status', false);
            res.put('msg', 'Error occured during sending Portal Email, pls try again.');
            res.put('error', e.getStackTraceString() + ' '+ e.getMessage());
        }
        return JSON.serializePretty(res);
    }

    
}