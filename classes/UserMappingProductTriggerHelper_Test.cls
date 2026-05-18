@isTest
public class UserMappingProductTriggerHelper_Test {

    private static testMethod void test1_primary()
    {
        string theBU = 'DPESM';
        string thePG = 'TOAD Test';
        string thePI = 'ALL';
        string thePrim = 'ALL';
        
        User u = TestGenerateData.getSalesOpUser();
        Sales_Rep_Configuration__c src = TestGenerateData.createSRC(u.Id);
        Product_Group__c pg = TestGenerateData.createProductGroup(thePG);
        pg.Organization__c = theBU;
        update pg;
        User_Mapping_Product__c ump = TestGenerateData.createUserMappingProduct(src.id, pg.id, u.id, thePI, thePrim);
        
        Sales_Rep_Configuration__c ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c == theBU);
        system.assert(ret.Rollup_Products_Primary__c == thePG);
        system.assert(ret.Rollup_Products_NonPrimary__c == null || ret.Rollup_Products_NonPrimary__c == '');
        
    }
    
    private static testMethod void test1_nonprimary()
    {
        string theBU = 'DPESM';
        string thePG = 'TOAD Test';
        string thePI = 'ALL';
        string thePrim = '';
        
        User u = TestGenerateData.getSalesOpUser();
        Sales_Rep_Configuration__c src = TestGenerateData.createSRC(u.Id);
        Product_Group__c pg = TestGenerateData.createProductGroup(thePG);
        pg.Organization__c = theBU;
        update pg;
        User_Mapping_Product__c ump = TestGenerateData.createUserMappingProduct(src.id, pg.id, u.id, thePI, thePrim);
        
        Sales_Rep_Configuration__c ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c == theBU);
        system.assert(ret.Rollup_Products_NonPrimary__c == thePG);
        system.assert(ret.Rollup_Products_Primary__c == null || ret.Rollup_Products_Primary__c == '');
        
    }
    
    private static testMethod void test1_oneofeach()
    {
        string theBU1 = 'OI';
        string theBU2 = 'DPESM';
        string thePG1 = 'TOAD Test';
        string thePG2 = 'Some Other Product';
        string thePI = 'ALL';
        string thePrim1 = 'ALL';
        string thePrim2 = '';
        
        User u = TestGenerateData.getSalesOpUser();
        Sales_Rep_Configuration__c src = TestGenerateData.createSRC(u.Id);
        
        Product_Group__c pg1 = TestGenerateData.createProductGroup(thePG1);
        pg1.Organization__c = theBU1;
        update pg1;
        
        Product_Group__c pg2 = TestGenerateData.createProductGroup(thePG2);
        pg2.Organization__c = theBU2;
        update pg2;
        
        User_Mapping_Product__c ump1 = TestGenerateData.createUserMappingProduct(src.id, pg1.id, u.id, thePI, thePrim1);
        User_Mapping_Product__c ump2 = TestGenerateData.createUserMappingProduct(src.id, pg2.id, u.id, thePI, thePrim2);
        
        Sales_Rep_Configuration__c ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c.contains(theBU1) && ret.Rollup_Business_Units__c.contains(theBU2));
        system.assert(ret.Rollup_Products_Primary__c == thePG1);
        system.assert(ret.Rollup_Products_NonPrimary__c == thePG2);
        
    }    
    
    private static testMethod void test1_none()
    {
        TestGenerateData.createTriggerSwitch('TransferSRCResponseProductTrigger');
    
        string theBU = 'DPESM';
        string thePG = 'TOAD Test';
        string thePI = 'ALL';
        string thePrim = '';
        
        User u = TestGenerateData.getSalesOpUser();
        Sales_Rep_Configuration__c src = TestGenerateData.createSRC(u.Id);
        Product_Group__c pg = TestGenerateData.createProductGroup(thePG);
        pg.Organization__c = theBU;
        update pg;
        User_Mapping_Product__c ump = TestGenerateData.createUserMappingProduct(src.id, pg.id, u.id, thePI, thePrim);
        
        //delete
        delete ump;
        
        //check
        Sales_Rep_Configuration__c ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c == null || ret.Rollup_Business_Units__c == '');
        system.assert(ret.Rollup_Products_Primary__c == null || ret.Rollup_Products_Primary__c == '');
        system.assert(ret.Rollup_Products_NonPrimary__c == null || ret.Rollup_Products_NonPrimary__c == '');
    }       

    private static testMethod void test1_update()
    {
        string theBU1 = 'OI';
        string theBU2 = 'DPESM';
        string thePG1 = 'TOAD Test';
        string thePG2 = 'Some Other Product';
        string thePI = 'ALL';
        string thePrim1 = 'ALL';
        string thePrim2 = '';
        
        User u = TestGenerateData.getSalesOpUser();
        Sales_Rep_Configuration__c src = TestGenerateData.createSRC(u.Id);
        
        Product_Group__c pg1 = TestGenerateData.createProductGroup(thePG1);
        pg1.Organization__c = theBU1;
        update pg1;

        Product_Group__c pg2 = TestGenerateData.createProductGroup(thePG2);
        pg2.Organization__c = theBU2;
        update pg2;
        
        User_Mapping_Product__c ump1 = TestGenerateData.createUserMappingProduct(src.id, pg1.id, u.id, thePI, thePrim1);

		//update
		ump1.Product_Group__c = pg2.id;
        update ump1;

		//check        
        Sales_Rep_Configuration__c ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c.contains(theBU2));
        system.assert(ret.Rollup_Products_Primary__c == thePG2);
        system.assert(ret.Rollup_Products_NonPrimary__c == null || ret.Rollup_Products_NonPrimary__c == '');
        
    }    
    
    private static testMethod void test1_update2()
    {
        string theBU1 = 'OI';
        string theBU2 = 'DPESM';
        string thePG1 = 'TOAD Test';
        string thePG2 = 'Some Other Product';
        string thePI = 'ALL';
        string thePrim1 = 'ALL';
        string thePrim2 = '';
        
        User u = TestGenerateData.getSalesOpUser();
        Sales_Rep_Configuration__c src = TestGenerateData.createSRC(u.Id);
        
        Product_Group__c pg1 = TestGenerateData.createProductGroup(thePG1);
        pg1.Organization__c = theBU1;
        update pg1;

        User_Mapping_Product__c ump1 = TestGenerateData.createUserMappingProduct(src.id, pg1.id, u.id, thePI, thePrim1);

		//check        
        Sales_Rep_Configuration__c ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c.contains(theBU1));
        system.assert(ret.Rollup_Products_Primary__c == thePG1);			//went from primary...
        system.assert(ret.Rollup_Products_NonPrimary__c == null || ret.Rollup_Products_NonPrimary__c == '');
        
		//update
		ump1.PI_Primary__c = thePrim2;
        update ump1;

		//check        
        ret = [select id, rollup_business_units__c, rollup_products_primary__c, rollup_products_nonprimary__c from sales_rep_configuration__c where id = :src.id];
        
        system.assert(ret.Rollup_Business_Units__c.contains(theBU1));
        system.assert(ret.Rollup_Products_NonPrimary__c == thePG1);			//...to non-primary
        system.assert(ret.Rollup_Products_Primary__c == null || ret.Rollup_Products_Primary__c == '');        
    }       
}