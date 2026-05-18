({
    doInit : function(component, event, helper) {
        document.onresize = function(event) {
            helper.renderOptions();
        };
        /*document.onclick = function(event) {
            if((!event.target.classList.contains('select-pure__select') && !event.target.classList.contains('select-pure__select--opened'))
               && (!event.target.classList.contains('select-pure__autocomplete') && !event.target.parentElement.classList.contains('select-pure__select--opened'))
               && (!event.target.classList.contains('select-pure__label') && !event.target.parentElement.classList.contains('select-pure__select--opened'))
               && !event.target.classList.contains('select-pure__autocomplete')
              ){
                if(component.get('v.actionType') != 'autocomplete'){
                    helper.removeOptions();
                }
            }
        };*/
	},
	onItemsChange : function(component, event, helper) {
		let isMultiSelect = component.get('v.isMultiSelect'), isAutoComplete = component.get('v.isAutoComplete')
        , selectedItems = component.get('v.selectedItems'), newPopulatedItems = event.getParam("value");
        //Item Changes only needed for autocomplete
        if(isAutoComplete){
            let entries = event.getParam('value');
            helper.renderOptions();
            entries.forEach(function(entry){
                if(entry.priceBookMappingId == component.get('v.parentId') && entry.action !== 'autocomplete'){
                    component.set('v.actionType', entry.action);
                    helper.removeOptions();
                }
            });
        }
	},
    onHandleFocusLookup : function(component, event, helper) {
        event.preventDefault();
        if(event.target.classList.contains('select-pure__autocomplete') || event.target.classList.contains('select-pure__option')){
            return;
        } else if(event.currentTarget.classList.contains('select-pure__select') && !event.currentTarget.classList.contains('select-pure__select--opened')){
            helper.renderOptions();
            event.currentTarget.classList.add('select-pure__select--opened'); 
            helper.focusSpecificElement(event.currentTarget.dataset);
        } else if(event.currentTarget.classList.contains('select-pure__select--opened')){
            event.currentTarget.classList.remove('select-pure__select--opened'); 
        }
	},
    onHandleBlurLookup : function(component, event, helper) {
        event.preventDefault();
        if((!event.target.classList.contains('select-pure__select') && !event.target.classList.contains('select-pure__select--opened'))
          || (!event.target.classList.contains('select-pure__autocomplete') && !event.target.parentElement.classList.contains('select-pure__select--opened'))){
            event.currentTarget.parentElement.classList.remove('select-pure__select--opened');
        }
	},
    onHandleOptionSelect : function(component, event, helper) {
        let items = [], currentPriceBook = event.currentTarget.dataset.value;
        items.push(currentPriceBook);
        let autoCompleteEvent = component.getEvent("updateAutoCompleteItems");
        autoCompleteEvent.setParams({'searchText': '', 'type': component.get('v.type'), 'parentId': component.get('v.parentId'), 'selectedItems': items, 'action': 'save'});
        autoCompleteEvent.fire();
	},
    onHandleAutoComplete : function(component, event, helper) {
        let searchText = event.target.value;
        if(event.key == 'Enter'){
            let selectedItems = component.get('v.selectedItems'), items = [];
            if(typeof selectedItems != 'undefined'){
                for(let i = 0; i < selectedItems.length; i++){
                    items.push(selectedItems[i].value);
                }
            }
            let autoCompleteEvent = component.getEvent("updateAutoCompleteItems");
            autoCompleteEvent.setParams({'searchText': event.target.value, 'type': component.get('v.type'), 'parentId': component.get('v.parentId'), 'selectedItems': items, 'action': 'populate'});
            autoCompleteEvent.fire();
        }
	},
    onHandleFilter : function(component, event, helper) {
        debugger;
        let searchText = event.target.value, populatedItems = component.get('v.populatedItems');
        searchText = searchText.toLowerCase();
        let filterItems = populatedItems.filter(function(item){
            if(item.label.toLowerCase().indexOf(searchText) > -1){
                return item;
            }
        });
        component.set('v.filterItems', filterItems);
	},
    onHandleRemoveItem : function(component, event, helper) {
        let items = [], currentPriceBook = event.target.dataset.id;
        items.push(currentPriceBook);
        let autoCompleteEvent = component.getEvent("updateAutoCompleteItems");
        autoCompleteEvent.setParams({'searchText': '', 'type': component.get('v.type'), 'parentId': component.get('v.parentId'), 'selectedItems': items, 'action': 'remove'});
        autoCompleteEvent.fire();
	},
})