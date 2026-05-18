({
	doInit : function(cmp, event, helper) {

        var page = cmp.get("v.pageReference");
        var quoteId = page.state.c__quoteId;
        cmp.set('v.quoteId', quoteId);
		console.log(quoteId);

		//  Process tabs
		helper.handleTabs(cmp, helper);

		cmp.set('v.editorColumns', [
            {label: 'Line Name', fieldName: 'name', type: 'text'},
            {label: 'Product Name', fieldName: 'sku', type: 'productLabel', levelKey: 'optionLevel'},
            {label: 'Description', fieldName: 'description', type: 'text'},
            {label: 'Line Type', fieldName: 'type', type: 'text'},
            {label: 'Quantity', fieldName: 'quantity', type: 'text'},
            {label: 'List Price', fieldName: 'listPrice', type: 'text' },
            {label: 'Net Unit Price', fieldName: 'netPrice', type: 'text'},
            {label: 'Net Total', fieldName: 'totalPrice', type: 'text' },
            {label: 'Override', fieldName: 'totalPriceOverride', type: 'editable', editKey: 'editable'}
        ]);

		helper.loadAllData(cmp, event, helper);
	},

	cancel: function(cmp, event, helper) {
		helper.closeTab(cmp);
	},

    save: function(cmp, event, helper) {
		helper.save(cmp, false);
	},
    savec: function(cmp, event, helper) {
		helper.save(cmp, true);
	},
    clearOverrides: function(cmp, event, helper) {
        cmp.find('line-editor').clearOverrides();
    },
    onTabClosed: function(cmp, event, helper) {
		helper.closeTab(cmp);
	}
})