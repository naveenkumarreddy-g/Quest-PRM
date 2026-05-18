@isTest
public class SBCurrencyConversionServiceTest
{
    public static testMethod void test()
    {
        SBCurrencyConversionService.convertTo(100,'USD',100);
        SBCurrencyConversionService.convert(100,100);
    }
}