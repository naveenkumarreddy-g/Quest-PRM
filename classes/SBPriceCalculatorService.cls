/**
 * Created by hmudunuri on 7/25/20.
 */

public without sharing class SBPriceCalculatorService implements ISBPriceCalculator{

    public Decimal add(Decimal price, Decimal upliftPercent){
        return price+price*upliftPercent/100;
    }

    public Decimal subtract(Decimal price, Decimal upliftPercent){
        return price-price*upliftPercent/100;
    }

    public Decimal multiply(Decimal price, Decimal upliftPercent){
        return price*price*upliftPercent/100;
    }

    public Decimal divide(Decimal price, Decimal upliftPercent){
        return price/upliftPercent;
    }

    public Decimal calculate (Decimal price, Decimal upliftPercent,String operator){
        Decimal finalAmount = 0;
        switch on operator {
            when '+' {
                finalAmount = add(price,upliftPercent);
            }
            when '-' {
                finalAmount = subtract(price,upliftPercent);
            }
            when '*' {
                finalAmount = multiply(price,upliftPercent);
            }
            when '/' {
                finalAmount = divide(price,upliftPercent);
            }
        }
        return finalAmount;
    }

}