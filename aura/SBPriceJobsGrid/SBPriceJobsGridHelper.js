({
	getInitData : function(component, event, helper) {
        helper.showLoader(component, event, helper);
		var action = component.get("c.getCurrentJobs");
        action.setParams({
            "lastCreatedDate": undefined
        });
        action.setCallback(this, function(response){
            helper.hideLoader(component, event, helper);
            var state = response.getState();
            if (state === "SUCCESS") {
                var jobs = JSON.parse(response.getReturnValue());
                component.set("v.currentJobs", jobs);
            }else{
                component.set("v.currentJobs", []);
            }
        });
        $A.enqueueAction(action);
	},
    getBatchesOfJob : function(component, event) {
		var action = component.get("c.getBatchesOfJob");
        var selectedJobId = component.get("v.selectedJobId");
        action.setParams({
            "jobId": selectedJobId
        });
        component.set("v.modalLoading", true);
        action.setCallback(this, function(response){
            var state = response.getState();
        	component.set("v.modalLoading", false);
            if (state === "SUCCESS") {
                var jobs = JSON.parse(response.getReturnValue());
                component.set("v.jobBatches", jobs);
            }else{
                component.set("v.jobBatches", []);
            }
        });
        $A.enqueueAction(action);
    },
    handlePublish: function  (cmp, event, helper, value){
        let buttonEle = event.currentTarget;
        let selectedJobId = buttonEle.dataset.jobid;
        var action = cmp.get("c.publishPriceJob");
        action.setParams({
            "jobId": selectedJobId,
            "readyForPublish": value,
            "isRepublish": false
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var res = JSON.parse(response.getReturnValue());
                if(res.status){
                    if(value){
                        this.showMessage(cmp, 'success', 'Price Job is scheduled for publishing successfully');
                    }else{
                        this.showMessage(cmp, 'success', 'Price Job canceled successfully');
                    }
                    helper.getInitData(cmp, event, helper);
                }else{
					this.showMessage(cmp, 'error', 'Price Job failed to publish!!');
                }
            }else{  
				this.showMessage(cmp, 'error', 'Price Job failed to publish!');
            }
        });
        $A.enqueueAction(action);
    },
    showMessage: function  (cmp, oppType, msg){
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "type": oppType,
            "message": msg
        });
        toastEvent.fire(); 
    },
    getChildData : function(cmp,recordId) {
        cmp.set("v.loadingPBEs", true);
        var action = cmp.get('c.queryPricebookEntriesStage');
        action.setParams({ priceJobId : recordId });
        action.setCallback(this, $A.getCallback(function (response) {
            var state = response.getState();
        	cmp.set("v.loadingPBEs", false);
            if (state === "SUCCESS") {
                var rows = response.getReturnValue();

                for (var i = 0; i < rows.length; i++) {
                    var row = rows[i];
                    // checking if any priceList related data in row
                    row.Product__ProductCode = row.Product__r.ProductCode;
                    row.Price_Book__Name = row.Price_Book__r.Name;
                }
                // setting formatted data to the datatable
                cmp.set('v.myChildData', rows);
            } else if (state === "ERROR") {
                var errors = response.getError();
                console.error(errors);
            }
        }));
        $A.enqueueAction(action);
    },
    formatDate: function(date) {
        var d = new Date(date),
            month = '' + (d.getMonth() + 1),
            day = '' + d.getDate(),
            year = d.getFullYear();
    
        if (month.length < 2) 
            month = '0' + month;
        if (day.length < 2) 
            day = '0' + day;
    
        return [year, month, day].join('-');
    },
    republishJob: function(component, event, helper, jobId){
    	var action = component.get("c.publishPriceJob");
        action.setParams({
            "jobId": jobId,
            "readyForPublish": true,
            "isRepublish": true
        });
        action.setCallback(this, function(response){
            var state = response.getState();
            component.set("v.loadingJobId", "");
            if (state === "SUCCESS") {
                this.showMessage(component, 'success', 'Price Job submitted for re-publishing');
                helper.refreshJobById(component, event, helper, jobId);
            }else{
                this.showMessage(component, 'error', 'Price Job failed to re-publish!!');
            }
        });
        $A.enqueueAction(action);
    },
    refreshJobById: function(component, event, helper, jobId){
    	var action = component.get("c.getJobById");
        action.setParams({
            "jobId": jobId
        });
        action.setCallback(this, function(response){
            component.set("v.loadingJobId", "");
            var state = response.getState();
            if (state === "SUCCESS") {
                var job = JSON.parse(response.getReturnValue());
                var jobs = component.get("v.currentJobs");
                if(jobs){
                    for(var i=0; i<jobs.length; i++){
                        if(jobs[i].id == job.id){
                            jobs[i] = job;
                        }
                    }
                }
                component.set("v.currentJobs", jobs);
            }else{
                component.set("v.currentJobs", []);
            }
        });
        $A.enqueueAction(action);
    },
    showLoader: function  (cmp, event, helper){
        cmp.set("v.loadingJobs", true);
    },
    hideLoader: function  (cmp, event, helper){
        cmp.set("v.loadingJobs", false);
    }
})