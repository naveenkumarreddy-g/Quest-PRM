/**
 * @description       : 
 * @author            : Yurii Pinchuk
 * @group             : 
 * @last modified on  : 03-01-2021
 * @last modified by  : Yurii Pinchuk
 * Modifications Log 
 * Ver   Date         Author          Modification
 * 1.0   02-24-2021   Yurii Pinchuk   Initial Version
**/
public with sharing class QSI_CreatePrestageController {

    public pse__Proj__c project {get;set;}
    public String chosenEntity {get;set;}
    public String chosenCategory {get;set;}
    public Boolean displayNoProjectError {get;set;}
    public Boolean disableGenerateButton {get;set;}

    public QSI_CreatePrestageController(ApexPages.StandardSetController ctr){
        project = new pse__Proj__c();
    }

    public PageReference runCreatePrestageBatch() {
        system.debug('Started');
        displayNoProjectError = false;
        disableGenerateButton = false;
        
        refreshFilter();
        return null;
        // return new ApexPages.Action('{!List}').invoke();
    }

    public PageReference refreshFilter(){
        getProjectsFilter();
    	return null;    
    }
    
    public String getProjectsFilter(){
        List<pse__Proj__c> projectsFiltered = new List<pse__Proj__c>();
        system.debug('chosenEntity ' + chosenEntity);
        system.debug('project.pse__Parent_Project__c ' + project.pse__Parent_Project__c);
        system.debug('chosenCategory ' + chosenCategory);
        system.debug('project.pse__Region__ ' + project.pse__Region__c);

        String query = 'SELECT Id FROM pse__Proj__c';
        String subFilter = '';
        if(project.pse__Region__c != null){
            subFilter += ' pse__Region__c =\'' +project.pse__Region__c + '\' AND';
        }
        if(chosenEntity != null){
            subFilter += ' QSI_ShipToLegalEntity__c =\'' + chosenEntity + '\' AND';
        }
        if(chosenCategory != null){
            subFilter += ' QSI_Project_Category__c =\'' + chosenCategory + '\' AND';
        }
        if(project.pse__Parent_Project__c != null){
            subFilter += ' Id =\'' + project.pse__Parent_Project__c + '\'';
        }

        if(subFilter != ''){
            if(subFilter.right(3) == 'AND'){
                subFilter = subFilter.removeEnd('AND');
            }
            query += ' WHERE ' + subFilter;
        }

        projectsFiltered = Database.query(query);
        if(projectsFiltered.size() > 0){
            system.debug('Projects exist');
            displayNoProjectError = false;
            disableGenerateButton = false;
        }else{
            system.debug('Projects don\'t exist');
            displayNoProjectError = true;
            disableGenerateButton = true;
            subFilter = null;
        }
        return subFilter;
    }
    
    public PageReference generateEvents(){
        String subFilter = getProjectsFilter();
        
        Id jobId = Database.executeBatch(new QSI_PrestageBatch(subFilter));
        
        Schema.DescribeSObjectResult result = Draft_Revenue_Events__c.SObjectType.getDescribe(); 
        PageReference pageRef = new PageReference('/' + result.getKeyPrefix()); 
        pageRef.setRedirect(true); 
        return pageRef; 
    }

    public List<SelectOption> getLegalEntities (){

        List <SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = SBQQ__Quote__c.ShipToLegalEntity__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        options.add(new SelectOption('', '-None-'));
        for( Schema.PicklistEntry f : ple){
            options.add(new SelectOption(f.getLabel(), f.getValue()));
        }       
        
        return options;

    }

    public List<SelectOption> getProjectCategories (){

        List<SelectOption> options = new List<SelectOption>();
        Schema.DescribeFieldResult fieldResult = pse__Proj__c.QSI_Project_Category__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        options.add(new SelectOption('', '-None-'));
        for( Schema.PicklistEntry f : ple){
            options.add(new SelectOption(f.getLabel(), f.getValue()));
        }       
        return options;
        
    }
}