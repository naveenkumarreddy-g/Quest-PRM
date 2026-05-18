public class CachedQueryHelper {
    
    public static List<DatedConversionRate> datedConversionRates
    {
        get {
            if (datedConversionRates == null) 
            {
                system.debug('*** ldw querying for DatedConversionRate');
                datedConversionRates = [Select ConversionRate, IsoCode, NextStartDate, StartDate from DatedConversionRate order by createddate];
            }
            if (datedConversionRates != null) system.debug('*** ldw DatedConversionRate SOQL ' + datedConversionRates.size());
            return datedConversionRates;
        }
        set;
    }

}