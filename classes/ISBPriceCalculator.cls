/**
 * Created by hmudunuri on 7/25/20.
 */

public interface ISBPriceCalculator {

    Decimal add(Decimal number1, Decimal number2);

    Decimal subtract(Decimal number1, Decimal number2);

    Decimal multiply(Decimal number1, Decimal number2);

    Decimal divide(Decimal number1, Decimal number2);

    Decimal calculate (Decimal number1, Decimal number2,String operator);

}