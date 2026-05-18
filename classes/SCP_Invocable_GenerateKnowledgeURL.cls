global with sharing class SCP_Invocable_GenerateKnowledgeURL {
        
    @InvocableMethod(Label='Knowledge - Generate URLNme' Description='Called by flow to generate an appropriate URL Name' category= 'Knowledge')
    public static List<String> generateCaseKnowledgeURLName(List<GenerateURLRequest> urlGenerationRequests) {
        
        Set<Id> caseIds = new Set<Id>();
        for(GenerateURLRequest gur : urlGenerationRequests) {
            caseIds.add(gur.caseId);
        }
        
        //Get a map of case to article count
        //Need to ensure that urlNames are always unique
        //Adding a number to beginning of each url based on article count
        AggregateResult[] groupedCaseArticles = [
            SELECT CaseId, COUNT(Id) articleCount
            FROM CaseArticle
            WHERE CaseId IN :caseIds
            GROUP By CaseId];
        Map<Id, Integer> caseArticleCount = new Map<Id, Integer>();
        for (AggregateResult gca : groupedCaseArticles) {
            caseArticleCount.put(((Id)gca.get('CaseId')),((Integer)gca.get('articleCount')));
        }
        
        List<String> urlNames = new List<String>();
        String regexMatch = '[^A-Za-z0-9-]';

        for(GenerateURLRequest gur : urlGenerationRequests) {
            
            List<String> splitStrings = gur.caseSubject.split(regexMatch);

            String urlName = gur.caseNumber + '-';
            if(caseArticleCount.containsKey(gur.caseId)) {
                urlName += (caseArticleCount.get(gur.caseId) + 1) + '-';
            }

            for(Integer i=0; i< splitStrings.size(); i++) {
                String current = splitStrings[i];
                
                if(String.isNotEmpty(current)) {
                    if(String.isEmpty(urlName) || urlName.endsWith('-') || current.startsWith('-')) {
                        urlName += current;
                    }
                    else {
                        urlName += '-' + current;
                    }
                }
            }
            if(urlName.length() > 255) {
                urlName = urlName.subString(0, 254);
            } 
            urlNames.add(urlName);
        }

        return urlNames;
    } 

    global class GenerateURLRequest {
        @InvocableVariable(required=true)
        global ID caseId;
    
        @InvocableVariable(required=true)
        global String caseSubject;

        @InvocableVariable(required=true)
        global String caseNumber;
      }
}