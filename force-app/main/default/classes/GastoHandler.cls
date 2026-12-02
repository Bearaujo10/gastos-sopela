public with sharing class GastoHandler {
    private static final Map<String, Decimal> LIMITES = new Map<String, Decimal>{
        'Alquiler'     => 450,
        'Suministros'  => 60,
        'Supermercado' => 300,
        'Gimnasio'     => 40
    };
    public static void validarLimites(List<Gasto__c> gastosNuevos) {

        // ① quais categorias chegaram?
        Set<String> categorias = new Set<String>();
        for (Gasto__c g : gastosNuevos) {
            categorias.add(g.Categoria__c);
        } 
        // ③ quanto JÁ foi gasto no mês, por categoria?
        Map<String, Decimal> jaGasto = new Map<String, Decimal>();
        for (AggregateResult r : [
            SELECT Categoria__c cat, SUM(Importe__c) total
            FROM Gasto__c
            WHERE Categoria__c IN :categorias
            AND Fecha__c = THIS_MONTH
            AND Id NOT IN :gastosNuevos
            GROUP BY Categoria__c
        ]) {
            jaGasto.put((String) r.get('cat'), (Decimal) r.get('total'));
        } 
        // ② + ④ a conta: jaGasto + valor > limite?
        for (Gasto__c g : gastosNuevos) {
            Decimal limite = LIMITES.get(g.Categoria__c);
            if (limite == null || g.Importe__c == null) {
                continue;
            }

            Decimal gastado = jaGasto.get(g.Categoria__c);
            if (gastado == null) {
                gastado = 0;
            }

            if (gastado + g.Importe__c > limite) {
                g.addError('Límite de ' + g.Categoria__c + ' superado (' + limite + ' €). Ya gastado este mes: ' + gastado + ' €.');
            }
        }

    }
}