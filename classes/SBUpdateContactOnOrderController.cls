global without sharing class SBUpdateContactOnOrderController {
    
    class InitialContactnOrderValues{
        String orderId{set; get;}
        String endUserContactName{set; get;}
        String endUserContactEmail{set; get;}
        String endUserContact{set; get;}
        String billToContactName{set; get;}
        String billToContactEmail{set; get;}
        String billToContact{set; get;}
    }
    
	@AuraEnabled
    global static String getInitialContactnOrderValues(String objectId){
        String orderId = objectId;
        Id finalObjectId = Id.valueOf(objectId.trim());   
        if(finalObjectId.getSobjectType() == blng__Invoice__c.SObjectType){
            blng__Invoice__c inv = [SELECT Id, SB_Order__c FROM blng__Invoice__c WHERE Id = :objectId];
            orderId = inv.SB_Order__c;
        }
        Order order = [SELECT Id, Bill_To_Contact__c, Bill_To_Contact__r.Name, Bill_To_Contact__r.Local_First_Name__c , Bill_To_Contact__r.Email,
                       Bill_To_Contact__r.Local_Last_Name__c, End_User_Contact__c, End_User_Contact__r.Name, End_User_Contact__r.Local_First_Name__c , 
                       End_User_Contact__r.Local_Last_Name__c, End_User_Contact__r.Email FROM Order WHERE Id = :orderId];
        InitialContactnOrderValues resp = new InitialContactnOrderValues();
        resp.orderId = orderId;
        resp.endUserContactName = order.End_User_Contact__r.Name;
        if(String.isBlank(resp.endUserContactName)){
            resp.endUserContactName = order.End_User_Contact__r.Local_First_Name__c+' '+order.End_User_Contact__r.Local_Last_Name__c;
        }
        resp.endUserContactEmail = order.End_User_Contact__r.Email;
        resp.endUserContact = order.End_User_Contact__c;
        resp.billToContactName = order.Bill_To_Contact__r.Name;
        if(String.isBlank(resp.billToContactName)){
            resp.billToContactName = order.Bill_To_Contact__r.Local_First_Name__c+' '+order.Bill_To_Contact__r.Local_Last_Name__c;
        }
        resp.billToContactEmail = order.Bill_To_Contact__r.Email;
        resp.billToContact = order.Bill_To_Contact__c;
        return JSON.serialize(resp);
    }
    
    @AuraEnabled
    global static String updateSelectedValuesAndPublishUpdateEvent(String tabId, String objectId, 
                                                                   String billToContact, String endUserContact,
                                                                  String billToContactEmail, String endUserContactEmail){
        MaintenanceMode.BYPASS = true;                                                              
        Boolean shouldSendUpdateEvent = false;      
        Boolean shouldReSendInvoice = false;                                                                    
        String orderId = objectId;
        String invoiceId = '';
        Id finalObjectId = Id.valueOf(objectId.trim());   
        if(finalObjectId.getSobjectType() == blng__Invoice__c.SObjectType){
            blng__Invoice__c inv = [SELECT Id, SB_Order__c, blng__BillToContact__c FROM blng__Invoice__c WHERE Id = :objectId];
            orderId = inv.SB_Order__c;
            if(tabId == 'ChangeContact'){
                SBQQ.TriggerControl.disable();
                if(String.isNotBlank(billToContact)){
                    inv.blng__BillToContact__c = billToContact;
                    update inv;
                }
                SBQQ.TriggerControl.enable();
            }
        }
        if(tabId == 'ChangeContact'){                                                               
            SBQQ.TriggerControl.disable();
            Order ord = [SELECT Id, Bill_To_Contact__c, End_User_Contact__c FROM Order WHERE Id = :orderId];
            if(String.isNotBlank(billToContact)){
                ord.Bill_To_Contact__c = billToContact;
                ord.BillToContactId = billToContact;
                shouldSendUpdateEvent = true;
                if(finalObjectId.getSobjectType() == blng__Invoice__c.SObjectType){
                    shouldReSendInvoice = true;
                }
            }
            if(String.isNotBlank(endUserContact)){
                ord.End_User_Contact__c = endUserContact;
                shouldSendUpdateEvent = true;
            }
            ord.Bypass_Contact_Change_Validation__c = true;
            update ord;
            ord.Bypass_Contact_Change_Validation__c = false;
            update ord;
            SBQQ.TriggerControl.enable();
        }else{
            SBQQ.TriggerControl.disable();
            if(String.isNotBlank(billToContact) && String.isNotBlank(billToContactEmail)){
                Contact billToContactUpdate = new Contact(
                	Id = billToContact,
                    Email = billToContactEmail
                );
                update billToContactUpdate;
                shouldSendUpdateEvent = true;
                if(finalObjectId.getSobjectType() == blng__Invoice__c.SObjectType){
                    shouldReSendInvoice = true;
                }
            }
            if(String.isNotBlank(endUserContact) && String.isNotBlank(endUserContactEmail)){
                Contact endUserContactUpdate = new Contact(
                	Id = endUserContact,
                    Email = endUserContactEmail
                );
                update endUserContactUpdate;
                shouldSendUpdateEvent = true;
            }
            SBQQ.TriggerControl.enable();
        }
        MaintenanceMode.BYPASS = false;                                                                 
        if(shouldSendUpdateEvent){
        	SBUpdateProvisioningEventComponent.sendOutUpdateEventForOrder(orderId);
        }
        if(shouldReSendInvoice && !Test.isRunningTest()){
            SBCongaPDFAttachment.generateAndEmailInvoiceSync(new List<String>{objectId}, false);
        }                                                              
        return 'SUCCESS';
    }
}