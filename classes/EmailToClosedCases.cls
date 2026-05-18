public class EmailToClosedCases {
    
    // Test Classes:  EmailToClosedCasesTest & EmailToClosedCasesTest_2.  Too many methods to run without timing out, so split.
    
    public static Messaging.SingleEmailMessage message;
    public static string templateName;
    
    @InvocableMethod(label='Email for Closed Cases')
    public Static void EmailToClosedCasessend(List<id> caseids) 
    {
        templateName = '';
        
        //Need a contact to associate to the email even though we'll say below that it's not the recipient
        Contact con = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        
        list<Case> cases = [select id, casenumber, status, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id in :caseids];
        
        set<string> noAutoRepliesSet = EmailToCaseUtils.getNoAutoRepliesList_Closed();
        
        for(case c:cases)
        { 
            //Check if original sender is in our "no auto replies" list.  Some senders create email loop with their auto replies
            //and we need to be able to stop it on our end.  E2CP settings can prevent case creation for an email or domain
            //but we want the case created.  We don't want to turn off auto replies for the entire record set by removing their 
            //code below.  We need option to be selective for those problem senders.
            string sender = c.suppliedEmail;
            if (!string.isblank(sender) && noAutoRepliesSet.contains(sender.toLowerCase()))
            {
                //Skip this one
                EmailToCaseUtils.LogError(null, 'EmailToClosedCases', 'Sender ' + sender + ' is in the no auto replies list for case ' + c.casenumber);
            	continue;    
            }
            
            //We need to send the email to everyone on the original inbound email.  We can't use the To & CC because those change with every 
            //email sent.  And rather than sending "to" the routed email address they can CC, so check both.  The "From" in the original code
            //is "label.Order_Entry_Email" which is now set in the Custom Settings for E2Cated when one component references another component, permission, or preference, which must exist for the component to be valid. The components listed below have dependencies. In addition, the object-level operational scope, that is, the data manipulation language (DML) operations contained in an Apex script on an object, is also listed. To see field-level detail of the operational scope, click Fields next to name of an object.P closed emails.
            string sentTo = '';
            string sentCC = '';
            if (c.E2CP__AdditionalTo__c != null && c.E2CP__AdditionalTo__c != '' && c.E2CP__AdditionalTo__c.indexof('@') > 0)
            {
                sentTo = c.E2CP__AdditionalTo__c;
            } 
            if (c.E2CP__AdditionalCC__c != null && c.E2CP__AdditionalCC__c != '' && c.E2CP__AdditionalCC__c.indexof('@') > 0)
            {
                sentCC = c.E2CP__AdditionalCC__c;
            }
            
            system.debug('*** ldw record type is ' + c.recordtype.developername);
            system.debug('*** ldw addtl to is ' + sentTo);
            system.debug('*** ldw addtl cc is ' + sentCC);
            
            //Strip problem emails out of remainder to/cc as well
            if (!string.isblank(sentTo))
                sentTo = EmailToCaseUtils.removeNoAutoReply(sentTo, noAutoRepliesSet);
            if (!string.isblank(sentCC))
                sentCC = EmailToCaseUtils.removeNoAutoReply(sentCC, noAutoRepliesSet);            

            system.debug('*** ldw addtl to is (after) ' + sentTo);
            system.debug('*** ldw addtl cc is (after) ' + sentCC);
            
            if (c.recordtype.developername == 'SS_Renewal')
            { 
                //LDW 5/4/18 DSG501629 - changes for renewals team, Sales Support now has multiple inbound email addresses
                if (sentTo.containsIgnoreCase('assetmanagement') || sentCC.containsIgnoreCase('assetmanagement'))  
                {
                    templateName = 'NAM Sales Operations'; 
                }
            }
            else if (c.recordtype.developername == 'OI_Deal_Registration')
            {
                if (sentTo.containsIgnoreCase('extensions') || sentCC.containsIgnoreCase('extensions'))
                {
                    templateName = 'OI Deal Registration Extensions'; 
                }
                else
                {
                    templateName = 'OI Deal Registration';
                }
            }
            //LDW 10/3/22 CRMEHMT-737 moving Vendor Profiles & RFI to their own record type (originally done as DSG524670)
            if (c.recordtype.developername == 'Vendor_RFI_Record_Type')
            {
                if (sentTo.containsIgnoreCase('vendorprofiles') || sentCC.containsIgnoreCase('vendorprofiles'))
                {
                    templateName = 'Vendor Profiles Closed'; 
                }
                else if (sentTo.containsIgnoreCase('rfi') || sentCC.containsIgnoreCase('rfi'))
                {
                    templateName = 'RFI Closed'; 
                }
            }
            else if (c.recordtype.developername == 'OI_Vendor_RFI_Record_Type')
            {
                templateName = 'OI Vendor Profiles Closed';
            }
            else if (c.recordtype.developername == 'Sales_Support')
            {
                //LDW 5/4/18 DSG501629 - changes for renewals team, Sales Support now has multiple inbound email addresses
                if (sentTo.containsignorecase('customersupportrenewals') || sentCC.containsignorecase('customersupportrenewals'))
                {
                    templateName = 'Customer Support Renewals';
                }
                //LDW 8/7/18 DSG524670 - changing sales@quest.com
                else if (sentTo.containsignorecase('sales.quest') || sentCC.containsignorecase('sales.quest') ||
                         sentTo.containsignorecase('sales@quest') || sentCC.containsignorecase('sales@quest'))
                {
                    templateName = 'Sales Support Closed - Sales';
                }
                //CRMEHMT-1014 LDW 11/1/22 moving emea sales support from oe order to sales support
                else if ((sentTo.containsIgnoreCase('salessupport') && sentTo.containsIgnoreCase('emea')) ||
                         (sentCC.containsIgnoreCase('salessupport') && sentCC.containsIgnoreCase('emea')))
                {
                    //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'EMEA Sales Support Auto Ordered';
                    //else
                        templateName = 'EMEA Sales Support Closed';
                }
                else        //QuestSalesSupport
                {
                    //Taking the place of OE_Inquiry, does not have an auto-order template (never did, won't in the future)
                    templateName = 'Sales Support Closed';
                }
            }
            else if (c.recordtype.developername == 'OI_Sales_Support')
            {
                templateName = 'OI Sales Support Closed';
            }
            else if (c.recordtype.developername == 'OE_Order')
            {
                //LDW 7/31/18 DSG511944 moving EMEA Renewal Support from SS Renewal to OE Order, adding additional email
                if (sentTo.containsIgnoreCase('emearenewalssupport') || sentCC.containsIgnoreCase('emearenewalssupport'))
                {              
                    //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'EMEA Renewal Sales Support Auto Order';
                    //else
                        templateName = 'EMEA Renewal Sales Support Closed';              
                }
                else if (sentTo.containsIgnoreCase('emeaquestorders') || sentCC.containsIgnoreCase('emeaquestorders'))
                {
                    //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'EMEA Quest Orders Auto Order';
                    //else
                        templateName = 'EMEA Quest Orders Closed';     
                }
                else if (sentTo.containsIgnoreCase('emeapartner') || 
                         sentCC.containsIgnoreCase('emeapartner') ||                    
                         (sentTo.containsIgnoreCase('usagereports') && sentTo.containsIgnoreCase('legaldept')) ||
                         (sentCC.containsIgnoreCase('usagereports') && sentCC.containsIgnoreCase('legaldept'))
                        )
                {
                    //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'EMEA Sales Support Auto Ordered';
                    //else
                        templateName = 'EMEA Sales Support Closed';
                }
                else if (sentTo.containsIgnoreCase('supplierformsemea') || sentCC.containsIgnoreCase('supplierformsemea'))
                {
                    //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'EMEA Supplier Forms Auto Ordered';  
                    //else
                        templateName ='EMEA Supplier Forms Closed';  
                }  
                //LDW 8/7/18 DSG524670 - Renewal sales support is now OE Order, just use the default templates.
                else
                {
                    //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'OE Order Auto Ordered';
                    //else
                        templateName = 'OE Order Closed';
                }  
            }
            else if (c.recordtype.developername == 'OI_Order_Management')
            {
                if (sentTo.containsIgnoreCase('emeaorders') || sentCC.containsIgnoreCase('emeaorders'))
                {
                    templateName = 'OI EMEA Orders Closed';     
                }       
                else if (sentTo.containsIgnoreCase('apjorders') || sentCC.containsIgnoreCase('apjorders'))
                {
                    templateName = 'OI APJ Orders Closed';     
                }  
                else
                {
                    templateName = 'OI Orders Closed';
                } 
            }
            //LDW CRMEHMT-1014 11/1/22 moving apjsalessupport to new record type
            if (c.recordtype.developername == 'SS_OM_APJ')
            {
                //if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                //    templateName = 'APJ Sales Support Auto Ordered';
                //else
                    templateName = 'APJ Sales Support Closed';
            }  
            //LDW 4/14/22 CRMEHMT-543 - MSP Orders (set up like OE Order) ** not sure if we're using auto order vs. closed or not
            else if (c.recordtype.developername == 'MSP_Order')
            {
                templateName = 'MSP Global Sales Support';
            }
            else if (c.recordtype.developername == 'OI_MSP_Order')
            {
                templateName = 'OI MSP Global Sales Support';
            }            
            //LDW 9/30/22 CRMEHMT-961 - Scheduling (was FSL)
            else if (c.recordtype.developername == 'FSL_Scheduling')
            {
                templateName = 'Scheduling';
            }
            //LDW 10/18/22 CRMEHMT-1013 partner ops / partner circle
            else if (c.recordtype.developername == 'Partner_Ops')
            {
                templateName = 'Partner Circle';
            }
            else if (c.recordtype.developername == 'OI_Partner_Circle')
            {
                templateName = 'OI Partner Circle';
            }            
            //LDW 5/2/18 DSG497881 - adding logic for PSO Ops team
            else if (c.recordtype.developername == 'PSO_Ops')
            {
                //LDW 12/3/2019 SFDC-25 - adding in additional emails for APJ & EMEA PSO Ops
                if (sentTo.containsIgnoreCase('ps.apj.coordinator') || sentCC.containsIgnoreCase('ps.apj.coordinator'))
                {
                    templateName = 'PSO Ops APJ';
                }
                else if (sentTo.containsIgnoreCase('psoemea.coordinators') || sentCC.containsIgnoreCase('psoemea.coordinators'))
                {
                    templateName = 'PSO Ops EMEA';
                }
                else if (sentTo.containsIgnoreCase('oneidentity.pso.emea.admin') || sentCC.containsIgnoreCase('oneidentity.pso.emea.admin'))
                {
                    templateName = 'PSO Ops EMEA OI';
                }
                else
                {
                    templateName = 'PSO Ops';
                }
                
                if (c.status == 'Sent To AP')
                {
                    templateName += ' Sent to AP';
                }
                else if (c.status == 'Closed - Send Response')
                {
                    templateName += ' Closed';
                }
            }
            //LDW 8/7/18 DSG524670 - Rebills
            else if (c.recordtype.developername == 'Rebills')
            {
                if((c.E2CP__AdditionalTo__c != null && c.E2CP__AdditionalTo__c.containsIgnoreCase('RebillsRMA.EMEA')) || (c.E2CP__AdditionalCC__c != null && c.E2CP__AdditionalCC__c.containsIgnoreCase('RebillsRMA.EMEA'))){
                    templateName = 'EMEA Rebills';
                }
                else if (sentTo.containsIgnoreCase('rebills') || sentCC.containsIgnoreCase('rebills'))
                {
                    //if (c.status == 'Closed')
                        templateName = 'Rebills Closed';
                    //else if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'Rebills Auto Order';
                } 
                else  //product returns
                {
                    //if (c.status == 'Closed')
                        templateName = 'Rebills Closed - Returns';
                    //else if (c.status == 'Auto Ordered')	<-- record type doesn't have auto ordered as a status
                    //    templateName = 'Rebills Auto Order - Returns';
                }          
            }
            else if (c.recordtype.developername == 'OI_Rebills')
            {
                if(sentTo.containsIgnoreCase('emearebills') || sentCC.containsIgnoreCase('emearebills')){
                    templateName = 'OI EMEA Rebills';
                }
                else if(sentTo.containsIgnoreCase('apjrebills') || sentCC.containsIgnoreCase('apjrebills')){
                    templateName = 'OI APJ Rebills Closed';
                }
                else 
                {
                    templateName = 'OI Rebills Closed';
                } 
            }
            //LDW 11/5/18 DSG533553 - EDQ
            else if (c.recordtype.developername == 'EDQ_Record_Type')
            {
                if (sentTo.containsIgnoreCase('namelicensetransfer') || sentCC.containsIgnoreCase('namelicensetransfer'))
                {
                    templateName = 'EDQ Closed Case - Transfer';   
                }
                else if (sentTo.containsIgnoreCase('accounts_-_change') || sentCC.containsIgnoreCase('accounts_-_change'))
                {
                    templateName = 'EDQ Closed Case - Change';   
                }                
                else if (sentTo.containsIgnoreCase('po.b2b.edi.edk.web') || sentCC.containsIgnoreCase('po.b2b.edi.edk.web'))
                {
                    templateName = 'EDQ Closed Case - EDI';   
                }                
                else if (sentTo.containsIgnoreCase('dataqualitygroup') || sentCC.containsIgnoreCase('dataqualitygroup'))
                {
                    templateName = 'EDQ Closed Case';
                }
                else    //starfire.newaccount
                {   
                    templateName = 'EDQ Closed Case - New';   
                }                
            } //P&P added by Arun on 30/11/18
            else if (c.recordtype.developername == 'Products_Pricing_Record_Type')
            {
                templateName = 'Products and Pricing';
            }
            else if (c.recordtype.developername == 'OI_Products_and_Pricing')
            {
                templateName = 'OI Products and Pricing';  
            }
            else if (c.recordtype.developername == 'OI_Accounts_Receivable')
            {
                templateName = 'OI Accounts Receivable';
            }
            else if (c.recordtype.developername == 'Cash_Apps_Credit_Debit')
            {
                if (sentTo.containsIgnoreCase('cashapps') || sentCC.containsIgnoreCase('cashapps'))
                    templateName = 'Cash Apps';  
                else
                    templateName = 'Credit Debit Requests';
            }   
            else if (c.recordtype.developername == 'Online_Billing')
            {
                templateName = 'Online Billing';
            }      
            
            //Send the email
            try {
                if (templateName != null && templateName != '')
                {
                    E2CP_Closed_Templates__c cs = E2CP_Closed_Templates__C.getValues(templateName);
                    EmailTemplate t = EmailToCaseUtils.getEmailTemplate(cs.Template_Name__c);
                    OrgWideEmailAddress e = EmailToCaseUtils.getFromEmailAddress(cs.From__c);  
                    sendEmail(con.id, t.id, c.id, e.id, c.suppliedEmail, sentTo, sentCC, cs.cc__c); 
                }
            } catch(Exception ex)
            {
                //Catch the error, write it out to the ErrorLog__c object.  A new workflow will email developers
                EmailToCaseUtils.LogError(ex, 'EmailToOpenCases', 'Error procssing case ' + c.id);
            }
        }
    }
    
    private static void SendEmail(Id contactId, Id templateId, Id caseId, Id fromId, string origSender, string addtlTo, string addtlCC, string routingAddr)
    {
        string to = '';      
        string cc = '';      
        
        //"to" in the original code was just the supplied email, the original sender of the email that created the case.  The additional
        //addresses in that email's "to" were never copied on the closed notification.  Just cc_address__c.  Per Corie this should send
        //to everyone in the additional To and additional CC fields, which includes the original sender, people from the to and cc, and
        //the routing address.
        
        //CC should be anyone from the original "to" plus the original "cc"
        if(addtlTo != null && addtlTo != '')
            to = addtlTo.replace(';',',');
        
        if (addtlCC != null && addtlCC != '')
            cc = addtlCC.replace(';',',');
        
        to = to.trim();
        cc = cc.trim();
        
        //Make sure the routed address is there
        if (!to.containsIgnoreCase(routingAddr) && !cc.containsIgnoreCase(routingAddr))
        {
            if (cc == '') 
                cc = routingAddr;
            else if (cc.endsWith(','))
                cc += routingAddr;
            else
                cc += ', ' + routingAddr;
        }
        
        //Send the email        
        Messaging.reserveSingleEmailCapacity(1);
        message = new Messaging.SingleEmailMessage();
        message.setTargetObjectId(contactId);      //Quest Case Admin - not used (see next parameter)
        message.setTreatTargetObjectAsRecipient(false);  //Don't send to the target
        message.setTemplateId(templateId);        //Email template
        message.setWhatId(caseId);            //The case ID for merge fields
        message.setOrgWideEmailAddressId(fromId);    //The "from"
        
        //To & CC
        if (to != null && to != '')
        {  
            string[] toAdd = EmailToCaseUtils.removeNoReply(to.split(',',0));
            message.toaddresses = toAdd;
            system.debug('*** ldw to should be ' + toAdd);
        }
        if (cc != null && cc != '')
        {
            String[] ccAdd = EmailToCaseUtils.removeNoReply(cc.split(',',0));
            message.ccaddresses = ccAdd;
            system.debug('*** ldw cc should be ' + ccAdd);
        }
        
        system.debug('*** ldw message is ' + message);
        
        Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message });       
        if (!Test.isRunningTest())
        {
            if (results[0].success) {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: '
                             + results[0].errors[0].message);
            }
        }        
    }
}