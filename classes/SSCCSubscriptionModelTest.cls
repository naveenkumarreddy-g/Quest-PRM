@isTest
public class SSCCSubscriptionModelTest
{
    public static testMethod void test1()
    {
        Contact contact = SBSSTestUtils.createDummyContact('');
        Account account = SBSSTestUtils.createAccount(null, contact.Id);
        SSAccountModel acc = new SSAccountModel();
        acc.accountId = account.Id;
        
        Product2 mainProd = SBSSTestUtils.createProduct();
        
        ccrz__E_Product__c ccrz_e_productObj = new ccrz__E_Product__c(
            Name = 'ON DEMAND GROUP MANAGEMENT SAAS FREE TRIAL',
            CurrencyIsoCode = 'USD',
            ccrz__EndDate__c = date.newInstance(2099, 12, 31) ,
            ccrz__InventoryType__c = 'STANDARD',
            ccrz__LeadTime__c = 1,
            ccrz__LongDescRT__c = 'IT organizations across the world have a dirty little secret – their environments are a mess. The culprit? Active Directory’s exponential growth and years of unmanaged groups. Group management challenges, while significant, is not a new problem – and only increasing an alarming rate with the adoption of Office 365 and Microsoft Teams. The lack of visibility and manageability of groups across an environment – especially a hybrid one - can lead to group sprawl and authorization creep, leaving organizations vulnerable to serious security and compliance risk.<br><br>Enter On Demand Group Management, a simple SaaS solution to control the chaos of managing Azure AD, Office 365 and hybrid AD groups. Mitigate security and compliance risks with robust group creation policies while easily enforcing rules as groups are created. Ensure that on-premises and cloud groups conform to standard naming conventions, have clear ownership with an established purpose and empower users to safely create and manage groups while reducing the reliance on IT.<br><br><b>Key Benefits</b><br><b>Single console visibility: </b>Increase visibility by managing groups via a single console <br><b>Eliminate group chaos: </b>Keep order in your environment with rules for group creation, naming, attestation, expiration, etc. <br><b>Reduce IT workload: </b>Confidently offload administrator workloads to end users using a self-service UI<br><b>Self-service UI: </b>Empower users to create and manage their own groups within a pre-selected framework <br><b>Automated Attestation: </b>Continually validate group membership through automated attestation <br><b>Hybrid Group Management: </b>Discover the creation and modification of all types of groups including cloud only groups, on-premises groups or both.',
            ccrz__ProductIndexStatus__c = 'Current',
            ccrz__ProductStatus__c = 'Released',
            ccrz__ProductType__c = 'Product',
            ccrz__Quantityperunit__c = 1,
            ccrz__SKU__c = 'OGM-QOD-SAAS-TRIAL',
            ccrz__ShortDescRT__c = 'Regain peace of mind and control of Azure AD and Office 365 groups',
            ccrz__StartDate__c = date.newInstance(2099, 05, 07),
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__UnitOfMeasure__c = 'Each',
            Source_Product__c = mainProd.id,
            ccrz__ShortDesc__c  = 'TestSHH',
            ccrz__LongDesc__c = 'TestLll'
            );
        insert ccrz_e_productObj;
        
         ccrz__E_SubProdTerm__c ccrz_e_subprodtermObj = new ccrz__E_SubProdTerm__c(
            Name = '30 Day Free Trial',
            CurrencyIsoCode = 'USD',
            ccrz__CCProduct__c = ccrz_e_productObj.id,
            ccrz__CartDisplayNameRT__c = '30 Day Free Trial',
            ccrz__DisplayNameRT__c = '30 Day Free Trial',
            ccrz__EffectiveEnd__c = system.today().addyears(5),
            ccrz__EffectiveStart__c = system.today(),
            ccrz__EmailDisplayNameRT__c = '30 Day Free Trial',
            ccrz__Enabled__c = true,
            ccrz__InstallmentCount__c = 1,
            ccrz__InstallmentFrequencyUOM__c = 'Monthly',
            ccrz__InstallmentFrequency__c = 1,
            ccrz__OrderDisplayNameRT__c = '30 Day Free Trial',
            ccrz__ProductDetailDisplayNameRT__c = '30 Day Free Trial',
            ccrz__ProductListDisplayNameRT__c = '30 Day Free Trial',
            ccrz__Sequence__c = 100,
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__SubProdTermId__c = '226',
            Trial__c = true);
        insert ccrz_e_subprodtermObj;
        
        ccrz__E_Subscription__c ccrz_e_subscriptionObj = new ccrz__E_Subscription__c(
            CurrencyIsoCode = 'USD',
            ccrz__CurrencyISOCode__c = 'USD',
            ccrz__InstallmentCountRemaining__c = 1,
            ccrz__InstallmentLastDate__c = Date.newInstance(2020, 06, 07),
            ccrz__InstallmentNextDate__c = Date.newInstance(2020, 06, 07),
            ccrz__InstallmentStatus__c = 'Active',
            ccrz__OrderStatus__c = 'Active',
            ccrz__Quantity__c = 1,
            ccrz__SPTInstallmentCount__c = 1,
            ccrz__SPTInstallmentFrequencyUOM__c = 'Monthly',
            ccrz__SPTInstallmentFrequency__c = 1,
            ccrz__SPT__c = ccrz_e_subprodtermObj.id,
            ccrz__Sequence__c = 100,
            ccrz__Storefront__c = 'DefaultStore',
            ccrz__SubscriptionStartDate__c = Date.newInstance(2020, 05, 07),
            ccrz__SubscriptionStatus__c = 'Active',
            ccrz__Account__c = account.Id,
            ccrz__SubscriptionProduct__c = ccrz_e_productObj.Id
            );
        insert ccrz_e_subscriptionObj;
        
        SSCCSubscriptionModel obClass = new SSCCSubscriptionModel(ccrz_e_subscriptionObj);
    }
}