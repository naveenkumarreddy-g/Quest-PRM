@isTest
Public class SalesRepConfigController_Test 
{
    
    private static Sales_Rep_Configuration__c createSRC()
    {
        string terr = '';
        Sales_Rep_Configuration__c sr = new Sales_Rep_Configuration__c();
        
        Profile pf = [Select id from Profile where  name = 'System Administrator' LIMIT 1];
     
        user u = new User();
        u.firstName = 'test1';
        u.LastName = 'test2';
        u.Alias = '12';
        u.Email = 'someone@somewhere.com.invalid';
        u.UserName='someone@somewhere.com.invalid' ;
        u.ProfileId = pf.id;
        u.CommunityNickname = u.firstname+'_'+u.lastName;
        u.EmailEncodingKey ='ISO-8859-1';
        u.LanguageLocaleKey = 'en_US';
        u.TimeZoneSidKey = 'America/Indiana/Indianapolis'; //MDEAN'America/Indianapolis';
        u.LocaleSidKey = 'en_US';  
        u.Siebel_UserName__c = 'testUser';      
        insert u;
        // Insert Trigger_Switch__c
        if (Trigger_Switch__c.getInstance('TransferSRCResponseTrigger') == null) {
            Trigger_Switch__c t = new Trigger_Switch__c(Name = 'TransferSRCResponseTrigger', Trigger_Function__c = true);
            insert t;
        }
        
        system.runas(u){
            list<Territory2Type> lstterritoryType   = [SELECT id, DeveloperName from Territory2Type limit 1];
            Territory2Model terrModel = [select id, name from territory2model where state = 'Active' limit 1];
            Territory2 objTerr = new Territory2(DeveloperName = 'TestTerritory1', Territory2ModelId=terrModel.Id, Name='TestTerritory1',  Territory2TypeId=lstterritoryType[0].Id);
            insert objTerr;
            UserTerritory2Association association = new UserTerritory2Association( Territory2Id = objTerr.Id, UserId = u.id);
            insert association;
            terr += objTerr.name + ';';
            
            objTerr = new Territory2(DeveloperName = 'TestTerritory2', Territory2ModelId=terrModel.Id, Name='TestTerritory2',  Territory2TypeId=lstterritoryType[0].Id);
            insert objTerr;
            association = new UserTerritory2Association( Territory2Id = objTerr.Id, UserId = u.id);
            insert association;
            terr += objTerr.name + ';';
            
            objTerr = new Territory2(DeveloperName = 'TestTerritory3', Territory2ModelId=terrModel.Id, Name='TestTerritory3',  Territory2TypeId=lstterritoryType[0].Id);
            insert objTerr;
            association = new UserTerritory2Association( Territory2Id = objTerr.Id, UserId = u.id);
            insert association;
            terr += objTerr.name + ';';
            
            sr = new Sales_Rep_Configuration__c();
            sr.Sales_Rep_Name__c = u.id;
            sr.Assignment_Object__c = 'Response';
            sr.Territory__c = terr;
            insert sr;
            SalesRep_Config_TriggerHandler.srctriggerflag = false;
            sr.Assignment_Object__c = 'Response;Renewal Oppty/Quote;';
            update sr;
            
            Product_Group__c pr = new Product_Group__c();
            pr.Name = 'name';
            pr.Name__c = 'name';
            insert pr;
            
            User_Mapping_Product__c um = new User_Mapping_Product__c();
            um.Product_Interests__c = 'testprod ; interest';
            um.PI_Primary__c ='testprodinterestprimary';
            um.Sales_Rep_Configuration__c = sr.Id;
            um.user__c = u.id;
            um.Product_Group__c = pr.Id;
            insert um;
        
        }
        
        return sr;
    }
    
    private static testmethod void ldwTest()
    {
		Test.StartTest();
        
        Sales_rep_configuration__C src = createSRC();
        Id theId = src.Id;
        
        ApexPages.currentPage().getParameters().put('Id',theId);
        ApexPages.currentPage().getParameters().put('prodname','name');

        ApexPages.Standardcontroller sc = new ApexPages.Standardcontroller(src);
        SalesRepConfigController  cont = new SalesRepConfigController(sc);
        
        //Check the results
        List<sales_rep_configuration__c> lstSRC = [select id,name,Sales_Rep_Name__c,assignment_object__c, mql_type__c, territory__c, comp_type__c, deal_registration__c from Sales_Rep_Configuration__c  where Id = :theId];
        cont.getSRCInfo(lstSRC[0].Name);
        
        //*********** Change the assignment object ***********
        cont.terrdisplay = false;
        cont.assigndisplay = true;
        cont.mqldisplay = false;
        cont.dealregdisplay = false;
        cont.compdisplay = false;
        ApexPages.currentPage().getParameters().put('una','assigntype');
        cont.SetupEditPage();
        system.debug('assign objects 1 = ' + cont.assignlist);        
        system.debug('selected assignment object 1 is = ' + lstSRC[0].assignment_object__c);        
        system.assert(lstSRC[0].assignment_object__c != '');
        
        //Blank is not OK
        for (integer i = 0; i<cont.assignList.size(); i++)
        	cont.assignlist[i].selected = false;
        cont.Submit();
        ApexPages.Message[] pageMessages = ApexPages.getMessages();
        System.assertNotEquals(0, pageMessages.size());
        
        //Pick the other one   
        cont.assignlist[0].selected = false;
        cont.assignlist[1].selected = true;
        cont.Submit();
        
        //Check the results
        lstSRC = [select id,Sales_Rep_Name__c,assignment_object__c, mql_type__c, territory__c, comp_type__c, deal_registration__c from Sales_Rep_Configuration__c  where Id = :theId];
        system.debug('assign objects 2 = ' + cont.assignlist);        
        system.debug('selected assignment object 2 is = ' +lstSRC[0].assignment_object__c);        
        system.assert(lstSRC[0].assignment_object__c != '');
        
        //*********** Change the mql type ***********
        cont.terrdisplay = false;
        cont.assigndisplay = false;
        cont.mqldisplay = true;
        cont.dealregdisplay = false;
        cont.compdisplay = false;
        ApexPages.currentPage().getParameters().put('una','mqltype');
        cont.SetupEditPage();
        system.debug('mql 1 = ' + cont.mtypelist);        
        system.debug('selected mql 1 is = ' + lstSRC[0].mql_type__c);        
        system.assert(lstSRC[0].mql_type__c != '');
        
        //Blank is OK
        for (integer i = 0; i<cont.mtypelist.size(); i++)
            cont.mtypelist[i].selected = false;
        cont.Submit();
        pageMessages = ApexPages.getMessages();
        System.assertNotEquals(0, pageMessages.size());
        
        //Pick the other one   
        cont.mtypelist[0].selected = false;
        cont.mtypelist[1].selected = true;
        cont.Submit();
        
        //Check the results
        lstSRC = [select id,Sales_Rep_Name__c,assignment_object__c, mql_type__c, territory__c, comp_type__c, deal_registration__c from Sales_Rep_Configuration__c  where Id = :theId];
        system.debug('mql 2 = ' + cont.mtypelist);        
        system.debug('selected mql 2 is = ' +lstSRC[0].mql_type__c);        
        system.assert(lstSRC[0].mql_type__c != '');
        
        //*********** Change the comp type ***********
        cont.terrdisplay = false;
        cont.assigndisplay = false;
        cont.mqldisplay = false;
        cont.dealregdisplay = false;
        cont.compdisplay = true;
        ApexPages.currentPage().getParameters().put('una','comptype');
        cont.SetupEditPage();
        system.debug('comp type 1 = ' + cont.comptypelist);        
        system.debug('selected comp type 1 is = ' + lstSRC[0].comp_type__c);        
        system.assert(lstSRC[0].comp_type__c != '');
        
        //Blank is not OK
        for (integer i = 0; i<cont.comptypelist.size(); i++)
            cont.comptypelist[i].selected = false;
        cont.Submit();
        pageMessages = ApexPages.getMessages();
        System.assertNotEquals(0, pageMessages.size());
        
        //Pick the other one   
        cont.comptypelist[0].selected = false;
        cont.comptypelist[1].selected = true;
        cont.Submit();
        
        //Check the results
        lstSRC = [select id,Sales_Rep_Name__c,assignment_object__c, mql_type__c, territory__c, comp_type__c, deal_registration__c from Sales_Rep_Configuration__c  where Id = :theId];
        system.debug('comp type 2 = ' + cont.comptypelist);        
        system.debug('selected comp type 2 is = ' +lstSRC[0].comp_type__c);        
        system.assert(lstSRC[0].comp_type__c != '');

        //*********** Change the deal reg ***********
        cont.terrdisplay = false;
        cont.assigndisplay = false;
        cont.mqldisplay = false;
        cont.dealregdisplay = true;
        cont.compdisplay = false;
        ApexPages.currentPage().getParameters().put('una','dealreg');
        cont.SetupEditPage();
        system.debug('dr 1 = ' + cont.dealreglist);        
        system.debug('selected dr 1 is = ' + lstSRC[0].deal_registration__c);        
        system.assert(lstSRC[0].deal_registration__c != '');
        
        //Blank is not OK
        for (integer i = 0; i<cont.dealreglist.size(); i++)
            cont.dealreglist[i].selected = false;
        cont.Submit();
        pageMessages = ApexPages.getMessages();
        System.assertNotEquals(0, pageMessages.size());
        
        //Pick the other one   
        cont.dealreglist[0].selected = false;
        cont.dealreglist[1].selected = true;
        cont.Submit();
        
        //Check the results
        lstSRC = [select id,Sales_Rep_Name__c,assignment_object__c, mql_type__c, territory__c, comp_type__c, deal_registration__c from Sales_Rep_Configuration__c  where Id = :theId];
        system.debug('dr 2 = ' + cont.dealreglist);        
        system.debug('selected dr 2 is = ' +lstSRC[0].deal_registration__c);        
        system.assert(lstSRC[0].deal_registration__c != '');

        //*********** Change the territory ***********
        cont.terrdisplay = true;
        cont.assigndisplay = false;
        cont.mqldisplay = false;
        ApexPages.currentPage().getParameters().put('una','terr');
        cont.SetupEditPage();
        system.debug('terr 1 = ' + cont.terrlist);        
        system.debug('selected terr 1 is = ' + lstSRC[0].territory__c);        
        system.assert(lstSRC[0].territory__c != '');
        
        //Blank is not OK
        cont.terrList[0].selected = false;
        cont.terrList[1].selected = false;
        cont.terrList[2].selected = false;
        cont.Submit();
        pageMessages = ApexPages.getMessages();
        System.assertNotEquals(0, pageMessages.size());
        
        //Pick the other one   
        cont.terrList[0].selected = false;
        cont.terrList[1].selected = true;
        cont.Submit();
        
        //Check the results
        lstSRC = [select id,Sales_Rep_Name__c,assignment_object__c, mql_type__c, territory__c, comp_type__c, deal_registration__c from Sales_Rep_Configuration__c  where Id = :theId];
        system.debug('terr 2 = ' + cont.terrList);        
        system.debug('selected terr 2 is = ' +lstSRC[0].territory__c);        
        system.assert(lstSRC[0].territory__c != '');
        
        
        //*********** products ***********
        List<User_Mapping_Product__c> um = [Select id from User_mapping_product__c where Sales_Rep_Configuration__c = :theId];
        cont.prodeditId = um[0].id;
        ApexPages.currentPage().getParameters().put('una','prod');
        cont.SetupEditPage();
        cont.Submit();
        
        integer iCtBefore= um.size();
        cont.proddel = um[0].id;
        cont.getAssignedProducts();
        
        integer p = cont.pageNumber1;
        system.assert(p==1);    //starts on page 1
        
        cont.DeletingProdMap();
        um = [Select id from User_mapping_product__c where Sales_Rep_Configuration__c = :theId];
        integer iCtAfter = um.size();
        system.debug('product count: ' + ictbefore + ' then ' + ictafter);
        system.assert(ictbefore == ictafter + 1);
        
        p = cont.ProdPageNo;
        system.assert(p==1);    //starts on page 1
        
        //*********** code that doesn't appear to be used anywhere but the original test class ***********
        cont.getTerritories();
        cont.getAssignedProducts();
        
        //*********** paging ***********
        cont.Prodfirst();
        cont.ProdNext();
        cont.Prodlast();
        cont.ProdPrev();
		cont.First();
		cont.Last();	        
    }
    
    private static testmethod void testDelete()
    {
        createTS('TransferSRCResponseTrigger');
        
        Test.StartTest();
        
        Sales_rep_configuration__C src = createSRC();
        Id theId = src.Id;
        
        delete src;
        
        test.stoptest();
    }

    private static void createTS(string s) {
        if (Trigger_Switch__c.getInstance(s) == null)
        {
            trigger_switch__c t = new trigger_switch__c(name = s, trigger_function__c = true);
            insert t;
        } else
        {
            trigger_switch__c t = [select id, trigger_function__c from trigger_switch__c where name = :s limit 1];
            t.trigger_function__c = true;
            update t;
        }
        
        Trigger_Switch__c t = [select Trigger_Function__c from trigger_switch__c where name = :s limit 1];
        system.debug('here: '+ t);        
	}
}