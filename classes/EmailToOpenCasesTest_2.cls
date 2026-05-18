@istest(seealldata=true)
//This has to be seeAllData=true so I can use the existing email templates and check that the mapping in the custom settings is correct
//
Public class EmailToOpenCasesTest_2{
    
    private static Case createCase(string fromAddress, string toAddress, string ccAddress, string recordType)
    {
        system.debug('current user: ' + userinfo.getName() + ' ' + userinfo.getUserId());   
        
        list<id> cselist = new list<id>();
        contact con = [select id,name from contact limit 1];
        recordtype re=[select id,name from recordtype where name= :recordType and sobjecttype ='Case' limit 1];
        
        Case cse=new Case();
        cse.Contactid= con.id;
        cse.Claim_Resubmission_Date__c=system.today();
        cse.po_number__C = 'SPR';
        cse.quote_number__C = 'Check';
        cse.order_value__C =23;
        cse.Claimed_Rebate_Amount__c=900;
        cse.suppliedemail = fromAddress;
        
        cse.To_Address__c = toAddress;  
        cse.E2CP__AdditionalTo__c = toAddress;  
        cse.cc_address__C = ccAddress;
        cse.E2CP__AdditionalCC__c = ccAddress;
        
        if (recordType == 'PSO Ops')
            cse.Type = 'Order';
        
        // cse.Rebate_Status__c='New';
        cse.recordtypeid=re.id;
        cse.status='New';
        cse.Credit_Memo_Debit_Memo_Check_Number__c = '1234';
        insert cse;
        
        return cse;
    }
    
    public static Messaging.SingleEmailMessage testCase(string frm, string to, string cc, string rt, string bodyCheck, string templateCheck)
    {
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);
        
        if (string.isNotEmpty(frm)) system.assert(listContains(message.toaddresses, frm));
        if (string.isNotEmpty(to)) system.assert(listContains(message.toaddresses, to));
        if (string.isNotEmpty(cc)) 
            system.assert(listContains(message.ccaddresses, cc));
        else 
            system.assert(message.ccaddresses == null);
        if (string.isNotEmpty(bodyCheck)) 
        {
            if (bodyCheck.left(1) == '!')
                system.assert(!message.plainTextBody.contains(bodyCheck));
            else
                system.assert(message.plainTextBody.contains(bodyCheck), 'body check does not contain ' + bodyCheck);
        }
        if (string.isNotEmpty(templateCheck)) system.assert(EmailToOpenCases.templateName == templateCheck);

        test.stoptest();  
        return message;
    }
    
    // *************** ONE IDENTITY ***************
    
    public static testMethod void test40_OI_namorders()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'namorders.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Order Management';
        string bodyCheck = 'order submission';
        string templateCheck = 'OI Orders';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test40_OI_emeaorders()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'emeaorders.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Order Management';
        string bodyCheck = 'Order Management EMEA';
        string templateCheck = 'OI Orders - EMEA';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }  
    public static testMethod void test40_OI_apjorders()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'apjorders.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Order Management';
        string bodyCheck = 'order submission';
        string templateCheck = 'OI Orders - APJ';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }  
    public static testMethod void test41_OI_vendorprofiles()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'vendorprofiles.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Vendor-RFI Record Type';
        string bodyCheck = 'Vendor Profiles';
        string templateCheck = 'OI Vendor Profiles';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }   
    public static testMethod void test42_OI_namrebills()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'namrebills.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Rebills';
        string bodyCheck = 'Rebill/Return AMER';
        string templateCheck = 'OI Rebills';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test42_OI_apjrebills()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'apjrebills.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Rebills';
        string bodyCheck = 'APJ Rebills & Returns';
        string templateCheck = 'OI Rebills - APJ';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }   
    public static testMethod void test42_OI_emearebills()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'emearebills.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Rebills';
        string bodyCheck = 'EMEA Rebills & Returns';
        string templateCheck = 'OI Rebills - EMEA';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }  
    public static testMethod void test43_OI_salessupport()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'salessupport.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Sales Support';
        string bodyCheck = 'inquiry';
        string templateCheck = 'OI Sales Support';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test44_OI_AR()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'accountsreceivable.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Accounts Receivable';
        string bodyCheck = 'inquiry';
        string templateCheck = 'OI Accounts Receivable';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test45_OI_PnP()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'skumanagement.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Products and Pricing';
        string bodyCheck = 'SKU Management';
        string templateCheck = 'OI Products and Pricing';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test46_OI_PartnerCircle()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'partnercircle.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Partner Circle';
        string bodyCheck = 'Partner Circle Team';
        string templateCheck = 'OI Partner Circle';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test47_OI_DealReg()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'dealregistration.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Deal Registration';
        string bodyCheck = 'NAM Sales Operations';
        string templateCheck = 'OI Deal Registration';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test47_OI_DealReg2()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'deal_registration_extensions.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI Deal Registration';
        string bodyCheck = 'NAM Sales Operations';
        string templateCheck = 'OI Deal Registration Extensions';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test48_OI_MSP()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'serviceproviderorders.oneidentity@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'OI MSP Order';
        string bodyCheck = 'MSP Global Sales Support';
        string templateCheck = 'OI MSP Global Sales Support';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    public static testMethod void test49_AR_CashApps()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'cashApps.AMER@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Cash Apps Credit Debit';
        string bodyCheck = 'We have received your inquiry';
        string templateCheck = 'Cash Apps';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }     
    public static testMethod void test49_AR_CreditDebit()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'credit-debit.requests@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Cash Apps Credit Debit';
        string bodyCheck = 'We have received your inquiry';
        string templateCheck = 'Credit Debit Requests';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }     
    public static testMethod void test49_AR_OnlineBilling()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'onlinebilling@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Online Billing';
        string bodyCheck = 'We have received your inquiry';
        string templateCheck = 'Online Billing';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }  
    
    // ********************************************
    
    
    // ---------------------------------------------------------------------------------------
    
    public static testMethod void test17_InvalidTemplate()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'salessupportemea.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';

        E2CP_Open_Templates__c cs = [select id, name, template_name__c, from__c, reply_to__c from E2CP_Open_Templates__c where name = 'EMEA Sales Support' limit 1];        
        cs.template_name__c = 'Something invalid';
        update cs;
        
        try {
            test.startTest();
            
            //Create the case & send the open email
            case c = createCase(frm, to, cc, rt);
            EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
            
            //Validate - (check flags, subject, cc for OE mailbox, body)
            Messaging.SingleEmailMessage message = EmailToOpenCases.message;
            system.debug('*** msg is ' + message);
            
        } catch (Exception e)
        {
            system.assert(e.getMessage().contains('cannot find template with the name'));    
        } 
        finally 
        {
            test.stoptest();     
        }
    }   
    
    public static testMethod void test18_InvalidOrgWideAddress()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'salessupportemea.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';

        E2CP_Open_Templates__c cs = [select id, name, template_name__c, from__c, reply_to__c from E2CP_Open_Templates__c where name = 'EMEA Sales Support' limit 1];        
        cs.From__c = 'Something@invalid.com';
        update cs;
        
        try {
            test.startTest();
            
            //Create the case & send the open email
            case c = createCase(frm, to, cc, rt);
            EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
            
            //Validate - (check flags, subject, cc for OE mailbox, body)
            Messaging.SingleEmailMessage message = EmailToOpenCases.message;
            system.debug('*** msg is ' + message);
            
        } catch (Exception e)
        {
            system.assert(e.getMessage().contains('cannot find email address with the name'));    
        } 
        finally 
        {
            test.stoptest();     
        }
    }   
    
    // ---------------------------------------------------------------------------------------

    public static testMethod void test00_errorNoToCC()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'products&pricing.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Products & Pricing Record Type';
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);

        system.assert(message != null, 'Message shouldn\'t be null');
        system.assert(listContains(message.toaddresses, frm));
        system.assert(listContains(message.toaddresses, to));
        system.assert(listContains(message.ccaddresses, cc));
        system.assert(message.plainTextBody.contains('SKU Management'));
        system.assert(EmailToOpenCases.templateName == 'Products and Pricing');
        
        //Try causing an error
        EmailToOpenCases.SendEmail(message.getTargetObjectId(), message.getTemplateId(), message.getWhatId(), null, null, null, null, null);
        boolean bFound = false;
        for (errorlog__c e : [select id, source__c, description__c, createddate from errorLog__c 
                              where source__c like 'EmailToOpenCases'])
        {
            system.debug('*** ldw ' + e);
            bFound = true;
        }
        system.assert(bFound == true, 'Should have had an error written out');
        
        test.stoptest();     
    } 
    
    public static testMethod void test00_errorInvalidCustomSetting()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'products&pricing.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Products & Pricing Record Type';
        
        E2CP_Open_Templates__c cs = E2CP_open_Templates__C.getValues('Products and Pricing');
        cs.name += 'error';
        update cs;
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);

        system.assert(message == null, 'Message is null');
        
        //Try causing an error
        boolean bFound = false;
        string theID = '%' + c.id + '%';
        for (errorlog__c e : [select id, source__c, description__c, createddate from errorLog__c 
                              where source__c = 'EmailToOpenCases' and createdDate >= TODAY])
        {
            system.debug('*** ldw ' + e);
            if (e.description__c.contains(c.id)) bFound = true;
        }
        system.assert(bFound == true, 'Should have had an error written out');
        
        test.stoptest();     
    } 
    
    public static testMethod void test00_errorInvalidTemplateName()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'products&pricing.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Products & Pricing Record Type';
        
        E2CP_Open_Templates__c cs = E2CP_open_Templates__C.getValues('Products and Pricing');
        cs.Template_Name__c += ' error';
        update cs;
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);

        system.assert(message == null, 'Message is null');
        
        //Try causing an error
        boolean bFound = false;
        string theID = '%' + c.id + '%';
        for (errorlog__c e : [select id, source__c, description__c, createddate from errorLog__c 
                              where source__c = 'EmailToOpenCases' and createdDate >= TODAY])
        {
            system.debug('*** ldw ' + e);
            if (e.description__c.contains(c.id)) bFound = true;
        }
        system.assert(bFound == true, 'Should have had an error written out');
        
        test.stoptest();     
    } 
    
    public static testMethod void test00_errorInvalidOrgWideEmail()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'products&pricing.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Products & Pricing Record Type';
        
        E2CP_Open_Templates__c cs = E2CP_open_Templates__C.getValues('Products and Pricing');
        cs.From__c += '.error';
        update cs;
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);

        system.assert(message == null, 'Message is null');
        
        //Try causing an error
        boolean bFound = false;
        string theID = '%' + c.id + '%';
        for (errorlog__c e : [select id, source__c, description__c, createddate from errorLog__c 
                              where source__c = 'EmailToOpenCases' and createdDate >= TODAY])
        {
            system.debug('*** ldw ' + e);
            if (e.description__c.contains(c.id)) bFound = true;
        }
        system.assert(bFound == true, 'Should have had an error written out');
        
        test.stoptest();     
    } 
    
    private static Boolean listContains(string[] source, string target) {
        for (string s : source)
        {
            if (s.contains(target))
                return true;
        } 
        
        return false;
    }    
}