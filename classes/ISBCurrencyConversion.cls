/**
 * Created by hmudunuri on 7/25/20.
 */

public interface ISBCurrencyConversion {

    Decimal convertTo(Decimal oldCurrencyAmount, String newCurrencyISOCode,Decimal conversionRateToNewCurrency);

    Decimal convert(Decimal oldCurrencyAmount, Decimal conversionRateToNewCurrency);

}