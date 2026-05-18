@istest
public class SBPriceCalculatorServiceTest {
    testmethod static void SBPriceCalculatorServiceMethodTest()
    {
        SBPriceCalculatorService sPC= new SBPriceCalculatorService();
        
        Decimal adddec              = sPC.add(3.5,4.5);
        Decimal subdec              = sPC.subtract(4.5,4.5);
        Decimal muldec              = sPC.multiply(3.5,4.5);
        Decimal divdec              = sPC.divide(3.5,4.5);
        Decimal calsumdec           = sPC.calculate(3.5,4.5,'+');
        Decimal calsubdec           = sPC.calculate(3.5,4.5,'-');
        Decimal calmuldec           = sPC.calculate(3.5,4.5,'*');
        Decimal caldivdec           = sPC.calculate(3.5,4.5,'/');
         system.assertEquals(3.6575, adddec);
         system.assertEquals(4.2975, subdec);
         system.assertEquals(0.55125, muldec);
         system.assertEquals(0.777777777777777777777777777777778, divdec);
         system.assertEquals(3.6575, calsumdec);
         system.assertEquals(0.55125, calmuldec);
    }

}