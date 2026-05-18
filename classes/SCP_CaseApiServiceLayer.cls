/**
 * Description: Service layer class for Service cloud project Case Api logic
 *              Will be called by the SCP_CaseApi handler classes and will call into 
 *              SCP_CaseApiDomain class
 *  
 */
public with sharing class SCP_CaseApiServiceLayer {
    
    /**
    * @description Retrieves cases for a contact that should display on the support portal
    * @params csrDTO caseSearchRequestDTO
    * @return List Object representing CaseListDtos 
    **/
    public static List<SCP_CaseApiDomain.CaseListDto> searchForCases(SCP_CaseApiDomain.CaseSearchRequestDto csrDTO) {

        SCP_CaseApiDomain caseDomain = new SCP_CaseApiDomain();
        caseDomain.caseSearchRequestDto = csrDTO;

        return caseDomain.searchForCases();
    }

    /**
    * @description Retrieves case and activity information for a case id
    * @params None
    * @return CaseDetailDto
    **/
    public static SCP_CaseApiDomain.CaseDetailDto searchForCase(Id caseId) {

        SCP_CaseApiDomain caseDomain = new SCP_CaseApiDomain();
        caseDomain.caseId = caseId;
        return caseDomain.searchForCase();
    }

    /**
    * @description Creates a new case 
    * @params -
    * @return - CaseCreateResponseDto as generic Object
    **/
    public static SCP_CaseApiDomain.CaseCreateResponseDto createNewCase(String requestBody) {
        
        SCP_CaseApiDomain caseDomain = new SCP_CaseApiDomain();
        SCP_CaseApiDomain.CaseCreateDto caseCreateDto = (SCP_CaseApiDomain.CaseCreateDto) JSON.deserialize(requestBody, SCP_CaseApiDomain.CaseCreateDto.class);
        caseCreateDto.validate();
        caseDomain.caseCreateDto = caseCreateDto;
        return caseDomain.createNewCase();
    }

    /**
    * @description Updates a case and creates a case
    *
    **/
    public static void updateCase(String requestBody) {
        
        SCP_CaseApiDomain caseDomain = new SCP_CaseApiDomain();
        SCP_CaseApiDomain.CaseUpdateDto caseUpdateDto = (SCP_CaseApiDomain.CaseUpdateDto) JSON.deserialize(requestBody, SCP_CaseApiDomain.CaseUpdateDto.class);
        caseUpdateDto.validate();
        caseDomain.caseUpdateDto = caseUpdateDto;
        caseDomain.updateCase();
    }

}