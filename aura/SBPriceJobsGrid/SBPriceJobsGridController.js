/**
 * Created by hmudunuri on 8/7/20.
 */

({
    doInit : function(component, event, helper) {
        component.set("v.todayDate", helper.formatDate(new Date()));
		helper.getInitData(component, event, helper);
	},
    openDetails :function  (cmp, event, helper){
        cmp.set("v.isViewModalOpen",true);
        cmp.set("v.selectedJobId", event.getSource().get("v.value"));
        helper.getBatchesOfJob(cmp, event);
    },
    closeDetails :function  (cmp, event, helper){
        cmp.set("v.isViewModalOpen",false);
    },
    handlePublish: function  (cmp, event, helper){
       helper.handlePublish(cmp, event, helper, true);
    },
    handleCancel:function  (cmp, event, helper){
        helper.handlePublish(cmp, event, helper, false);
    },
    handleMenuActions: function  (cmp, event, helper){
       var selectedOptionVal =  event.detail.menuItem.get('v.value');
       var priceJobId = selectedOptionVal.split('-')[1];
       var action = selectedOptionVal.split('-')[0];
       if(action == 'refresh'){
           cmp.set("v.loadingJobId", priceJobId);
           helper.refreshJobById(cmp, event, helper, priceJobId);
       }else if(action == 'republish'){
           cmp.set("v.loadingJobId", priceJobId);
           cmp.set("v.shouldPublishConfirmation", true);
       }else{
           cmp.set('v.isViewModalForChildOpen', true);
           cmp.set('v.selectedPriceJobId', priceJobId);
           cmp.set('v.myChildColumns', [
                { label: 'Product Code', fieldName: 'Product__ProductCode', type: 'text',sortable:true},
                { label: 'Price Book', fieldName: 'Price_Book__Name', type: 'text',sortable:true},
               	{ label: 'Status', fieldName: 'Status__c', type: 'text',sortable:true},
               	{ label: 'Error Message', fieldName: 'Error_Message__c', type: 'text',sortable:true},
                { label: 'Price', fieldName: 'price__c', type: 'text',sortable:true},
                {type: "button-icon",
                    fixedWidth: 40,
                    typeAttributes: {
                        iconName: 'action:info',
                        name: 'Info',
                        title: 'Info',
                        variant: 'container',
                        alternativeText: 'View Info',
                        disabled: false
                    }
                }
            ]);
            helper.getChildData(cmp,priceJobId);
       }
    },
    handleChildRowAction: function  (cmp, event, helper){
        debugger;
        var action = event.getParam('action');
        var row = event.getParam('row');
        var recordId = row.Id;
        var childData = cmp.get('v.myChildData');
        var selectedRecord;
        for(var i=0;i<childData.length;i++){
            if(childData[i].Id  == recordId){
                selectedRecord = childData[i];
                break;
            }
        }
        if(selectedRecord.Price_Calculation_Trace__c){
            var priceCalTrace = JSON.parse(selectedRecord.Price_Calculation_Trace__c);
            cmp.set('v.myChildInfoData', priceCalTrace);
            cmp.set('v.myChildInfoColumns', [
                { label: 'Type', fieldName: 'ruleType', type: 'text'},
                { label: 'Information', fieldName: 'explanation', type: 'text'}
            ]);
            cmp.set('v.isViewModalForChildInfoOpen', true);
            cmp.set('v.ismyChildInfoData', true);
        }else{
            cmp.set('v.isViewModalForChildInfoOpen', true);
            cmp.set('v.myChildInfoData', []);
            cmp.set('v.ismyChildInfoData', false);
        }
    },
    handleViewModalCancel :function(cmp, event, helper){
        cmp.set('v.isViewModalForChildOpen', false);
    },
    handleViewInfoModalCancel :function(cmp, event, helper){
        cmp.set('v.isViewModalForChildInfoOpen', false);
    },
    refreshJobs: function(component, event, helper){
        helper.getInitData(component, event, helper);
    },
    handlePublishConfirmModalCancel: function(component, event, helper){
        component.set("v.loadingJobId", "");
        component.set("v.shouldPublishConfirmation", false);
    },
    handlePublishConfirmModalContinue: function(component, event, helper){
        component.set("v.shouldPublishConfirmation", false);
        var priceJobId = component.get("v.loadingJobId");
        helper.republishJob(component, event, helper, priceJobId);
    }
});