({
	renderOptions : function() {
        setTimeout(function(){
            try{
                document.getElementsByClassName('select-pure__select').forEach(function(element){
                    let height = element.offsetHeight + 5;
                    element.querySelector('.select-pure__options').style.top = height + 'px';
                });
            }catch(err){}
        }, 1000);
	},
    removeOptions : function() {
        try{
            document.getElementsByClassName('select-pure__select').forEach(function(element){
                element.classList.remove('select-pure__select--opened');
            });
        }catch(err){}
	},
    focusSpecificElement : function(dataset){
        /*document.getElementsByClassName('select-pure__autocomplete').forEach(function(element){
            debugger;
            if(element.dataset.type == dataset.type && element.dataset.parent == dataset.parent){
                element.focus();
            }
        });*/
    }
})