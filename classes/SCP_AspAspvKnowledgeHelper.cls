public without sharing class SCP_AspAspvKnowledgeHelper {
    
    public static void setKavEarField(List<Article_Support_Product__c> asps, List<Article_Support_Product_Version__c> aspvs) {
        System.debug('JJ 1 ');
        System.debug('JJ 1 asps ' +  asps);
        System.debug('JJ 1 aspvs ' +  aspvs);

        if(asps == null) {
            asps = getAsps(aspvs);
        }

        Set<Id> kavIds = new Set<Id>();
        for(Article_Support_Product__c asp : asps) {
            kavIds.add(asp.Article__c);
        }

        List<Article_Support_Product__c> kavAsps = [
            SELECT Id, Article__c, Support_Product__c, Support_Product__r.Name, 
                (SELECT Id, SCP_Support_Product_Version2__c, SCP_Support_Product_Version2__r.Name 
                FROM Article_Support_Product_Versions__r
                ORDER BY SCP_Support_Product_Version2__r.Name)
            FROM Article_Support_Product__c
            WHERE Article__r.PublishStatus = 'Draft'
                AND Article__c IN :kavIds
                ORDER BY Support_Product__r.Name
        ];
        
        System.debug('JJ 2 ');
        System.debug('JJ 2 kavAsps ' +  kavAsps);

        //Create Map<Id, Map<Id, Id>> = Map<KAV.Id, Map<Support Product Id, Article Support Product Id>>;
        Map<Id, Map<Id, List<Id>>> kavsToAspAspv = new Map<Id, Map<Id, List<Id>>>();
        //Map<Id,String> Support Product/ Support Product Attribute Id and their corresponding Name
        Map<Id, String> spSpvIdName = new Map<Id, String>();

        for(Article_Support_Product__c asp : kavAsps) {
            if(!kavsToAspAspv.containsKey(asp.Article__c)) {
                kavsToAspAspv.put(asp.Article__c, new Map<Id, List<Id>>());
            }

            Map<Id, List<Id>> aspAspv = kavsToAspAspv.get(asp.Article__c);

            if(!aspAspv.containsKey(asp.Support_Product__c)) {
                aspAspv.put(asp.Support_Product__c, new List<Id>());
            }
            spSpvIdName.put(asp.Support_Product__c, asp.Support_Product__r.Name);

            List<Id> spvIds = aspAspv.get(asp.Support_Product__c);
            for(Article_Support_Product_Version__c aspv : asp.Article_Support_Product_Versions__r) {
                spvIds.add(aspv.SCP_Support_Product_Version2__c);
                spSpvIdName.put(aspv.SCP_Support_Product_Version2__c, aspv.SCP_Support_Product_Version2__r.Name);
            }
        }
        
        System.debug('JJ 3 ');
        System.debug('JJ 3 kavsToAspAspv ' +  kavsToAspAspv);

        List<Knowledge__kav> kavsToUpdate = new List<Knowledge__kav>();
        for(Id kavId : kavsToAspAspv.keySet()) {
            Map<Id, List<Id>> spSpvs = kavsToAspAspv.get(kavId);

            String earString = '';
            for(Id spId : spSpvs.keySet()) {

                if(spSpvs.get(spId).isEmpty()) {
                    earString += spSpvIdName.get(spId) + ' ';
                }
                else {
                    for(Id spvId : spSpvs.get(spId)) {
                        earString += spSpvIdName.get(spId) + ' ';
                        earString += spSpvIdName.get(spvId) + ' ';
                    }
                }
            }
            Knowledge__kav kav = new Knowledge__kav();
            kav.Id = kavId;
            kav.SCP_EAR_Support_Product_Details__c = earString.trim();

            kavsToUpdate.add(kav);
        }

        System.debug('JJ 4 ');
        System.debug('JJ 4 kavsToUpdate ' +  kavsToUpdate);

        update kavsToUpdate;

        System.debug('JJ 5 ');

    }

    private static List<Article_Support_Product__c> getAsps(List<Article_Support_Product_Version__c> aspvs) {
        
        Set<Id> aspIds = new Set<Id>();
        for(Article_Support_Product_Version__c aspv : aspvs) {
            aspIds.add(aspv.SCP_Article_Support_Product__c);
        }
        
        List<Article_Support_Product__c> asps = [
            SELECT Id, Article__c
            FROM Article_Support_Product__c
            WHERE Id IN :aspIds
        ];

        return asps;
    }
}