global interface ISSTrialValidationService {
	String validateContact(String email, Set<String> productSKUList);
    String validateTenant(String tenantId, Set<String> productSKUList);
}