@isTest
public class SBPAConfigSelectorTest
{
    public static testMethod void test1()
    {
        SBPAConfigSelector.getCurrencyConfigurations(String.valueOf(System.today()));
        SBPAConfigSelector.getPriceRuleConfigurations(String.valueOf(System.today()));
        SBPAConfigSelector.getPriceExclusionConfigurations(String.valueOf(System.today()));
    }
}