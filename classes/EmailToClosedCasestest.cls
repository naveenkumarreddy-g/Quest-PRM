@istest(seealldata=true)
Public class EmailToClosedCasestest{

    
    public static void testCase(string templateName, string recordType, string fromAddr, string toAddr, string ccAddr, string changeStatus)
    {
        list<id> cselist = new list<id>();
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);

        if (template.cc__c == 'noreply@quest.com' || template.cc__c == 'noreply@oneidentity.com') 	//Changing CC to noreply for testing but then my validation fails.
        {
            template.cc__c = toaddr;
            update template;
        }

        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = changeStatus;
        update cse;
        
        cselist.add(cse.id);
        
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        
        Messaging.SingleEmailMessage message = EmailToClosedCases.message;        
        system.assert(EMailToClosedCases.templateName == templateName);     //It used the right template
        system.assert(listContains(message.toaddresses, routingEmail) || listContains(message.ccaddresses, routingEmail));  //Sent to/cc the routing email
        system.assert(listContains(message.toaddresses, fromAddr) || listContains(message.ccaddresses, fromAddr));  //Sent to/cc the original "from" address
        system.assert(listContains(message.toaddresses, toAddr) || listContains(message.ccaddresses, toAddr));      //sent to/cc the other "to" addresses
        system.assert(listContains(message.toaddresses, ccAddr) || listContains(message.ccaddresses, ccAddr));      //Sent to/cc the other "cc" addresses
        if (target.email != null && target.email != '')
            system.assert(!listContains(message.toaddresses, target.email) && !listContains(message.ccaddresses, target.email));
        
        test.stoptest();  
    }
    
    public static testMethod void test02_APJClosed()
    {
        string templateName = 'APJ Sales Support Closed';
        string recordType = 'SS/OM APJ';
        string toAddr = 'someone@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test04_EMEARenewalClosed()
    {
        string templateName = 'EMEA Renewal Sales Support Closed';
        string recordType = 'Order Management';
        string toAddr = 'emearenewalssupport@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test06_EMEASalesSupportClosed()
    {
        string templateName = 'EMEA Sales Support Closed';
        string recordType = 'Sales Support';
        string toAddr = 'emeasalessupport@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test08_EMEASupplierFormsClosed()
    {
        string templateName = 'EMEA Supplier Forms Closed';
        string recordType = 'Order Management';
        string toAddr = 'supplierformsemea@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test10_NAMRenewalClosed()
    {
        string templateName = 'OE Order Closed';
        string recordType = 'Order Management';
        string toAddr = 'someone@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test12_OEOrderClosed()
    {
        string templateName = 'OE Order Closed';
        string recordType = 'Order Management';
        string toAddr = 'someone@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test14_SalesSupportClosed()
    {
        string templateName = 'Sales Support Closed';
        string recordType = 'Sales Support';
        string toAddr = 'someone@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    //******************************************************************

    public static testMethod void test15_InvalidEmailTemplate()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'Sales Support Closed';
        string recordType = 'Sales Support';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        //Change the template
        template.Template_Name__c = 'Something that does not exist';
        update template;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        try {
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        } catch (Exception e)
        {
            system.assert(e.getmessage().contains('cannot find template with the name'));
        }
        finally
        {
            test.stoptest();  
        }
    }

    public static testMethod void test16_InvalidFromEmailAddress()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'Sales Support Closed';
        string recordType = 'Sales Support';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        //Change the from address
        template.From__c = 'something@somewhere.com';
        update template;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        try {
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        } catch (Exception e)
        {
            system.assert(e.getmessage().contains('cannot find email address with the name'));
        }
        finally
        {
            test.stoptest();  
        }
    }

    public static testMethod void test17_OtherRecordType()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'Sales Support Closed';
        string recordType = 'SPR Inquiry';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        
        Messaging.SingleEmailMessage message = EmailToClosedCases.message;        
        system.assert(message == null);     
        
        test.stoptest();  
    }
    
    public static testMethod void test18_RoutingEmailNotIncluded()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'Sales Support Closed';
        string recordType = 'Sales Support';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        cse.E2CP__AdditionalTo__c = toaddr;
        cse.E2CP__AdditionalCC__c = ccaddr;
        update cse;
        
        cselist.add(cse.id);
        
        try {
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        } catch (Exception e)
        {
            system.assert(e.getmessage().contains('cannot find email address with the name'));
        }
        finally
        {
            test.stoptest();  
        }
    }
    
    public static testMethod void test18_RoutingEmailNotIncluded2()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'Sales Support Closed';
        string recordType = 'Sales Support';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = '';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        cse.E2CP__AdditionalTo__c = toaddr;
        cse.E2CP__AdditionalCC__c = ccaddr;
        update cse;
        
        cselist.add(cse.id);
        
        try {
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        } catch (Exception e)
        {
            system.assert(e.getmessage().contains('cannot find email address with the name'));
        }
        finally
        {
            test.stoptest();  
        }
    }
        
    //******************************************************************

    public static testMethod void test19_toNoReply()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'EMEA Renewal Sales Support Closed';
        string recordType = 'Order Management';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'NOREPLY@Quest.COM; linnaekw@gmail.com; noREply@Quest.com';
        string ccAddr = 'linnae.knutson@cox.net; NOREPLY@quest.COM; linnae.wright@quest.com;';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, 
                        to_address__c, cc_address__c, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];           
        
        system.debug('*** ldw to is ' + cse.To_Address__c);
        system.debug('*** ldw cc is ' + cse.CC_Address__c);
        system.debug('*** ldw addtl to is ' + cse.E2CP__AdditionalTo__c);
        system.debug('*** ldw addtl cc is ' + cse.E2CP__AdditionalCC__c);
        system.debug('*** ldw changing status ');
        
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        
        Messaging.SingleEmailMessage message = EmailToClosedCases.message;        
        system.assert(!listContains(message.toaddresses, 'noreply@quest.com') && !listContains(message.ccaddresses, 'noreply@quest.com'));  
        
        test.stoptest();  
    }
    
    public static testMethod void test19b_toNoReply()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'OI EMEA Orders Closed';
        string recordType = 'OI Order Management';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'NOREPLY@oneidentity.COM; linnaekw@gmail.com; noREply@oneidentity.com';
        string ccAddr = 'linnae.knutson@cox.net; NOREPLY@oneidentity.COM; linnae.wright@quest.com;';
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, 
                        to_address__c, cc_address__c, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];           
        
        system.debug('*** ldw to is ' + cse.To_Address__c);
        system.debug('*** ldw cc is ' + cse.CC_Address__c);
        system.debug('*** ldw addtl to is ' + cse.E2CP__AdditionalTo__c);
        system.debug('*** ldw addtl cc is ' + cse.E2CP__AdditionalCC__c);
        system.debug('*** ldw changing status ');
        
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        
        Messaging.SingleEmailMessage message = EmailToClosedCases.message;        
        system.assert(!listContains(message.toaddresses, 'noreply'));  
        
        test.stoptest();  
    }


    public static testMethod void test_AR_CashApps()
    {
        string templateName = 'Cash Apps';
        string recordType = 'Cash Apps Credit Debit';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'cashapps.amer@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    } 
    
    public static testMethod void test_AR_CreditDebit()
    {
        string templateName = 'Credit Debit Requests';
        string recordType = 'Cash Apps Credit Debit';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'credit-debit.requests@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    } 
    
    public static testMethod void test_AR_OnlineBilling()
    {
        string templateName = 'Online Billing';
        string recordType = 'Online Billing';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'onlinebilling@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    } 
    
    public static testMethod void test_NoReplyList()
    {
        list<id> cselist = new list<id>();

        string templateName = 'Cash Apps';
        string recordType = 'Cash Apps Credit Debit';
        string fromAddr = 'linnaekw@gmail.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        
        E2CP_No_Auto_Replies__c x = new E2CP_No_Auto_Replies__c(name = 'LINNAEKW@GMAIL.COM', email_address__c = 'LINNAEKW@GMAIL.COM', skip_open__c = true, skip_closed__c = true);
		insert x;
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        
        Messaging.SingleEmailMessage message = EmailToClosedCases.message;        
        
        test.stoptest();  

        system.assert(message == null);     
    }
    
    public static testMethod void test_NoReplyList2()
    {
        list<id> cselist = new list<id>();
        
        string templateName = 'Cash Apps';
        string recordType = 'Cash Apps Credit Debit';
        string fromAddr = 'someone@somewhere.com';
        string toAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        
        E2CP_No_Auto_Replies__c x = new E2CP_No_Auto_Replies__c(name = 'LINNAEKW@GMAIL.COM', email_address__c = 'LINNAEKW@GMAIL.COM', skip_open__c = true, skip_closed__c = true);
		insert x;
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);
        string routingEmail = template.CC__c;
        
        test.starttest();
        case cse = createCase(recordType, fromAddr, toAddr, routingEmail, ccAddr , 'New');
        
        cse =  [select id, status, accountid, po_number__c, quote_number__c, order_value__c, currencyisocode, recordtype.developername, suppliedEmail, E2CP__AdditionalTo__c, E2CP__AdditionalCC__c from case where id = :cse.id];
        cse.status = 'Closed';
        update cse;
        
        cselist.add(cse.id);
        
        EmailToClosedCases.EmailToClosedCasessend(cselist); 
        
        Messaging.SingleEmailMessage message = EmailToClosedCases.message;        
        
        test.stoptest();  

        system.assert(!listContains(message.toaddresses, 'linnaekw@gmail.com'));   
    }
    
    //******************************************************************
    
    private static Case createCase(string recordType, string suppliedEmail, string toAddress, string routingEmail, string ccAddress, string status)
    {
        recordtype re = [select id,name from recordtype where name=:recordType and sobjecttype ='Case' limit 1];
        account a = [select id,name from account limit 1];
        
        Case cse = new Case();
        cse.suppliedemail = suppliedEmail;
        
        if (toAddress != null && toAddress != '')
            cse.To_Address__c = toAddress + ';' + routingEmail; 
        else
            cse.To_Address__c = routingEmail;
        
        cse.cc_address__C = ccAddress;
        cse.E2CP__AdditionalTo__c = cse.suppliedEmail + '; ' + cse.To_Address__c;
        cse.E2CP__AdditionalCC__c = cse.CC_Address__c;
        cse.recordtypeid=re.id;
        cse.status = status;
        cse.accountid = a.id;
        cse.PO_Number__c = 'SPR';
        cse.quote_number__C = 'Check';
        cse.order_value__C = 23;   
        cse.CurrencyIsoCode = 'USD';
        
        if (recordType == 'PSO Ops')
            cse.Type = 'Order';
        
        insert cse;
        
        return cse;           
    }
    
    private static Boolean listContains(string[] source, string target) {
        for (string s : source)
        {
            if (s.containsignorecase(target))
                return true;
        } 
        
        return false;
    }    
}