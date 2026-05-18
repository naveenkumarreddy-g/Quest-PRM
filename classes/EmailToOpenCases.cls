public class EmailToOpenCases {
    
    //LDW DSG441329 - CM: Customize E2CP to enable Reply-To-All feature for both EMEA and APJ - E2CP broke the "Send response to all recipients" option 
    //              on case auto-response notifications.  Their website says they can't fix it (https://customers.internetcreations.com/KnowledgeDetail?name=Include-Additional-Email-Addresses-on-Auto-Response-feature-does-not-work-with-Email-to-Case-Premium).
    //              Their solution for using Case Teams doesn't work because it implies that the To and CC recipients are all contacts or users in SFDC which isn't necessarily the case.
    //              So copying the logic for closed cases which already sends email to everyone on the To & CC.
    
    public static Messaging.SingleEmailMessage message;
    public static string templateName;
    
    @InvocableMethod(label='Email for Open Cases') 
    public Static void EmailToOpenCasessend(List<id> caseids) 
    {
        if (test.isRunningTest())
            createOpenEmail(caseIds);
        else
            createOpenEmail_Future(caseIds);
    }
    
    @future
    public static void createOpenEmail_Future(List<id> caseIds)
    {
        system.debug('*** ldw emailToOpenCase future method');
        createOpenEmail(caseIds);    
    }
    
    public static void createOpenEmail(List<id> caseIds)
    {
        //Need a contact to associate to the email even though we'll say below that it's not the recipient
        Contact con = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        
        list<Case> cases = [select id, casenumber, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id in :caseids];
        
        set<string> noAutoRepliesSet = EmailToCaseUtils.getNoAutoRepliesList_Open();
        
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
                EmailToCaseUtils.LogError(null, 'EmailToOpenCases', 'Sender ' + sender + ' is in the no auto replies list for case ' + c.casenumber);
            	continue;    
            }
            
            templateName = '';
            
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

            
            //Not all auto-reply lines are getting moved over here      
            if (c.recordtype.developername == 'OE_Order')
            {
                //LDW 7/31/18 DSG511944 moving EMEA Renewal Support from SS Renewal to OE Order, adding additional email
                if (sentTo.containsIgnoreCase('emearenewalssupport') || sentCC.containsIgnoreCase('emearenewalssupport'))
                {
                    templateName = 'EMEA Renewal Sales Support';
                }
                else if (sentTo.containsIgnoreCase('emeaquestorders') || sentCC.containsIgnoreCase('emeaquestorders'))
                {
                    templateName = 'EMEA Quest Orders';
                }
                else if (sentTo.containsIgnoreCase('emeapartner') || 
                         sentCC.containsIgnoreCase('emeapartner') ||                    
                         (sentTo.containsIgnoreCase('usagereports') && sentTo.containsIgnoreCase('legaldept')) ||
                         (sentCC.containsIgnoreCase('usagereports') && sentCC.containsIgnoreCase('legaldept'))
                        )
                {
                    templateName = 'EMEA Sales Support';
                }
                else if (sentTo.containsIgnoreCase('supplierformsemea') || sentCC.containsIgnoreCase('supplierformsemea'))
                {
                    templateName = 'EMEA Supplier Forms';
                }  
                //LDW 8/7/18 DSG524670 - Renewal sales support is now OE Order, uses default templates
                else    
                {
                    templateName = 'OE Order';
                }  
                
            }
            else if (c.recordtype.developername == 'OI_Order_Management')
            {
                if (sentTo.containsIgnoreCase('emeaorders') || sentCC.containsIgnoreCase('emeaorders'))
                {
                    templateName = 'OI Orders - EMEA';
                }
                else if (sentTo.containsIgnoreCase('apjorders') || sentCC.containsIgnoreCase('apjorders'))
                {
                    templateName = 'OI Orders - APJ';     
                } 
                else    
                {
                    templateName = 'OI Orders';
                }  
            }
            //LDW 4/14/22 CRMEHMT-543 - MSP Orders (set up like OE Order)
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
            //LDW CRMEHMT-1014 11/1/22 moving apjsalessupport to new record type
            else if (c.recordtype.developername == 'SS_OM_APJ')
            {
                templateName = 'APJ Sales Support';
            }
            else if (c.recordtype.developername == 'SS_Renewal')
            {
                //LDW 5/4/18 DSG501629 - changes for renewals team, Sales Support now has multiple inbound email addresses
                templateName = 'NAM Sales Operations';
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
            else if (c.recordtype.developername == 'Vendor_RFI_Record_Type')
            {
                if (sentTo.containsIgnoreCase('vendorprofiles') || sentCC.containsIgnoreCase('vendorprofiles'))
                {
                    templateName = 'Vendor Profiles'; 
                }
                else if (sentTo.containsIgnoreCase('rfi') || sentCC.containsIgnoreCase('rfi'))
                {
                    templateName = 'RFI'; 
                }
            }
            else if (c.recordtype.developername == 'OI_Vendor_RFI_Record_Type')
            {
                templateName = 'OI Vendor Profiles';
            }
            else if (c.recordtype.developername == 'Sales_Support')
            {
                //LDW 5/4/18 DSG501629 - changes for renewals team, Sales Support now has multiple inbound email addresses
                if (sentTo.containsIgnoreCase('customersupportrenewals') || sentCC.containsIgnoreCase('customersupportrenewals'))
                {
                    templateName = 'Customer Support Renewals';
                } 
                //CRMEHMT-1014 LDW 11/1/22 moving emea sales support from oe order to sales support
                else if ((sentTo.containsIgnoreCase('salessupport') && sentTo.containsIgnoreCase('emea')) ||
                         (sentCC.containsIgnoreCase('salessupport') && sentCC.containsIgnoreCase('emea')))
                {
                    templateName = 'EMEA Sales Support';
                }
                else
                {
                    templateName = 'Sales Support';
                }
            }
            else if (c.recordtype.developername == 'OI_Sales_Support')
            {
                templateName = 'OI Sales Support';
            }
            //LDW 5/3/18 DSG497881 - adding PSO logic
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
                    templateName = 'PSO Ops EMEA - OI';
                }
                else
                {
                    templateName = 'PSO Ops';
                }
            }
            //CRMEHMT-1094 - EMEA Rebills
            else if(c.recordtype.developername == 'Rebills')
            {
                if((c.E2CP__AdditionalTo__c != null && c.E2CP__AdditionalTo__c.containsIgnoreCase('RebillsRMA.EMEA')) || (c.E2CP__AdditionalCC__c != null && c.E2CP__AdditionalCC__c.containsIgnoreCase('RebillsRMA.EMEA')))
                {
                    templateName = 'EMEA Rebills';
                } else {
                    templateName = 'Rebills';
                }
            }
            else if (c.recordtype.developername == 'OI_Rebills')
            {
                if (sentTo.containsIgnoreCase('emearebills') || sentCC.containsIgnoreCase('emearebills'))
                {
                    templateName = 'OI Rebills - EMEA';
                } else if (sentTo.containsIgnoreCase('apjrebills') || sentCC.containsIgnoreCase('apjrebills'))
                {
                    templateName = 'OI Rebills - APJ';
                } else {
                    templateName = 'OI Rebills';
                }
            }
            //Added by Arun 11/30/18  - Products & Pricing Record Type
            else if (c.recordtype.developername == 'Products_Pricing_Record_Type')
            {
                templateName = 'Products and Pricing';
            }
            else if (c.recordtype.developername == 'OI_Products_and_Pricing')
            {
                templateName = 'OI Products and Pricing';
            }
            //LDW 11/5/18 DSG533553 - EDQ
            else if (c.recordtype.developername == 'EDQ_Record_Type')
            {
                if (sentTo.containsIgnoreCase('namelicensetransfer') || sentCC.containsIgnoreCase('namelicensetransfer'))
                {
                    templateName = 'EDQ - Transfer';
                }
                else if (sentTo.containsIgnoreCase('accounts_-_change') || sentCC.containsIgnoreCase('accounts_-_change'))
                {
                    templateName = 'EDQ - Change';
                }                
                else if (sentTo.containsIgnoreCase('po.b2b.edi.edk.web') || sentCC.containsIgnoreCase('po.b2b.edi.edk.web'))
                {
                    templateName = 'EDQ - EDI';
                }                
                else if (sentTo.containsIgnoreCase('dataqualitygroup') || sentCC.containsIgnoreCase('dataqualitygroup'))
                {
                    templateName = 'EDQ';
                }                          
                else    //starfire.newaccount
                {   
                    templateName = 'EDQ - New';
                }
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
            
            try {            
                if (templateName != null && templateName != '')
                {
                    E2CP_Open_Templates__c cs = E2CP_open_Templates__C.getValues(templatename);
                    EmailTemplate t = EmailToCaseUtils.getEmailTemplate(cs.Template_Name__c);                    
                    OrgWideEmailAddress e = EmailToCaseUtils.getFromEmailAddress(cs.From__c);    
                    sendEmail(con.id, t.id, c.id, e.id, c.suppliedEmail, sentTo, sentCC, cs.Reply_To__c);         
                }
            } catch(Exception ex)
            {
                //Catch the error, write it out to the ErrorLog__c object.  A new workflow will email developers
                EmailToCaseUtils.LogError(ex, 'EmailToOpenCases', 'Error procssing case ' + c.id);
            }
        }
    }
    
    public static void SendEmail(Id contactId, Id templateId, Id caseId, Id fromId, string origSender, string addtlTo, string addtlCC, string replyTo)
    {
        string to = origSender;
        string cc = '';
        Try 
        {
            //To is original sender plus everyone on the original "to" line
            if(addtlTo != null && addtlTo != '')
                to += ',' + addtlTo.replace(';',',');
            
            if (addtlCC != null && addtlTo != '')
                cc = addtlCC.replace(';',',');
            
            Messaging.reserveSingleEmailCapacity(1);
            message = new Messaging.SingleEmailMessage();
            message.setTargetObjectId(contactId);           //Quest Case Admin - not used (see next parameter)
            message.setTreatTargetObjectAsRecipient(false); //Don't send to the target
            message.setTemplateId(templateId);              //Email template
            message.setWhatId(caseId);                      //The case ID for merge fields
            message.setOrgWideEmailAddressId(fromId);       //The "from"
            if (replyTo != null && replyTo != '')
                message.setReplyTo(replyTo);
            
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
            
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { message });     
            
        } catch (Exception ex)
        {
            //Catch the error, write it out to the ErrorLog__c object.  A new workflow will email developers
            EmailToCaseUtils.LogError(ex, 'EmailToOpenCases', 'Error procssing case ' + caseId);
        }
    }
    
}