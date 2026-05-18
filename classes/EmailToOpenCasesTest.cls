@istest(seealldata=true)
//This has to be seeAllData=true so I can use the existing email templates and check that the mapping in the custom settings is correct
//
Public class EmailToOpenCasesTest{
    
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
    
    public static testMethod void test01_SalesSupportEmea_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'salessupportemea.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Sales Support';
        string bodyCheck = 'Sales Support EMEA';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test03_SalesSupportEmea_Local_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'salessupport.north.emea.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Sales Support';
        string bodyCheck = 'Sales Support EMEA';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test05_EMEAPartner_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'emeapartner.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = 'Sales Support EMEA';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test07_UsageReports_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'legaldept.emea.usagereports.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = 'Sales Support EMEA';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test09_SupplierFormsEMEA_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'supplierformsemea.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = 'Supplier Team EMEA';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test11_APJSalesSupport_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'apjsalessupport.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'SS/OM APJ';
        string bodyCheck = 'APJ Sales Support';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test13_OtherOEOrder_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'questorders.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = '!APJ';
        Messaging.SingleEmailMessage message = testCase(frm, to, cc, rt, bodyCheck, null);
        system.assert(!message.plainTextBody.contains('APJ') && !message.plainTextBody.contains('EMEA'));
    }
    
    public static testMethod void test15_NotOEOrder_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'someone.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'CE Record Type';
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);
        
        system.assert(message == null);
        
        test.stoptest();     
    }
    
    public static testMethod void test19_SS_RenewalEMEA_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'emearenewalssupport.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = '!EMEA Sales Support';   // "!" means not match
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test21_SSRenewalNAM_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'renewalsalessupport.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = '!NAM Renewals';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test23_SalesSupportNAM_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'questsalessupport.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Sales Support';
        string bodyCheck = 'inquiry';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test25_usingReplyTo()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'questsalessupport.quest.blah@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string replyTo = 'linnae.wright@quest.com';
        string rt = 'Sales Support';
        
        E2CP_Open_Templates__c cs = E2CP_open_Templates__C.getValues('Sales Support');
        cs.Reply_To__c = replyTo;
        update cs;
        
        string bodyCheck = 'inquiry';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }   
    
    public static testMethod void test26_PSOOps()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'systems.management.nam.projects.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'PSO Ops';
        string bodyCheck = 'Quest Professional Services';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test26_PSOOps_CC()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'systems.management.nam.projects.quest.blah@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'PSO Ops';
        string bodyCheck = 'Quest Professional Services';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }    
    
    public static testMethod void test26_APJPSOOps()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'ps.apj.coordinator.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'PSO Ops';
        string bodyCheck = 'PSO Coordinators';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test26_EMEAPSOOps()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'psoemea.coordinators.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'PSO Ops';
        string bodyCheck = 'PSO Coordinators';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test26_EMEAOIPSOOps()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'oneidentity.pso.emea.admin.oneidentity.blah@blah.blah.com';
        string cc = '';
        string rt = 'PSO Ops';
        string bodyCheck = 'PSO Coordinators';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test27_CustomerSupportRenewals()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'customersupportrenewals.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Sales Support';
        string bodyCheck = 'inquiry';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }    
    
    public static testMethod void test28_AssetManagement()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'assetmanagement.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'SS Renewal';
        string bodyCheck = 'NAM Sales Operations';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }    
    
    public static testMethod void test30_SS_RenewalEMEA_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'emeaquestorders.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Order Management';
        string bodyCheck = '!EMEA Sales Support';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    
    public static testMethod void test32_SS_Rebill_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'rebill.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Rebills';
        string bodyCheck = 'Rebill';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }    
    public static testMethod void test32b_SS_Rebill_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'RebillsRMA.EMEA.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Rebills';
        string bodyCheck = 'Rebill';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }
    public static testMethod void test34_VendorProfiles()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'vendorprofiles.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Vendor-RFI Record Type';
        string bodyCheck = 'We have received your inquiry';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }    
    public static testMethod void test34a_RFI()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'RFI.quest.blah@blah.blah.com';
        string cc = '';
        string rt = 'Vendor-RFI Record Type';
        string bodyCheck = 'We have received your inquiry';
        testCase(frm, to, cc, rt, bodyCheck, null);
    }  
    
    //LDW 11/5/18 DSG533553 - EDQ
    public static testMethod void test35a_EDQChange_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'accounts_-_change.quest@blah.blah.com';
        string cc = '';
        string rt = 'EDQ Record Type';
        string bodyCheck = 'EDQ';
        string templateCheck = 'EDQ - Change';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test35a_EDQEDI_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'po.b2b.edi.edk.web.quest@blah.blah.com';
        string cc = '';
        string rt = 'EDQ Record Type';
        string bodyCheck = 'EDQ';
        string templateCheck = 'EDQ - EDI';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test35a_EDQNew_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'starfire.newaccount.quest@blah.blah.com';
        string cc = '';
        string rt = 'EDQ Record Type';
        string bodyCheck = 'EDQ';
        string templateCheck = 'EDQ - New';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test35a_EDQTransfer_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'accounts-namelicensetransfer.quest@blah.blah.com';
        string cc = '';
        string rt = 'EDQ Record Type';
        string bodyCheck = 'EDQ';
        string templateCheck = 'EDQ - Transfer';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test35a_EDQMain_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'dataqualitygroup.quest@blah.blah.com';
        string cc = '';
        string rt = 'EDQ Record Type';
        string bodyCheck = 'EDQ';
        string templateCheck = 'EDQ';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test36a_ProductsAndPricing_To()
    {
        string frm = 'linnaekw@gmail.com';
        string to = 'products&pricing.quest@blah.blah.com';
        string cc = '';
        string rt = 'Products & Pricing Record Type';
        string bodyCheck = 'SKU Management';
        string templateCheck = 'Products and Pricing';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }    
    public static testMethod void test37_MSP_Order()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'ServiceProviderOrdersNA.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'MSP Order';
        string bodyCheck = 'MSP';
        string templateCheck = 'MSP Global Sales Support';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
   
    public static testMethod void test38_Scheduling_Order()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'scScheduling.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Scheduling';
        string bodyCheck = 'Scheduling';
        string templateCheck = 'Scheduling';
        
        E2CP_Open_Templates__c cs = E2CP_open_Templates__C.getValues(templateCheck);
        cs.from__c = 'noreply@quest.com';
        update cs;
        
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    } 
    
    public static testMethod void test39_PartnerOps()
    {
        string frm = 'linnaekw@gmail.com';
        string cc = 'PartnerCircle.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Partner Ops';
        string bodyCheck = 'Partner';
        string templateCheck = 'Partner Circle';
        testCase(frm, to, cc, rt, bodyCheck, templateCheck);
    }     
    
    public static testMethod void test_noReplyList()
    {
        string frm = 'LinnaeKW@gmail.com';
        string cc = 'PartnerCircle.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Partner Ops';
        string bodyCheck = 'Partner';
        string templateCheck = 'Partner Circle';
		
        E2CP_No_Auto_Replies__c x = new E2CP_No_Auto_Replies__c(name = 'LINNAEKW@GMAIL.COM', email_address__c = 'LINNAEKW@GMAIL.COM', skip_open__c = true, skip_closed__c = true);
		insert x;
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);
        
        test.stoptest();  
        
        system.assert(message == null, 'Shouldnt have a message created');
    }
    
    public static testMethod void test_NoReplyList2()
    {
        list<id> cselist = new list<id>();
        
        string frm = 'someone@somewhere.com';
        string cc = 'PartnerCircle.quest@blah.blah.com';
        string to = 'linnaekw@gmail.com';
        string rt = 'Partner Ops';
        string bodyCheck = 'Partner';
        string templateCheck = 'Partner Circle';
        
        E2CP_No_Auto_Replies__c x = new E2CP_No_Auto_Replies__c(name = 'LINNAEKW@GMAIL.COM', email_address__c = 'LINNAEKW@GMAIL.COM', skip_open__c = true, skip_closed__c = true);
		insert x;
        
        test.startTest();
        
        //Create the case & send the open email
        case c = createCase(frm, to, cc, rt);
        EmailToOpenCases.EmailToOpenCasessend(new list<Id>{c.Id} );
        
        //Validate - (check flags, subject, cc for OE mailbox, body)
        Messaging.SingleEmailMessage message = EmailToOpenCases.message;
        system.debug('*** msg is ' + message);
        
        test.stoptest();  

        system.assert(!listContains(message.toaddresses, 'linnaekw@gmail.com'));   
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