({
	doInit :  function(component, event, helper) {
        console.log('Aura initialized --> ');
        console.log('INIT fired once at component creation');
        helper.processNavigation(component, event, helper);
    },
    handlePageChange : function(component, event, helper) {
        console.log('pageReference changed');
        helper.processNavigation(component, event, helper);
    },
    redirectToQLE :  function(component, event, helper) {
        console.log('Redirecting --> redirectToQLE');
        helper.refreshFocusedTab(component, event, helper);
    }
})