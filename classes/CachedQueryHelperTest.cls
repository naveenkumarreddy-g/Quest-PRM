@isTest
public class CachedQueryHelperTest {

    static testMethod void test1()
    {
        test.startTest();
        List<DatedConversionRate> temp = CachedQueryHelper.datedConversionRates;
        test.stopTest();
    } 
    
}