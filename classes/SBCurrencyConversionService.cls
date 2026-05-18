/**
 * Created by hmudunuri on 7/25/20.
 */

public without sharing class SBCurrencyConversionService implements ISBCurrencyConversion{


    public static Decimal convertTo(Decimal oldCurrencyAmount, String newCurrencyISOCode, Decimal conversionRateToNewCurrency) {
        Double newAmount = convert(oldCurrencyAmount,conversionRateToNewCurrency);
        return newAmount;
    }

    public static Decimal convert(Decimal oldCurrencyAmount, Decimal conversionRateToNewCurrency) {
        return oldCurrencyAmount*conversionRateToNewCurrency;
    }

}