@istest(seealldata=true)
Public class EmailToClosedCasestest_2{
    
    
    public static void testCase(string templateName, string recordType, string fromAddr, string toAddr, string ccAddr, string changeStatus)
    {
        list<id> cselist = new list<id>();
        
        Contact target = [select id, name, email from contact where name = 'Quest Case Admin' limit 1];
        E2CP_Closed_Templates__c template = E2CP_Closed_Templates__C.getValues(templateName);

        if (template.cc__c == 'noreply@quest.com' || template.cc__c == 'noreply@oneidentity.com')   //Changing CC to noreply for testing but then my validation fails.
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
    
    public static testMethod void test20_PSOOps_SentToAR()
    {
        string templateName = 'PSO Ops Sent to AP';
        string recordType = 'PSO Ops';
        string toAddr = 'someone@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Sent To AP';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    public static testMethod void test21_PSOOps_ClosedSendResponse()
    {
        string templateName = 'PSO Ops Closed';
        string recordType = 'PSO Ops';
        string toAddr = 'someone@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed - Send Response';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    
    public static testMethod void test20_PSOOps_APJ_SentToAR()
    {
        string templateName = 'PSO Ops APJ Sent to AP';
        string recordType = 'PSO Ops';
        string toAddr = 'ps.apj.coordinator@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Sent To AP';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    public static testMethod void test21_PSOOps_APJ_ClosedSendResponse()
    {
        string templateName = 'PSO Ops APJ Closed';
        string recordType = 'PSO Ops';
        string toAddr = 'ps.apj.coordinator@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed - Send Response';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    

    public static testMethod void test20_PSOOps_EMEA_SentToAR()
    {
        string templateName = 'PSO Ops EMEA Sent to AP';
        string recordType = 'PSO Ops';
        string toAddr = 'psoemea.coordinators@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Sent To AP';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    public static testMethod void test21_PSOOps_EMEA_ClosedSendResponse()
    {
        string templateName = 'PSO Ops EMEA Closed';
        string recordType = 'PSO Ops';
        string toAddr = 'psoemea.coordinators@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed - Send Response';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    
    public static testMethod void test20_PSOOps_EMEAOI_SentToAR()
    {
        string templateName = 'PSO Ops EMEA OI Sent to AP';
        string recordType = 'PSO Ops';
        string toAddr = 'oneidentity.pso.emea.admin@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Sent To AP';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    public static testMethod void test21_PSOOps_EMEAOI_ClosedSendResponse()
    {
        string templateName = 'PSO Ops EMEA OI Closed';
        string recordType = 'PSO Ops';
        string toAddr = 'oneidentity.pso.emea.admin@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed - Send Response';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    public static testMethod void test22_CustomerSupportRenewals_Closed()
    {
        string templateName = 'Customer Support Renewals';
        string recordType = 'Sales Support';
        string toAddr = 'customersupportrenewals@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    

    public static testMethod void test23_AssetManagement_Closed()
    {
        string templateName = 'NAM Sales Operations';
        string recordType = 'SS Renewal';
        string toAddr = 'assetmanagement@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    
    public static testMethod void test27_EMEAQuestOrdersClosed()
    {
        string templateName = 'EMEA Quest Orders Closed';
        string recordType = 'Order Management';
        string toAddr = 'emeaquestorders@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }

    public static testMethod void test27a_EMEAPartnerClosed()
    {
        string templateName = 'EMEA Sales Support Closed';
        string recordType = 'Order Management';
        string toAddr = 'emeapartner@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    //LDW 8/7/18 DSG524670 - Rebills & Vendor Profiles & RFI
    public static testMethod void test28_RebillClosed()
    {
        string templateName = 'Rebills Closed';
        string recordType = 'Rebills';
        string toAddr = 'rebills@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test28b_RebillClosed()
    {
        string templateName = 'Rebills Closed - Returns';
        string recordType = 'Rebills';
        string toAddr = 'something@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test28_EMEARebillClosed()
    {
        string templateName = 'EMEA Rebills';
        string recordType = 'Rebills';
        string toAddr = 'RebillsRMA.EMEA@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    public static testMethod void test30_VendorProfilesClosed()
    {
        string templateName = 'Vendor Profiles Closed';
        string recordType = 'Vendor-RFI Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'vendorprofiles@quest.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';

        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test30b_RFIClosed()
    {
        string templateName = 'RFI Closed';
        string recordType = 'Vendor-RFI Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'rfi@quest.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    public static testMethod void test31_SalesClosed()
    {
        string templateName = 'Sales Support Closed - Sales';
        string recordType = 'Sales Support';
        string toAddr = 'sales.quest@blah.blah.blah.com';
        string fromAddr = 'linnaekw@gmail.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    //LDW 11/5/18 DSG533553 - EDQ
    public static testMethod void test32a_EDQClosed()
    {
        string templateName = 'EDQ Closed Case - Change';
        string recordType = 'EDQ Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'accounts_-_change@blah.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test32b_EDQClosed()
    {
        string templateName = 'EDQ Closed Case - EDI';
        string recordType = 'EDQ Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'po.b2b.edi.edk.web@blah.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test32c_EDQClosed()
    {
        string templateName = 'EDQ Closed Case - New';
        string recordType = 'EDQ Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'starfire.newaccount@blah.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test32d_EDQClosed()
    {
        string templateName = 'EDQ Closed Case - Transfer';
        string recordType = 'EDQ Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'accounts-namelicensetransfer@blah.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test32e_EDQClosed()
    {
        string templateName = 'EDQ Closed Case';
        string recordType = 'EDQ Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'dataqualitygroup@blah.com';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    
    public static testMethod void test33_ProductsPricingClosed()
    {
        string templateName = 'Products and Pricing';
        string recordType = 'Products & Pricing Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'products&pricing@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    
    public static testMethod void test34_MSPClosed()
    {
        string templateName = 'MSP Global Sales Support';
        string recordType = 'MSP Order';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'ServiceProviderOrdersNA@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
  
    public static testMethod void test35_SchedulingClosed()
    {
        string templateName = 'Scheduling';
        string recordType = 'Scheduling';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'SCScheduling@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    
    public static testMethod void test36_PartnerOpsClosed()
    {
        string templateName = 'Partner Circle';
        string recordType = 'Partner Ops';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'PartnerCircle@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    

    public static testMethod void test_OIDealReg()
    {
        string templateName = 'OI Deal Registration';
        string recordType = 'OI Deal Registration';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'dealregistration@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    public static testMethod void test_OIDealRegExtensions()
    {
        string templateName = 'OI Deal Registration Extensions';
        string recordType = 'OI Deal Registration';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'deal_registration_extensions@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }     
    public static testMethod void test_OIVendorRFI()
    {
        string templateName = 'OI Vendor Profiles Closed';
        string recordType = 'OI Vendor-RFI Record Type';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'vendorrfi@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }  
    public static testMethod void test_OISalesSupport()
    {
        string templateName = 'OI Sales Support Closed';
        string recordType = 'OI Sales Support';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'salessupport@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }  
    public static testMethod void test_OIOrderMgmtEmea()
    {
        string templateName = 'OI EMEA Orders Closed';
        string recordType = 'OI Order Management';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'emeaorders@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }  
    public static testMethod void test_OIOrderMgmtAPJ()
    {
        string templateName = 'OI APJ Orders Closed';
        string recordType = 'OI Order Management';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'apjorders@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }  
    public static testMethod void test_OIOrderMgmt()
    {
        string templateName = 'OI Orders Closed';
        string recordType = 'OI Order Management';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'orders@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }  
    public static testMethod void test_OIMSP()
    {
        string templateName = 'OI MSP Global Sales Support';
        string recordType = 'OI MSP Order';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'msp@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test_OIPartnerCircle()
    {
        string templateName = 'OI Partner Circle';
        string recordType = 'OI Partner Circle';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'partnercircle@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test_OIRebillsEMEA()
    {
        string templateName = 'OI EMEA Rebills';
        string recordType = 'OI Rebills';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'emearebills@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test_OIRebillsAPJ()
    {
        string templateName = 'OI APJ Rebills Closed';
        string recordType = 'OI Rebills';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'apjrebills@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }    
    public static testMethod void test_OIRebills()
    {
        string templateName = 'OI Rebills Closed';
        string recordType = 'OI Rebills';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'rebills@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test_OIProductsPricing()
    {
        string templateName = 'OI Products and Pricing';
        string recordType = 'OI Products and Pricing';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'something@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
    }
    public static testMethod void test_OIAcctsReceivable()
    {
        string templateName = 'OI Accounts Receivable';
        string recordType = 'OI Accounts Receivable';
        string fromAddr = 'someone@blah.blah.blah.com';
        string toAddr = 'something@blah.blah.blah';
        string ccAddr = 'linnae.knutson@cox.net';
        string changeStatus = 'Closed';
        
        testCase(templateName, RecordType, fromAddr, toAddr, ccAddr, changeStatus);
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