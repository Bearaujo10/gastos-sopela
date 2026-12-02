@isTest
private class GastoHandlerTest {

    @isTest
    static void gastoDentroDelLimiteSeGuarda() {
        Gasto__c g = new Gasto__c(
            Name = 'Gimnasio test',
            Importe__c = 36,
            Fecha__c = Date.today(),
            Categoria__c = 'Gimnasio'
        );

        Test.startTest();
        insert g;
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Gasto__c]);
    } 
    @isTest
    static void gastoQueSuperaElLimiteSeBloquea() {
        insert new Gasto__c(
            Name = 'Supermercado 1',
            Importe__c = 260,
            Fecha__c = Date.today(),
            Categoria__c = 'Supermercado'
        );

        Gasto__c extra = new Gasto__c(
            Name = 'Supermercado 2',
            Importe__c = 50,
            Fecha__c = Date.today(),
            Categoria__c = 'Supermercado'
        );

        Test.startTest();
        Database.SaveResult resultado = Database.insert(extra, false);
        Test.stopTest();

        System.assertEquals(false, resultado.isSuccess());
        System.assert(resultado.getErrors()[0].getMessage().contains('Límite de Supermercado'));
    }
}