@isTest(SeeAllData=false)
public with sharing class Z_SalesCompensationTest {
    
  public static testMethod void testLoad() {
    
    PageReference pageRef = new PageReference('/apex/Z_SalesCompensation?deprecated=yes');
    Test.setCurrentPage(pageRef);
    Z_SalesCompensationController controller = new Z_SalesCompensationController();

    System.assertEquals('yes', controller.getDeprecated());
  }   
}